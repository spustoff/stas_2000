//
//  ProjectViewModel.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class ProjectViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var filteredProjects: [Project] = []
    @Published var searchText: String = ""
    @Published var selectedFilter: ProjectFilter = .all
    @Published var selectedSort: ProjectSort = .updated
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // Project creation/editing
    @Published var showingProjectCreation: Bool = false
    @Published var showingProjectDetail: Bool = false
    @Published var selectedProject: Project?
    
    enum ProjectFilter: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case planning = "Planning"
        case completed = "Completed"
        case onHold = "On Hold"
        case myProjects = "My Projects"
        case overdue = "Overdue"
        
        var iconName: String {
            switch self {
            case .all: return "folder"
            case .active: return "folder.fill"
            case .planning: return "folder.badge.plus"
            case .completed: return "folder.badge.checkmark"
            case .onHold: return "folder.badge.minus"
            case .myProjects: return "person.crop.rectangle"
            case .overdue: return "exclamationmark.triangle.fill"
            }
        }
    }
    
    enum ProjectSort: String, CaseIterable {
        case updated = "Updated"
        case created = "Created"
        case deadline = "Deadline"
        case alphabetical = "Alphabetical"
        case status = "Status"
        case progress = "Progress"
        
        var iconName: String {
            switch self {
            case .updated: return "clock"
            case .created: return "plus.circle"
            case .deadline: return "calendar"
            case .alphabetical: return "textformat.abc"
            case .status: return "list.bullet.circle"
            case .progress: return "chart.bar"
            }
        }
    }
    
    private let dataService = DataService.shared
    
    init() {
        loadProjects()
        setupBindings()
    }
    
    private func setupBindings() {
        $searchText
            .combineLatest($selectedFilter, $selectedSort, $projects)
            .map { [weak self] searchText, filter, sort, projects in
                self?.filterAndSortProjects(projects: projects, searchText: searchText, filter: filter, sort: sort) ?? []
            }
            .assign(to: &$filteredProjects)
    }
    
    func loadProjects() {
        isLoading = true
        errorMessage = nil
        
        Task.detached { [weak self] in
            do {
                let loadedProjects = try await self?.dataService.loadProjects() ?? []
                await MainActor.run {
                    self?.projects = loadedProjects
                    self?.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                    self?.isLoading = false
                }
            }
        }
    }
    
    func createProject(_ project: Project) {
        Task.detached { [weak self] in
            do {
                let createdProject = try await self?.dataService.createProject(project) ?? project
                await MainActor.run {
                    self?.projects.append(createdProject)
                    self?.showingProjectCreation = false
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func updateProject(_ project: Project) {
        Task.detached { [weak self] in
            do {
                let updatedProject = try await self?.dataService.updateProject(project) ?? project
                await MainActor.run {
                    if let index = self?.projects.firstIndex(where: { $0.id == project.id }) {
                        self?.projects[index] = updatedProject
                    }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func deleteProject(_ project: Project) {
        Task.detached { [weak self] in
            do {
                try await self?.dataService.deleteProject(project.id)
                await MainActor.run {
                    self?.projects.removeAll { $0.id == project.id }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func addTeamMemberToProject(_ projectId: UUID, memberId: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectId }) else { return }
        var project = projects[index]
        project.addTeamMember(memberId)
        updateProject(project)
    }
    
    func removeTeamMemberFromProject(_ projectId: UUID, memberId: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectId }) else { return }
        var project = projects[index]
        project.removeTeamMember(memberId)
        updateProject(project)
    }
    
    func addTaskToProject(_ projectId: UUID, taskId: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectId }) else { return }
        var project = projects[index]
        project.addTask(taskId)
        updateProject(project)
    }
    
    func removeTaskFromProject(_ projectId: UUID, taskId: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectId }) else { return }
        var project = projects[index]
        project.removeTask(taskId)
        updateProject(project)
    }
    
    func duplicateProject(_ project: Project) {
        var newProject = project
        newProject.name = "\(project.name) (Copy)"
        newProject.status = .planning
        newProject.createdAt = Date()
        newProject.updatedAt = Date()
        newProject.taskIds = [] // Don't duplicate tasks
        createProject(newProject)
    }
    
    private func filterAndSortProjects(projects: [Project], searchText: String, filter: ProjectFilter, sort: ProjectSort) -> [Project] {
        var filtered = projects
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { project in
                project.name.localizedCaseInsensitiveContains(searchText) ||
                project.description.localizedCaseInsensitiveContains(searchText) ||
                project.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Apply status filter
        switch filter {
        case .all:
            break
        case .active:
            filtered = filtered.filter { $0.status == .active }
        case .planning:
            filtered = filtered.filter { $0.status == .planning }
        case .completed:
            filtered = filtered.filter { $0.status == .completed }
        case .onHold:
            filtered = filtered.filter { $0.status == .onHold }
        case .myProjects:
            // Filter by current user - would need current user context
            break
        case .overdue:
            filtered = filtered.filter { $0.isOverdue }
        }
        
        // Apply sorting
        switch sort {
        case .updated:
            filtered.sort { $0.updatedAt > $1.updatedAt }
        case .created:
            filtered.sort { $0.createdAt > $1.createdAt }
        case .deadline:
            filtered.sort { project1, project2 in
                guard let date1 = project1.endDate else { return false }
                guard let date2 = project2.endDate else { return true }
                return date1 < date2
            }
        case .alphabetical:
            filtered.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .status:
            filtered.sort { $0.status.rawValue.localizedCaseInsensitiveCompare($1.status.rawValue) == .orderedAscending }
        case .progress:
            // Would need task data to calculate progress
            break
        }
        
        return filtered
    }
    
    // MARK: - Project Statistics
    
    var projectStats: ProjectStats {
        let total = projects.count
        let active = projects.filter { $0.status == .active }.count
        let completed = projects.filter { $0.status == .completed }.count
        let overdue = projects.filter { $0.isOverdue }.count
        let completionRate = total > 0 ? Double(completed) / Double(total) : 0.0
        
        return ProjectStats(
            total: total,
            active: active,
            completed: completed,
            overdue: overdue,
            completionRate: completionRate
        )
    }
    
    func projectsOwnedBy(_ userId: UUID) -> [Project] {
        return projects.filter { $0.ownerId == userId }
    }
    
    func projectsWithTeamMember(_ userId: UUID) -> [Project] {
        return projects.filter { $0.teamMemberIds.contains(userId) }
    }
    
    func projectsDueThisWeek() -> [Project] {
        let calendar = Calendar.current
        let today = Date()
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: today) else { return [] }
        
        return projects.filter { project in
            guard let endDate = project.endDate else { return false }
            return weekInterval.contains(endDate)
        }
    }
    
    func projectsDueThisMonth() -> [Project] {
        let calendar = Calendar.current
        let today = Date()
        guard let monthInterval = calendar.dateInterval(of: .month, for: today) else { return [] }
        
        return projects.filter { project in
            guard let endDate = project.endDate else { return false }
            return monthInterval.contains(endDate)
        }
    }
    
    func calculateProjectProgress(_ project: Project, tasks: [TaskItem]) -> Double {
        return project.completionPercentage(tasks: tasks)
    }
    
    func getProjectColor(_ project: Project) -> Color {
        return Color(hex: project.color) ?? Color.blue
    }
}

struct ProjectStats {
    let total: Int
    let active: Int
    let completed: Int
    let overdue: Int
    let completionRate: Double
}

// MARK: - Color Extension
extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
