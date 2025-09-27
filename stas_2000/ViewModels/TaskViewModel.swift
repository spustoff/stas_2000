//
//  TaskViewModel.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class TaskViewModel: ObservableObject {
    @Published var tasks: [TaskItem] = []
    @Published var filteredTasks: [TaskItem] = []
    @Published var searchText: String = ""
    @Published var selectedFilter: TaskFilter = .all
    @Published var selectedSort: TaskSort = .dueDate
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // Task creation/editing
    @Published var showingTaskCreation: Bool = false
    @Published var showingTaskDetail: Bool = false
    @Published var selectedTask: TaskItem?
    
    enum TaskFilter: String, CaseIterable {
        case all = "All"
        case todo = "To Do"
        case inProgress = "In Progress"
        case completed = "Completed"
        case overdue = "Overdue"
        case myTasks = "My Tasks"
        case highPriority = "High Priority"
        
        var iconName: String {
            switch self {
            case .all: return "list.bullet"
            case .todo: return "circle"
            case .inProgress: return "clock"
            case .completed: return "checkmark.circle.fill"
            case .overdue: return "exclamationmark.triangle.fill"
            case .myTasks: return "person.fill"
            case .highPriority: return "exclamationmark.circle.fill"
            }
        }
    }
    
    enum TaskSort: String, CaseIterable {
        case dueDate = "Due Date"
        case priority = "Priority"
        case created = "Created"
        case updated = "Updated"
        case alphabetical = "Alphabetical"
        case status = "Status"
        
        var iconName: String {
            switch self {
            case .dueDate: return "calendar"
            case .priority: return "exclamationmark.circle"
            case .created: return "plus.circle"
            case .updated: return "clock"
            case .alphabetical: return "textformat.abc"
            case .status: return "list.bullet.circle"
            }
        }
    }
    
    private let dataService = DataService.shared
    
    init() {
        loadTasks()
        setupBindings()
    }
    
    private func setupBindings() {
        // Update filtered tasks when search text or filter changes
        $searchText
            .combineLatest($selectedFilter, $selectedSort, $tasks)
            .map { [weak self] searchText, filter, sort, tasks in
                self?.filterAndSortTasks(tasks: tasks, searchText: searchText, filter: filter, sort: sort) ?? []
            }
            .assign(to: &$filteredTasks)
    }
    
    func loadTasks() {
        isLoading = true
        errorMessage = nil
        
        Task.detached { [weak self] in
            do {
                let loadedTasks = try await self?.dataService.loadTasks() ?? []
                await MainActor.run {
                    self?.tasks = loadedTasks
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
    
    func createTask(_ task: TaskItem) {
        Task.detached { [weak self] in
            do {
                let createdTask = try await self?.dataService.createTask(task) ?? task
                await MainActor.run {
                    self?.tasks.append(createdTask)
                    self?.showingTaskCreation = false
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func updateTask(_ task: TaskItem) {
        Task.detached { [weak self] in
            do {
                let updatedTask = try await self?.dataService.updateTask(task) ?? task
                await MainActor.run {
                    if let index = self?.tasks.firstIndex(where: { $0.id == task.id }) {
                        self?.tasks[index] = updatedTask
                    }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func deleteTask(_ task: TaskItem) {
        Task.detached { [weak self] in
            do {
                try await self?.dataService.deleteTask(task.id)
                await MainActor.run {
                    self?.tasks.removeAll { $0.id == task.id }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func toggleTaskStatus(_ task: TaskItem) {
        var updatedTask = task
        switch task.status {
        case .todo:
            updatedTask.updateStatus(.inProgress)
        case .inProgress:
            updatedTask.updateStatus(.completed)
        case .completed:
            updatedTask.updateStatus(.todo)
        case .review:
            updatedTask.updateStatus(.completed)
        case .cancelled:
            updatedTask.updateStatus(.todo)
        }
        updateTask(updatedTask)
    }
    
    func addTimeToTask(_ task: TaskItem, seconds: TimeInterval) {
        var updatedTask = task
        updatedTask.addTimeSpent(seconds)
        updateTask(updatedTask)
    }
    
    func duplicateTask(_ task: TaskItem) {
        var newTask = task
        newTask.title = "\(task.title) (Copy)"
        newTask.status = .todo
        newTask.timeSpent = 0
        newTask.createdAt = Date()
        newTask.updatedAt = Date()
        createTask(newTask)
    }
    
    private func filterAndSortTasks(tasks: [TaskItem], searchText: String, filter: TaskFilter, sort: TaskSort) -> [TaskItem] {
        var filtered = tasks
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { task in
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.description.localizedCaseInsensitiveContains(searchText) ||
                task.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Apply status filter
        switch filter {
        case .all:
            break
        case .todo:
            filtered = filtered.filter { $0.status == .todo }
        case .inProgress:
            filtered = filtered.filter { $0.status == .inProgress }
        case .completed:
            filtered = filtered.filter { $0.status == .completed }
        case .overdue:
            filtered = filtered.filter { $0.isOverdue }
        case .myTasks:
            // Filter by current user - would need current user context
            break
        case .highPriority:
            filtered = filtered.filter { $0.priority == .high || $0.priority == .urgent }
        }
        
        // Apply sorting
        switch sort {
        case .dueDate:
            filtered.sort { task1, task2 in
                guard let date1 = task1.dueDate else { return false }
                guard let date2 = task2.dueDate else { return true }
                return date1 < date2
            }
        case .priority:
            filtered.sort { $0.priority.sortOrder > $1.priority.sortOrder }
        case .created:
            filtered.sort { $0.createdAt > $1.createdAt }
        case .updated:
            filtered.sort { $0.updatedAt > $1.updatedAt }
        case .alphabetical:
            filtered.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .status:
            filtered.sort { $0.status.rawValue.localizedCaseInsensitiveCompare($1.status.rawValue) == .orderedAscending }
        }
        
        return filtered
    }
    
    // MARK: - Task Statistics
    
    var taskStats: TaskStats {
        let total = tasks.count
        let completed = tasks.filter { $0.status == .completed }.count
        let inProgress = tasks.filter { $0.status == .inProgress }.count
        let overdue = tasks.filter { $0.isOverdue }.count
        let completionRate = total > 0 ? Double(completed) / Double(total) : 0.0
        
        return TaskStats(
            total: total,
            completed: completed,
            inProgress: inProgress,
            overdue: overdue,
            completionRate: completionRate
        )
    }
    
    func tasksForProject(_ projectId: UUID) -> [TaskItem] {
        return tasks.filter { $0.projectId == projectId }
    }
    
    func tasksAssignedTo(_ userId: UUID) -> [TaskItem] {
        return tasks.filter { $0.assignedToId == userId }
    }
    
    func tasksWithPriority(_ priority: TaskItem.Priority) -> [TaskItem] {
        return tasks.filter { $0.priority == priority }
    }
    
    func tasksDueToday() -> [TaskItem] {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate >= today && dueDate < tomorrow
        }
    }
    
    func tasksDueThisWeek() -> [TaskItem] {
        let calendar = Calendar.current
        let today = Date()
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: today) else { return [] }
        
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return weekInterval.contains(dueDate)
        }
    }
}

struct TaskStats {
    let total: Int
    let completed: Int
    let inProgress: Int
    let overdue: Int
    let completionRate: Double
}
