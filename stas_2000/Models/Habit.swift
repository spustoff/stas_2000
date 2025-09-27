//
//  Habit.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation

struct Habit: Identifiable, Codable, Hashable {
    let id = UUID()
    var title: String
    var description: String
    var category: HabitCategory
    var frequency: HabitFrequency
    var targetValue: Int // e.g., 1 for daily, 5 for weekly
    var unit: String // e.g., "times", "minutes", "hours"
    var color: String
    var iconName: String
    var isActive: Bool
    var createdAt: Date
    var startDate: Date
    var endDate: Date?
    var streak: Int
    var longestStreak: Int
    var completions: [HabitCompletion]
    var reminders: [HabitReminder]
    var userId: UUID
    
    enum HabitCategory: String, CaseIterable, Codable {
        case productivity = "Productivity"
        case health = "Health"
        case learning = "Learning"
        case communication = "Communication"
        case organization = "Organization"
        case creativity = "Creativity"
        case leadership = "Leadership"
        case wellbeing = "Well-being"
        
        var color: String {
            switch self {
            case .productivity: return "#fcc418"
            case .health: return "#3cc45b"
            case .learning: return "#007aff"
            case .communication: return "#ff9500"
            case .organization: return "#8e8e93"
            case .creativity: return "#af52de"
            case .leadership: return "#ff3b30"
            case .wellbeing: return "#32d74b"
            }
        }
        
        var iconName: String {
            switch self {
            case .productivity: return "chart.line.uptrend.xyaxis"
            case .health: return "heart.fill"
            case .learning: return "book.fill"
            case .communication: return "bubble.left.and.bubble.right.fill"
            case .organization: return "folder.fill"
            case .creativity: return "paintbrush.fill"
            case .leadership: return "person.3.fill"
            case .wellbeing: return "leaf.fill"
            }
        }
    }
    
    enum HabitFrequency: String, CaseIterable, Codable {
        case daily = "Daily"
        case weekly = "Weekly"
        case monthly = "Monthly"
        case custom = "Custom"
        
        var daysInterval: Int {
            switch self {
            case .daily: return 1
            case .weekly: return 7
            case .monthly: return 30
            case .custom: return 1
            }
        }
    }
    
    init(title: String, description: String = "", category: HabitCategory, frequency: HabitFrequency = .daily, targetValue: Int = 1, unit: String = "times", userId: UUID) {
        self.title = title
        self.description = description
        self.category = category
        self.frequency = frequency
        self.targetValue = targetValue
        self.unit = unit
        self.color = category.color
        self.iconName = category.iconName
        self.isActive = true
        self.createdAt = Date()
        self.startDate = Date()
        self.endDate = nil
        self.streak = 0
        self.longestStreak = 0
        self.completions = []
        self.reminders = []
        self.userId = userId
    }
    
    var currentStreak: Int {
        calculateCurrentStreak()
    }
    
    var completionRate: Double {
        let totalDays = Calendar.current.dateComponents([.day], from: startDate, to: Date()).day ?? 0
        guard totalDays > 0 else { return 0.0 }
        
        let expectedCompletions = totalDays / frequency.daysInterval
        let actualCompletions = completions.count
        
        return min(Double(actualCompletions) / Double(expectedCompletions), 1.0)
    }
    
    func isCompletedToday() -> Bool {
        let today = Calendar.current.startOfDay(for: Date())
        return completions.contains { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: today)
        }
    }
    
    func completionsForDate(_ date: Date) -> [HabitCompletion] {
        let targetDate = Calendar.current.startOfDay(for: date)
        return completions.filter { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: targetDate)
        }
    }
    
    func completionsForWeek(_ date: Date) -> [HabitCompletion] {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: date) else {
            return []
        }
        
        return completions.filter { completion in
            weekInterval.contains(completion.date)
        }
    }
    
    mutating func addCompletion(value: Int = 1, note: String = "") {
        let completion = HabitCompletion(value: value, note: note)
        completions.append(completion)
        updateStreak()
    }
    
    mutating func removeCompletion(_ completionId: UUID) {
        completions.removeAll { $0.id == completionId }
        updateStreak()
    }
    
    private mutating func updateStreak() {
        streak = calculateCurrentStreak()
        if streak > longestStreak {
            longestStreak = streak
        }
    }
    
    private func calculateCurrentStreak() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var currentDate = today
        var streakCount = 0
        
        // Check if today is completed
        if !isCompletedForDate(currentDate) {
            // If today is not completed, check yesterday
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
        }
        
        while isCompletedForDate(currentDate) {
            streakCount += 1
            currentDate = calendar.date(byAdding: .day, value: -frequency.daysInterval, to: currentDate) ?? currentDate
        }
        
        return streakCount
    }
    
    private func isCompletedForDate(_ date: Date) -> Bool {
        return completions.contains { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: date)
        }
    }
}

struct HabitCompletion: Identifiable, Codable, Hashable {
    let id = UUID()
    var date: Date
    var value: Int // actual value completed
    var note: String
    
    init(value: Int = 1, note: String = "") {
        self.date = Date()
        self.value = value
        self.note = note
    }
}

struct HabitReminder: Identifiable, Codable, Hashable {
    let id = UUID()
    var time: String // "09:00"
    var days: [Int] // 1-7, Monday to Sunday
    var isEnabled: Bool
    var message: String
    
    init(time: String, days: [Int] = [1, 2, 3, 4, 5], message: String = "") {
        self.time = time
        self.days = days
        self.isEnabled = true
        self.message = message
    }
}

// MARK: - Sample Habits for Business Productivity
extension Habit {
    static func sampleBusinessHabits(userId: UUID) -> [Habit] {
        return [
            Habit(title: "Daily Standup Preparation", 
                  description: "Review yesterday's progress and plan today's priorities", 
                  category: .productivity, 
                  frequency: .daily, 
                  targetValue: 1, 
                  unit: "times", 
                  userId: userId),
            
            Habit(title: "Team Check-in", 
                  description: "Connect with team members and offer support", 
                  category: .communication, 
                  frequency: .daily, 
                  targetValue: 1, 
                  unit: "times", 
                  userId: userId),
            
            Habit(title: "Skill Development", 
                  description: "Dedicate time to learning new skills or technologies", 
                  category: .learning, 
                  frequency: .daily, 
                  targetValue: 30, 
                  unit: "minutes", 
                  userId: userId),
            
            Habit(title: "Inbox Zero", 
                  description: "Process and organize all emails and messages", 
                  category: .organization, 
                  frequency: .daily, 
                  targetValue: 1, 
                  unit: "times", 
                  userId: userId),
            
            Habit(title: "Weekly Planning", 
                  description: "Plan and prioritize tasks for the upcoming week", 
                  category: .productivity, 
                  frequency: .weekly, 
                  targetValue: 1, 
                  unit: "times", 
                  userId: userId)
        ]
    }
}
