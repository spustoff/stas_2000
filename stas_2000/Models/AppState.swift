//
//  AppState.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation
import SwiftUI

struct AppState: Codable {
    var currentUser: TeamMember?
    var hasCompletedOnboarding: Bool
    var selectedTab: MainTab
    var isFirstLaunch: Bool
    var appVersion: String
    var lastSyncDate: Date?
    var notificationSettings: NotificationSettings
    var privacySettings: PrivacySettings
    
    enum MainTab: String, CaseIterable, Codable {
        case dashboard = "Dashboard"
        case projects = "Projects"
        case tasks = "Tasks"
        case team = "Team"
        case habits = "Habits"
        case reports = "Reports"
        
        var iconName: String {
            switch self {
            case .dashboard: return "house.fill"
            case .projects: return "folder.fill"
            case .tasks: return "checkmark.circle.fill"
            case .team: return "person.3.fill"
            case .habits: return "chart.line.uptrend.xyaxis"
            case .reports: return "chart.bar.fill"
            }
        }
        
        var title: String {
            return self.rawValue
        }
    }
    
    init() {
        self.currentUser = nil
        self.hasCompletedOnboarding = false
        self.selectedTab = .dashboard
        self.isFirstLaunch = true
        self.appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        self.lastSyncDate = nil
        self.notificationSettings = NotificationSettings()
        self.privacySettings = PrivacySettings()
    }
}

struct NotificationSettings: Codable {
    var pushNotificationsEnabled: Bool
    var emailNotificationsEnabled: Bool
    var taskReminders: Bool
    var projectUpdates: Bool
    var teamMessages: Bool
    var habitReminders: Bool
    var weeklyReports: Bool
    var achievementNotifications: Bool
    var quietHoursEnabled: Bool
    var quietHoursStart: String // "22:00"
    var quietHoursEnd: String // "08:00"
    
    init() {
        self.pushNotificationsEnabled = true
        self.emailNotificationsEnabled = true
        self.taskReminders = true
        self.projectUpdates = true
        self.teamMessages = true
        self.habitReminders = true
        self.weeklyReports = true
        self.achievementNotifications = true
        self.quietHoursEnabled = false
        self.quietHoursStart = "22:00"
        self.quietHoursEnd = "08:00"
    }
}

struct PrivacySettings: Codable {
    var shareUsageData: Bool
    var sharePerformanceData: Bool
    var allowAnalytics: Bool
    var showOnlineStatus: Bool
    var allowDirectMessages: Bool
    var shareProfileWithTeam: Bool
    var dataRetentionDays: Int
    
    init() {
        self.shareUsageData = false
        self.sharePerformanceData = false
        self.allowAnalytics = false
        self.showOnlineStatus = true
        self.allowDirectMessages = true
        self.shareProfileWithTeam = true
        self.dataRetentionDays = 365
    }
}

// MARK: - Smart Suggestions
struct SmartSuggestion: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var type: SuggestionType
    var priority: Int // 1-5, higher is more important
    var actionData: [String: String] // flexible data for different actions
    var createdAt: Date
    var isRead: Bool
    var isDismissed: Bool
    
    enum SuggestionType: String, CaseIterable, Codable {
        case taskDelegation = "Task Delegation"
        case deadlineAdjustment = "Deadline Adjustment"
        case resourceAllocation = "Resource Allocation"
        case habitRecommendation = "Habit Recommendation"
        case teamCollaboration = "Team Collaboration"
        case skillDevelopment = "Skill Development"
        case workloadBalance = "Workload Balance"
        case processImprovement = "Process Improvement"
        
        var iconName: String {
            switch self {
            case .taskDelegation: return "person.2.fill"
            case .deadlineAdjustment: return "calendar.badge.exclamationmark"
            case .resourceAllocation: return "chart.pie.fill"
            case .habitRecommendation: return "star.fill"
            case .teamCollaboration: return "person.3.fill"
            case .skillDevelopment: return "graduationcap.fill"
            case .workloadBalance: return "scale.3d"
            case .processImprovement: return "arrow.up.circle.fill"
            }
        }
        
        var color: String {
            switch self {
            case .taskDelegation: return "#fcc418"
            case .deadlineAdjustment: return "#ff9500"
            case .resourceAllocation: return "#007aff"
            case .habitRecommendation: return "#3cc45b"
            case .teamCollaboration: return "#af52de"
            case .skillDevelopment: return "#ff3b30"
            case .workloadBalance: return "#8e8e93"
            case .processImprovement: return "#32d74b"
            }
        }
    }
    
    init(title: String, description: String, type: SuggestionType, priority: Int = 3, actionData: [String: String] = [:]) {
        self.title = title
        self.description = description
        self.type = type
        self.priority = priority
        self.actionData = actionData
        self.createdAt = Date()
        self.isRead = false
        self.isDismissed = false
    }
}

