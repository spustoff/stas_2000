//
//  Task.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation

struct TaskItem: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var description: String
    var dueDate: Date?
    var priority: Priority
    var status: TaskStatus
    var projectId: UUID?
    var assignedToId: UUID?
    var createdAt: Date
    var updatedAt: Date
    var timeSpent: TimeInterval // in seconds
    var estimatedTime: TimeInterval? // in seconds
    var tags: [String]
    var subtasks: [Subtask]
    var attachments: [String] // file paths or URLs
    
    enum Priority: String, CaseIterable, Codable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        case urgent = "Urgent"
        
        var color: String {
            switch self {
            case .low: return "#3cc45b"
            case .medium: return "#fcc418"
            case .high: return "#ff9500"
            case .urgent: return "#ff3b30"
            }
        }
        
        var sortOrder: Int {
            switch self {
            case .low: return 0
            case .medium: return 1
            case .high: return 2
            case .urgent: return 3
            }
        }
    }
    
    enum TaskStatus: String, CaseIterable, Codable {
        case todo = "To Do"
        case inProgress = "In Progress"
        case review = "Review"
        case completed = "Completed"
        case cancelled = "Cancelled"
        
        var color: String {
            switch self {
            case .todo: return "#8e8e93"
            case .inProgress: return "#fcc418"
            case .review: return "#ff9500"
            case .completed: return "#3cc45b"
            case .cancelled: return "#ff3b30"
            }
        }
    }
    
    init(title: String, description: String = "", priority: Priority = .medium, projectId: UUID? = nil, assignedToId: UUID? = nil, dueDate: Date? = nil) {
        self.title = title
        self.description = description
        self.priority = priority
        self.status = .todo
        self.projectId = projectId
        self.assignedToId = assignedToId
        self.dueDate = dueDate
        self.createdAt = Date()
        self.updatedAt = Date()
        self.timeSpent = 0
        self.estimatedTime = nil
        self.tags = []
        self.subtasks = []
        self.attachments = []
    }
    
    var isOverdue: Bool {
        guard let dueDate = dueDate else { return false }
        return dueDate < Date() && status != .completed
    }
    
    var completionPercentage: Double {
        guard !subtasks.isEmpty else {
            return status == .completed ? 1.0 : 0.0
        }
        let completedSubtasks = subtasks.filter { $0.isCompleted }.count
        return Double(completedSubtasks) / Double(subtasks.count)
    }
    
    mutating func updateStatus(_ newStatus: TaskStatus) {
        self.status = newStatus
        self.updatedAt = Date()
    }
    
    mutating func addTimeSpent(_ seconds: TimeInterval) {
        self.timeSpent += seconds
        self.updatedAt = Date()
    }
}

struct Subtask: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    
    init(title: String) {
        self.title = title
        self.isCompleted = false
        self.createdAt = Date()
    }
}
