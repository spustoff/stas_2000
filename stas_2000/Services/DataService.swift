//
//  DataService.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation
import SwiftUI

@MainActor
class DataService: ObservableObject {
    static let shared = DataService()
    
    @AppStorage("tasks_data") private var tasksData: Data = Data()
    @AppStorage("projects_data") private var projectsData: Data = Data()
    @AppStorage("team_members_data") private var teamMembersData: Data = Data()
    @AppStorage("habits_data") private var habitsData: Data = Data()
    @AppStorage("chat_rooms_data") private var chatRoomsData: Data = Data()
    @AppStorage("time_entries_data") private var timeEntriesData: Data = Data()
    @AppStorage("app_state_data") private var appStateData: Data = Data()
    @AppStorage("smart_suggestions_data") private var smartSuggestionsData: Data = Data()
    @AppStorage("cross_team_objectives_data") private var crossTeamObjectivesData: Data = Data()
    
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        
        // Initialize with sample data if first launch
        if isFirstLaunch() {
            initializeSampleData()
        }
    }
    
    private func isFirstLaunch() -> Bool {
        return tasksData.isEmpty && projectsData.isEmpty && teamMembersData.isEmpty
    }
    
    // MARK: - Tasks
    
    func loadTasks() async throws -> [TaskItem] {
        guard !tasksData.isEmpty else { return [] }
        return try decoder.decode([TaskItem].self, from: tasksData)
    }
    
    func createTask(_ task: TaskItem) async throws -> TaskItem {
        var tasks = try await loadTasks()
        tasks.append(task)
        try saveTasks(tasks)
        return task
    }
    
    func updateTask(_ task: TaskItem) async throws -> TaskItem {
        var tasks = try await loadTasks()
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            try saveTasks(tasks)
        }
        return task
    }
    
    func deleteTask(_ taskId: UUID) async throws {
        var tasks = try await loadTasks()
        tasks.removeAll { $0.id == taskId }
        try saveTasks(tasks)
    }
    
    private func saveTasks(_ tasks: [TaskItem]) throws {
        tasksData = try encoder.encode(tasks)
    }
    
    // MARK: - Projects
    
    func loadProjects() async throws -> [Project] {
        guard !projectsData.isEmpty else { return [] }
        return try decoder.decode([Project].self, from: projectsData)
    }
    
    func createProject(_ project: Project) async throws -> Project {
        var projects = try await loadProjects()
        projects.append(project)
        try saveProjects(projects)
        return project
    }
    
    func updateProject(_ project: Project) async throws -> Project {
        var projects = try await loadProjects()
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index] = project
            try saveProjects(projects)
        }
        return project
    }
    
    func deleteProject(_ projectId: UUID) async throws {
        var projects = try await loadProjects()
        projects.removeAll { $0.id == projectId }
        try saveProjects(projects)
    }
    
    private func saveProjects(_ projects: [Project]) throws {
        projectsData = try encoder.encode(projects)
    }
    
    // MARK: - Team Members
    
    func loadTeamMembers() async throws -> [TeamMember] {
        guard !teamMembersData.isEmpty else { return [] }
        return try decoder.decode([TeamMember].self, from: teamMembersData)
    }
    
    func createTeamMember(_ member: TeamMember) async throws -> TeamMember {
        var members = try await loadTeamMembers()
        members.append(member)
        try saveTeamMembers(members)
        return member
    }
    
    func updateTeamMember(_ member: TeamMember) async throws -> TeamMember {
        var members = try await loadTeamMembers()
        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index] = member
            try saveTeamMembers(members)
        }
        return member
    }
    
    func deleteTeamMember(_ memberId: UUID) async throws {
        var members = try await loadTeamMembers()
        members.removeAll { $0.id == memberId }
        try saveTeamMembers(members)
    }
    
    private func saveTeamMembers(_ members: [TeamMember]) throws {
        teamMembersData = try encoder.encode(members)
    }
    
    // MARK: - Habits
    
    func loadHabits() async throws -> [Habit] {
        guard !habitsData.isEmpty else { return [] }
        return try decoder.decode([Habit].self, from: habitsData)
    }
    
    func createHabit(_ habit: Habit) async throws -> Habit {
        var habits = try await loadHabits()
        habits.append(habit)
        try saveHabits(habits)
        return habit
    }
    
    func updateHabit(_ habit: Habit) async throws -> Habit {
        var habits = try await loadHabits()
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index] = habit
            try saveHabits(habits)
        }
        return habit
    }
    
    func deleteHabit(_ habitId: UUID) async throws {
        var habits = try await loadHabits()
        habits.removeAll { $0.id == habitId }
        try saveHabits(habits)
    }
    
    private func saveHabits(_ habits: [Habit]) throws {
        habitsData = try encoder.encode(habits)
    }
    
    // MARK: - Chat Rooms
    
    func loadChatRooms() async throws -> [ChatRoom] {
        guard !chatRoomsData.isEmpty else { return [] }
        return try decoder.decode([ChatRoom].self, from: chatRoomsData)
    }
    
    func createChatRoom(_ room: ChatRoom) async throws -> ChatRoom {
        var rooms = try await loadChatRooms()
        rooms.append(room)
        try saveChatRooms(rooms)
        return room
    }
    
    func sendMessage(roomId: UUID, message: ChatMessage) async throws {
        var rooms = try await loadChatRooms()
        if let index = rooms.firstIndex(where: { $0.id == roomId }) {
            rooms[index].addMessage(message)
            try saveChatRooms(rooms)
        }
    }
    
    private func saveChatRooms(_ rooms: [ChatRoom]) throws {
        chatRoomsData = try encoder.encode(rooms)
    }
    
    // MARK: - Time Entries
    
    func loadTimeEntries() async throws -> [TimeEntry] {
        guard !timeEntriesData.isEmpty else { return [] }
        return try decoder.decode([TimeEntry].self, from: timeEntriesData)
    }
    
    func createTimeEntry(_ entry: TimeEntry) async throws -> TimeEntry {
        var entries = try await loadTimeEntries()
        entries.append(entry)
        try saveTimeEntries(entries)
        return entry
    }
    
    func updateTimeEntry(_ entry: TimeEntry) async throws -> TimeEntry {
        var entries = try await loadTimeEntries()
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
            try saveTimeEntries(entries)
        }
        return entry
    }
    
    private func saveTimeEntries(_ entries: [TimeEntry]) throws {
        timeEntriesData = try encoder.encode(entries)
    }
    
    // MARK: - App State
    
    func loadAppState() async throws -> AppState {
        guard !appStateData.isEmpty else { return AppState() }
        return try decoder.decode(AppState.self, from: appStateData)
    }
    
    func saveAppState(_ state: AppState) throws {
        appStateData = try encoder.encode(state)
    }
    
    // MARK: - Smart Suggestions
    
    func loadSmartSuggestions() async throws -> [SmartSuggestion] {
        guard !smartSuggestionsData.isEmpty else { return [] }
        return try decoder.decode([SmartSuggestion].self, from: smartSuggestionsData)
    }
    
    func createSmartSuggestion(_ suggestion: SmartSuggestion) async throws -> SmartSuggestion {
        var suggestions = try await loadSmartSuggestions()
        suggestions.append(suggestion)
        try saveSmartSuggestions(suggestions)
        return suggestion
    }
    
    func updateSmartSuggestion(_ suggestion: SmartSuggestion) async throws -> SmartSuggestion {
        var suggestions = try await loadSmartSuggestions()
        if let index = suggestions.firstIndex(where: { $0.id == suggestion.id }) {
            suggestions[index] = suggestion
            try saveSmartSuggestions(suggestions)
        }
        return suggestion
    }
    
    private func saveSmartSuggestions(_ suggestions: [SmartSuggestion]) throws {
        smartSuggestionsData = try encoder.encode(suggestions)
    }
    
    // MARK: - Cross-team Objectives
    
    func loadCrossTeamObjectives() async throws -> [CrossTeamObjective] {
        guard !crossTeamObjectivesData.isEmpty else { return [] }
        return try decoder.decode([CrossTeamObjective].self, from: crossTeamObjectivesData)
    }
    
    func createCrossTeamObjective(_ objective: CrossTeamObjective) async throws -> CrossTeamObjective {
        var objectives = try await loadCrossTeamObjectives()
        objectives.append(objective)
        try saveCrossTeamObjectives(objectives)
        return objective
    }
    
    func updateCrossTeamObjective(_ objective: CrossTeamObjective) async throws -> CrossTeamObjective {
        var objectives = try await loadCrossTeamObjectives()
        if let index = objectives.firstIndex(where: { $0.id == objective.id }) {
            objectives[index] = objective
            try saveCrossTeamObjectives(objectives)
        }
        return objective
    }
    
    private func saveCrossTeamObjectives(_ objectives: [CrossTeamObjective]) throws {
        crossTeamObjectivesData = try encoder.encode(objectives)
    }
    
    // MARK: - Sample Data Initialization
    
    private func initializeSampleData() {
        // Initialize with basic sample data synchronously
        do {
            // Create sample team members first
            let sampleMembers = createSampleTeamMembers()
            try saveTeamMembers(sampleMembers)
            
            // Create sample projects
            let sampleProjects = createSampleProjects(teamMembers: sampleMembers)
            try saveProjects(sampleProjects)
            
            // Create sample tasks
            let sampleTasks = createSampleTasks(projects: sampleProjects, teamMembers: sampleMembers)
            try saveTasks(sampleTasks)
            
            // Create sample habits
            let sampleHabits = createSampleHabits(teamMembers: sampleMembers)
            try saveHabits(sampleHabits)
            
            // Create sample chat rooms
            let sampleChatRooms = createSampleChatRooms(teamMembers: sampleMembers, projects: sampleProjects)
            try saveChatRooms(sampleChatRooms)
            
            // Create sample smart suggestions
            let sampleSuggestions = createSampleSmartSuggestions()
            try saveSmartSuggestions(sampleSuggestions)
            
            // Create sample cross-team objectives
            let sampleObjectives = createSampleCrossTeamObjectives(teamMembers: sampleMembers)
            try saveCrossTeamObjectives(sampleObjectives)
            
            // Initialize app state
            var appState = AppState()
            appState.currentUser = sampleMembers.first
            appState.isFirstLaunch = false
            try saveAppState(appState)
            
        } catch {
            print("Error initializing sample data: \(error)")
        }
    }
    
    private func createSampleTeamMembers() -> [TeamMember] {
        return [
            TeamMember(name: "Alex Johnson", email: "alex@taskboost.com", role: .admin, department: "Engineering"),
            TeamMember(name: "Sarah Chen", email: "sarah@taskboost.com", role: .projectManager, department: "Product"),
            TeamMember(name: "Mike Rodriguez", email: "mike@taskboost.com", role: .developer, department: "Engineering"),
            TeamMember(name: "Emma Wilson", email: "emma@taskboost.com", role: .designer, department: "Design"),
            TeamMember(name: "David Kim", email: "david@taskboost.com", role: .analyst, department: "Data")
        ]
    }
    
    private func createSampleProjects(teamMembers: [TeamMember]) -> [Project] {
        let owner = teamMembers.first!
        return [
            Project(name: "TaskBoost Mobile App", description: "Develop the mobile version of TaskBoost", color: "#fcc418", ownerId: owner.id, endDate: Calendar.current.date(byAdding: .month, value: 3, to: Date())),
            Project(name: "Team Collaboration Features", description: "Implement advanced team collaboration tools", color: "#3cc45b", ownerId: owner.id, endDate: Calendar.current.date(byAdding: .month, value: 2, to: Date())),
            Project(name: "Performance Analytics", description: "Build comprehensive performance tracking and analytics", color: "#007aff", ownerId: owner.id, endDate: Calendar.current.date(byAdding: .month, value: 4, to: Date()))
        ]
    }
    
    private func createSampleTasks(projects: [Project], teamMembers: [TeamMember]) -> [TaskItem] {
        let project = projects.first!
        let member = teamMembers.first!
        
        return [
            TaskItem(title: "Design app architecture", description: "Create the overall architecture for the mobile app", priority: .high, projectId: project.id, assignedToId: member.id, dueDate: Calendar.current.date(byAdding: .day, value: 7, to: Date())),
            TaskItem(title: "Set up development environment", description: "Configure development tools and environments", priority: .medium, projectId: project.id, assignedToId: member.id, dueDate: Calendar.current.date(byAdding: .day, value: 3, to: Date())),
            TaskItem(title: "Create user interface mockups", description: "Design the user interface for key screens", priority: .high, projectId: project.id, assignedToId: member.id, dueDate: Calendar.current.date(byAdding: .day, value: 10, to: Date())),
            TaskItem(title: "Implement authentication system", description: "Build secure user authentication", priority: .urgent, projectId: project.id, assignedToId: member.id, dueDate: Calendar.current.date(byAdding: .day, value: 14, to: Date())),
            TaskItem(title: "Write unit tests", description: "Create comprehensive unit tests for core functionality", priority: .medium, projectId: project.id, assignedToId: member.id, dueDate: Calendar.current.date(byAdding: .day, value: 21, to: Date()))
        ]
    }
    
    private func createSampleHabits(teamMembers: [TeamMember]) -> [Habit] {
        let user = teamMembers.first!
        return Habit.sampleBusinessHabits(userId: user.id)
    }
    
    private func createSampleChatRooms(teamMembers: [TeamMember], projects: [Project]) -> [ChatRoom] {
        let project = projects.first!
        let memberIds = teamMembers.map { $0.id }
        
        return [
            ChatRoom(name: "General Discussion", type: .group, participantIds: memberIds),
            ChatRoom(name: "\(project.name) Team", type: .project, participantIds: memberIds, projectId: project.id),
            ChatRoom(name: "Alex & Sarah", type: .direct, participantIds: Array(memberIds.prefix(2)))
        ]
    }
    
    private func createSampleSmartSuggestions() -> [SmartSuggestion] {
        return [
            SmartSuggestion(title: "Delegate High-Priority Task", description: "Consider delegating 'Implement authentication system' to reduce your workload", type: .taskDelegation, priority: 4),
            SmartSuggestion(title: "Adjust Project Deadline", description: "Based on current progress, consider extending the TaskBoost Mobile App deadline by 2 weeks", type: .deadlineAdjustment, priority: 3),
            SmartSuggestion(title: "Team Collaboration Opportunity", description: "Mike and Emma could collaborate on the UI implementation task", type: .teamCollaboration, priority: 2)
        ]
    }
    
    private func createSampleCrossTeamObjectives(teamMembers: [TeamMember]) -> [CrossTeamObjective] {
        let creator = teamMembers.first!
        let teamIds = teamMembers.map { $0.id }
        
        return [
            CrossTeamObjective(title: "Improve Team Productivity by 25%", description: "Increase overall team productivity through better processes and tools", targetDate: Calendar.current.date(byAdding: .month, value: 6, to: Date())!, ownerTeamIds: [teamIds[0]], createdBy: creator.id),
            CrossTeamObjective(title: "Launch Mobile App Successfully", description: "Successfully launch the TaskBoost mobile app with high user satisfaction", targetDate: Calendar.current.date(byAdding: .month, value: 4, to: Date())!, ownerTeamIds: teamIds, createdBy: creator.id)
        ]
    }
}
