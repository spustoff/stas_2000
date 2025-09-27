//
//  TeamViewModel.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation
import SwiftUI

@MainActor
class TeamViewModel: ObservableObject {
    @Published var teamMembers: [TeamMember] = []
    @Published var filteredMembers: [TeamMember] = []
    @Published var searchText: String = ""
    @Published var selectedFilter: MemberFilter = .all
    @Published var selectedSort: MemberSort = .name
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // Member management
    @Published var showingMemberCreation: Bool = false
    @Published var showingMemberDetail: Bool = false
    @Published var selectedMember: TeamMember?
    
    // Chat rooms
    @Published var chatRooms: [ChatRoom] = []
    @Published var showingChatCreation: Bool = false
    @Published var selectedChatRoom: ChatRoom?
    
    enum MemberFilter: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case inactive = "Inactive"
        case admins = "Admins"
        case projectManagers = "Project Managers"
        case developers = "Developers"
        case designers = "Designers"
        case online = "Online"
        
        var iconName: String {
            switch self {
            case .all: return "person.3"
            case .active: return "person.3.fill"
            case .inactive: return "person.3.sequence"
            case .admins: return "crown.fill"
            case .projectManagers: return "person.badge.key.fill"
            case .developers: return "laptopcomputer"
            case .designers: return "paintbrush.fill"
            case .online: return "circle.fill"
            }
        }
    }
    
    enum MemberSort: String, CaseIterable {
        case name = "Name"
        case role = "Role"
        case department = "Department"
        case joinedDate = "Joined Date"
        case lastActive = "Last Active"
        case tasksCompleted = "Tasks Completed"
        
        var iconName: String {
            switch self {
            case .name: return "textformat.abc"
            case .role: return "person.badge.key"
            case .department: return "building.2"
            case .joinedDate: return "calendar.badge.plus"
            case .lastActive: return "clock"
            case .tasksCompleted: return "checkmark.circle"
            }
        }
    }
    
    private let dataService = DataService.shared
    
    init() {
        loadTeamMembers()
        loadChatRooms()
        setupBindings()
    }
    
    private func setupBindings() {
        $searchText
            .combineLatest($selectedFilter, $selectedSort, $teamMembers)
            .map { [weak self] searchText, filter, sort, members in
                self?.filterAndSortMembers(members: members, searchText: searchText, filter: filter, sort: sort) ?? []
            }
            .assign(to: &$filteredMembers)
    }
    
    func loadTeamMembers() {
        isLoading = true
        errorMessage = nil
        
        Task.detached { [weak self] in
            do {
                let loadedMembers = try await self?.dataService.loadTeamMembers() ?? []
                await MainActor.run {
                    self?.teamMembers = loadedMembers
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
    
    func loadChatRooms() {
        Task.detached { [weak self] in
            do {
                let loadedRooms = try await self?.dataService.loadChatRooms() ?? []
                await MainActor.run {
                    self?.chatRooms = loadedRooms
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func createTeamMember(_ member: TeamMember) {
        Task.detached { [weak self] in
            do {
                let createdMember = try await self?.dataService.createTeamMember(member) ?? member
                await MainActor.run {
                    self?.teamMembers.append(createdMember)
                    self?.showingMemberCreation = false
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func updateTeamMember(_ member: TeamMember) {
        Task.detached { [weak self] in
            do {
                let updatedMember = try await self?.dataService.updateTeamMember(member) ?? member
                await MainActor.run {
                    if let index = self?.teamMembers.firstIndex(where: { $0.id == member.id }) {
                        self?.teamMembers[index] = updatedMember
                    }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func deleteTeamMember(_ member: TeamMember) {
        Task.detached { [weak self] in
            do {
                try await self?.dataService.deleteTeamMember(member.id)
                await MainActor.run {
                    self?.teamMembers.removeAll { $0.id == member.id }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func createChatRoom(_ room: ChatRoom) {
        Task.detached { [weak self] in
            do {
                let createdRoom = try await self?.dataService.createChatRoom(room) ?? room
                await MainActor.run {
                    self?.chatRooms.append(createdRoom)
                    self?.showingChatCreation = false
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func sendMessage(to roomId: UUID, message: ChatMessage) {
        Task.detached { [weak self] in
            do {
                try await self?.dataService.sendMessage(roomId: roomId, message: message)
                await MainActor.run {
                    if let index = self?.chatRooms.firstIndex(where: { $0.id == roomId }) {
                        self?.chatRooms[index].addMessage(message)
                    }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func filterAndSortMembers(members: [TeamMember], searchText: String, filter: MemberFilter, sort: MemberSort) -> [TeamMember] {
        var filtered = members
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { member in
                member.name.localizedCaseInsensitiveContains(searchText) ||
                member.email.localizedCaseInsensitiveContains(searchText) ||
                member.department.localizedCaseInsensitiveContains(searchText) ||
                member.skills.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Apply role/status filter
        switch filter {
        case .all:
            break
        case .active:
            filtered = filtered.filter { $0.isActive }
        case .inactive:
            filtered = filtered.filter { !$0.isActive }
        case .admins:
            filtered = filtered.filter { $0.role == .admin }
        case .projectManagers:
            filtered = filtered.filter { $0.role == .projectManager }
        case .developers:
            filtered = filtered.filter { $0.role == .developer }
        case .designers:
            filtered = filtered.filter { $0.role == .designer }
        case .online:
            // Would need real-time status - for now, filter by recent activity
            let recentThreshold = Date().addingTimeInterval(-3600) // 1 hour ago
            filtered = filtered.filter { $0.lastActiveAt > recentThreshold }
        }
        
        // Apply sorting
        switch sort {
        case .name:
            filtered.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .role:
            filtered.sort { $0.role.rawValue.localizedCaseInsensitiveCompare($1.role.rawValue) == .orderedAscending }
        case .department:
            filtered.sort { $0.department.localizedCaseInsensitiveCompare($1.department) == .orderedAscending }
        case .joinedDate:
            filtered.sort { $0.joinedAt > $1.joinedAt }
        case .lastActive:
            filtered.sort { $0.lastActiveAt > $1.lastActiveAt }
        case .tasksCompleted:
            filtered.sort { $0.stats.tasksCompleted > $1.stats.tasksCompleted }
        }
        
        return filtered
    }
    
    // MARK: - Team Statistics
    
    var teamStats: TeamStats {
        let total = teamMembers.count
        let active = teamMembers.filter { $0.isActive }.count
        let totalTasksCompleted = teamMembers.reduce(0) { $0 + $1.stats.tasksCompleted }
        let totalProjectsCompleted = teamMembers.reduce(0) { $0 + $1.stats.projectsCompleted }
        let averageLevel = teamMembers.isEmpty ? 0.0 : Double(teamMembers.reduce(0) { $0 + $1.stats.currentLevel }) / Double(teamMembers.count)
        
        return TeamStats(
            totalMembers: total,
            activeMembers: active,
            totalTasksCompleted: totalTasksCompleted,
            totalProjectsCompleted: totalProjectsCompleted,
            averageLevel: averageLevel
        )
    }
    
    func membersWithRole(_ role: TeamMember.Role) -> [TeamMember] {
        return teamMembers.filter { $0.role == role }
    }
    
    func membersInDepartment(_ department: String) -> [TeamMember] {
        return teamMembers.filter { $0.department.localizedCaseInsensitiveCompare(department) == .orderedSame }
    }
    
    func membersWithSkill(_ skill: String) -> [TeamMember] {
        return teamMembers.filter { member in
            member.skills.contains { $0.localizedCaseInsensitiveContains(skill) }
        }
    }
    
    func topPerformers(limit: Int = 5) -> [TeamMember] {
        return teamMembers
            .sorted { $0.stats.tasksCompleted > $1.stats.tasksCompleted }
            .prefix(limit)
            .map { $0 }
    }
    
    func recentlyJoined(days: Int = 30) -> [TeamMember] {
        let threshold = Date().addingTimeInterval(-Double(days * 24 * 3600))
        return teamMembers.filter { $0.joinedAt > threshold }
    }
    
    // MARK: - Chat Functions
    
    func createDirectChat(with memberId: UUID, currentUserId: UUID) {
        let participants = [currentUserId, memberId]
        let memberName = teamMembers.first { $0.id == memberId }?.name ?? "Unknown"
        let room = ChatRoom(name: memberName, type: .direct, participantIds: participants)
        createChatRoom(room)
    }
    
    func createGroupChat(name: String, participants: [UUID]) {
        let room = ChatRoom(name: name, type: .group, participantIds: participants)
        createChatRoom(room)
    }
    
    func createProjectChat(projectId: UUID, projectName: String, participants: [UUID]) {
        let room = ChatRoom(name: "\(projectName) Discussion", type: .project, participantIds: participants, projectId: projectId)
        createChatRoom(room)
    }
    
    func createTaskChat(taskId: UUID, taskName: String, participants: [UUID]) {
        let room = ChatRoom(name: "\(taskName) Discussion", type: .task, participantIds: participants, taskId: taskId)
        createChatRoom(room)
    }
    
    func getChatRoomsForUser(_ userId: UUID) -> [ChatRoom] {
        return chatRooms.filter { $0.participantIds.contains(userId) }
    }
    
    func getDirectChats(for userId: UUID) -> [ChatRoom] {
        return chatRooms.filter { $0.type == .direct && $0.participantIds.contains(userId) }
    }
    
    func getGroupChats(for userId: UUID) -> [ChatRoom] {
        return chatRooms.filter { $0.type == .group && $0.participantIds.contains(userId) }
    }
    
    func getProjectChats(for userId: UUID) -> [ChatRoom] {
        return chatRooms.filter { $0.type == .project && $0.participantIds.contains(userId) }
    }
}

struct TeamStats {
    let totalMembers: Int
    let activeMembers: Int
    let totalTasksCompleted: Int
    let totalProjectsCompleted: Int
    let averageLevel: Double
}