// MARK: - Cross-team Objectives
struct CrossTeamObjective: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var targetDate: Date
    var status: ObjectiveStatus
    var priority: ObjectivePriority
    var ownerTeamIds: [UUID]
    var contributingTeamIds: [UUID]
    var linkedProjectIds: [UUID]
    var linkedTaskIds: [UUID]
    var keyResults: [KeyResult]
    var progress: Double // 0.0 to 1.0
    var createdAt: Date
    var updatedAt: Date
    var createdBy: UUID
    
    enum ObjectiveStatus: String, CaseIterable, Codable {
        case draft = "Draft"
        case active = "Active"
        case onTrack = "On Track"
        case atRisk = "At Risk"
        case completed = "Completed"
        case cancelled = "Cancelled"
        
        var color: String {
            switch self {
            case .draft: return "#8e8e93"
            case .active: return "#007aff"
            case .onTrack: return "#3cc45b"
            case .atRisk: return "#ff9500"
            case .completed: return "#32d74b"
            case .cancelled: return "#ff3b30"
            }
        }
    }
    
    enum ObjectivePriority: String, CaseIterable, Codable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        case critical = "Critical"
        
        var color: String {
            switch self {
            case .low: return "#3cc45b"
            case .medium: return "#fcc418"
            case .high: return "#ff9500"
            case .critical: return "#ff3b30"
            }
        }
        
        var sortOrder: Int {
            switch self {
            case .low: return 0
            case .medium: return 1
            case .high: return 2
            case .critical: return 3
            }
        }
    }
    
    init(title: String, description: String, targetDate: Date, ownerTeamIds: [UUID], createdBy: UUID) {
        self.title = title
        self.description = description
        self.targetDate = targetDate
        self.status = .draft
        self.priority = .medium
        self.ownerTeamIds = ownerTeamIds
        self.contributingTeamIds = []
        self.linkedProjectIds = []
        self.linkedTaskIds = []
        self.keyResults = []
        self.progress = 0.0
        self.createdAt = Date()
        self.updatedAt = Date()
        self.createdBy = createdBy
    }
    
    mutating func updateProgress() {
        guard !keyResults.isEmpty else {
            progress = 0.0
            return
        }
        
        let totalProgress = keyResults.reduce(0.0) { $0 + $1.progress }
        progress = totalProgress / Double(keyResults.count)
        updatedAt = Date()
        
        // Update status based on progress
        if progress >= 1.0 {
            status = .completed
        } else if progress >= 0.7 {
            status = .onTrack
        } else if targetDate < Date() {
            status = .atRisk
        } else {
            status = .active
        }
    }
}

struct KeyResult: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var targetValue: Double
    var currentValue: Double
    var unit: String
    var progress: Double // 0.0 to 1.0
    var isCompleted: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(title: String, description: String = "", targetValue: Double, unit: String = "") {
        self.title = title
        self.description = description
        self.targetValue = targetValue
        self.currentValue = 0.0
        self.unit = unit
        self.progress = 0.0
        self.isCompleted = false
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    mutating func updateProgress(newValue: Double) {
        currentValue = min(newValue, targetValue)
        progress = targetValue > 0 ? currentValue / targetValue : 0.0
        isCompleted = progress >= 1.0
        updatedAt = Date()
    }
}
