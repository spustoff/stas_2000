//
//  TeamMember.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation

struct TeamMember: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var email: String
    var role: Role
    var avatar: String? // URL or local path
    var department: String
    var skills: [String]
    var isActive: Bool
    var joinedAt: Date
    var lastActiveAt: Date
    var workingHours: WorkingHours
    var preferences: UserPreferences
    var achievements: [Achievement]
    var stats: UserStats
    
    enum Role: String, CaseIterable, Codable {
        case admin = "Admin"
        case projectManager = "Project Manager"
        case teamLead = "Team Lead"
        case developer = "Developer"
        case designer = "Designer"
        case analyst = "Analyst"
        case member = "Member"
        
        var permissions: [Permission] {
            switch self {
            case .admin:
                return Permission.allCases
            case .projectManager:
                return [.createProject, .editProject, .deleteProject, .assignTasks, .viewReports, .manageTeam]
            case .teamLead:
                return [.createProject, .editProject, .assignTasks, .viewReports]
            case .developer, .designer, .analyst:
                return [.createTask, .editTask, .viewReports]
            case .member:
                return [.createTask, .editTask]
            }
        }
    }
    
    enum Permission: String, CaseIterable, Codable {
        case createProject = "Create Project"
        case editProject = "Edit Project"
        case deleteProject = "Delete Project"
        case createTask = "Create Task"
        case editTask = "Edit Task"
        case deleteTask = "Delete Task"
        case assignTasks = "Assign Tasks"
        case viewReports = "View Reports"
        case manageTeam = "Manage Team"
    }
    
    init(name: String, email: String, role: Role = .member, department: String = "") {
        self.name = name
        self.email = email
        self.role = role
        self.avatar = nil
        self.department = department
        self.skills = []
        self.isActive = true
        self.joinedAt = Date()
        self.lastActiveAt = Date()
        self.workingHours = WorkingHours()
        self.preferences = UserPreferences()
        self.achievements = []
        self.stats = UserStats()
    }
    
    func hasPermission(_ permission: Permission) -> Bool {
        return role.permissions.contains(permission)
    }
    
    mutating func updateLastActive() {
        lastActiveAt = Date()
    }
    
    mutating func addSkill(_ skill: String) {
        if !skills.contains(skill) {
            skills.append(skill)
        }
    }
    
    mutating func removeSkill(_ skill: String) {
        skills.removeAll { $0 == skill }
    }
}

struct WorkingHours: Codable, Hashable {
    var startTime: String // "09:00"
    var endTime: String // "17:00"
    var timeZone: String
    var workingDays: [Int] // 1-7, Monday to Sunday
    
    init() {
        self.startTime = "09:00"
        self.endTime = "17:00"
        self.timeZone = TimeZone.current.identifier
        self.workingDays = [1, 2, 3, 4, 5] // Monday to Friday
    }
}

struct UserPreferences: Codable, Hashable {
    var notificationsEnabled: Bool
    var emailNotifications: Bool
    var pushNotifications: Bool
    var taskViewStyle: TaskViewStyle
    var theme: AppTheme
    var language: String
    
    enum TaskViewStyle: String, CaseIterable, Codable {
        case list = "List"
        case kanban = "Kanban"
        case calendar = "Calendar"
    }
    
    enum AppTheme: String, CaseIterable, Codable {
        case system = "System"
        case light = "Light"
        case dark = "Dark"
    }
    
    init() {
        self.notificationsEnabled = true
        self.emailNotifications = true
        self.pushNotifications = true
        self.taskViewStyle = .list
        self.theme = .system
        self.language = "en"
    }
}

struct Achievement: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var description: String
    var iconName: String
    var unlockedAt: Date
    var category: AchievementCategory
    
    enum AchievementCategory: String, CaseIterable, Codable {
        case productivity = "Productivity"
        case collaboration = "Collaboration"
        case consistency = "Consistency"
        case leadership = "Leadership"
        case innovation = "Innovation"
    }
    
    init(title: String, description: String, iconName: String, category: AchievementCategory) {
        self.title = title
        self.description = description
        self.iconName = iconName
        self.unlockedAt = Date()
        self.category = category
    }
}

struct UserStats: Codable, Hashable {
    var tasksCompleted: Int
    var projectsCompleted: Int
    var totalTimeSpent: TimeInterval // in seconds
    var streakDays: Int
    var currentLevel: Int
    var experiencePoints: Int
    var averageTaskCompletionTime: TimeInterval // in seconds
    var collaborationScore: Double // 0.0 to 1.0
    
    init() {
        self.tasksCompleted = 0
        self.projectsCompleted = 0
        self.totalTimeSpent = 0
        self.streakDays = 0
        self.currentLevel = 1
        self.experiencePoints = 0
        self.averageTaskCompletionTime = 0
        self.collaborationScore = 0.0
    }
    
    mutating func addCompletedTask(timeSpent: TimeInterval) {
        tasksCompleted += 1
        totalTimeSpent += timeSpent
        experiencePoints += 10
        updateLevel()
        updateAverageCompletionTime()
    }
    
    mutating func addCompletedProject() {
        projectsCompleted += 1
        experiencePoints += 50
        updateLevel()
    }
    
    private mutating func updateLevel() {
        let newLevel = (experiencePoints / 100) + 1
        if newLevel > currentLevel {
            currentLevel = newLevel
        }
    }
    
    private mutating func updateAverageCompletionTime() {
        if tasksCompleted > 0 {
            averageTaskCompletionTime = totalTimeSpent / Double(tasksCompleted)
        }
    }
}
