//
//  Project.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation

struct Project: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var description: String
    var color: String
    var startDate: Date
    var endDate: Date?
    var status: ProjectStatus
    var ownerId: UUID
    var teamMemberIds: [UUID]
    var taskIds: [UUID]
    var createdAt: Date
    var updatedAt: Date
    var objectives: [Objective]
    var milestones: [Milestone]
    var budget: Double?
    var tags: [String]
    
    enum ProjectStatus: String, CaseIterable, Codable {
        case planning = "Planning"
        case active = "Active"
        case onHold = "On Hold"
        case completed = "Completed"
        case cancelled = "Cancelled"
        
        var color: String {
            switch self {
            case .planning: return "#8e8e93"
            case .active: return "#fcc418"
            case .onHold: return "#ff9500"
            case .completed: return "#3cc45b"
            case .cancelled: return "#ff3b30"
            }
        }
    }
    
    init(name: String, description: String = "", color: String = "#fcc418", ownerId: UUID, endDate: Date? = nil) {
        self.name = name
        self.description = description
        self.color = color
        self.startDate = Date()
        self.endDate = endDate
        self.status = .planning
        self.ownerId = ownerId
        self.teamMemberIds = []
        self.taskIds = []
        self.createdAt = Date()
        self.updatedAt = Date()
        self.objectives = []
        self.milestones = []
        self.budget = nil
        self.tags = []
    }
    
    var isOverdue: Bool {
        guard let endDate = endDate else { return false }
        return endDate < Date() && status != .completed
    }
    
    func completionPercentage(tasks: [TaskItem]) -> Double {
        let projectTasks = tasks.filter { taskIds.contains($0.id) }
        guard !projectTasks.isEmpty else { return 0.0 }
        
        let completedTasks = projectTasks.filter { $0.status == .completed }.count
        return Double(completedTasks) / Double(projectTasks.count)
    }
    
    mutating func addTeamMember(_ memberId: UUID) {
        if !teamMemberIds.contains(memberId) {
            teamMemberIds.append(memberId)
            updatedAt = Date()
        }
    }
    
    mutating func removeTeamMember(_ memberId: UUID) {
        teamMemberIds.removeAll { $0 == memberId }
        updatedAt = Date()
    }
    
    mutating func addTask(_ taskId: UUID) {
        if !taskIds.contains(taskId) {
            taskIds.append(taskId)
            updatedAt = Date()
        }
    }
    
    mutating func removeTask(_ taskId: UUID) {
        taskIds.removeAll { $0 == taskId }
        updatedAt = Date()
    }
}

struct Objective: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var description: String
    var targetDate: Date?
    var isCompleted: Bool
    var createdAt: Date
    var linkedTaskIds: [UUID]
    
    init(title: String, description: String = "", targetDate: Date? = nil) {
        self.title = title
        self.description = description
        self.targetDate = targetDate
        self.isCompleted = false
        self.createdAt = Date()
        self.linkedTaskIds = []
    }
}

struct Milestone: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var description: String
    var targetDate: Date
    var isCompleted: Bool
    var completedDate: Date?
    var createdAt: Date
    
    init(title: String, description: String = "", targetDate: Date) {
        self.title = title
        self.description = description
        self.targetDate = targetDate
        self.isCompleted = false
        self.completedDate = nil
        self.createdAt = Date()
    }
    
    mutating func markCompleted() {
        isCompleted = true
        completedDate = Date()
    }
}
