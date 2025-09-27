//
//  HabitViewModel.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation
import SwiftUI

@MainActor
class HabitViewModel: ObservableObject {
    @Published var habits: [Habit] = []
    @Published var filteredHabits: [Habit] = []
    @Published var searchText: String = ""
    @Published var selectedFilter: HabitFilter = .all
    @Published var selectedSort: HabitSort = .created
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // Habit management
    @Published var showingHabitCreation: Bool = false
    @Published var showingHabitDetail: Bool = false
    @Published var selectedHabit: Habit?
    
    // Calendar view
    @Published var selectedDate: Date = Date()
    @Published var showingCalendarView: Bool = false
    
    enum HabitFilter: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case inactive = "Inactive"
        case productivity = "Productivity"
        case health = "Health"
        case learning = "Learning"
        case communication = "Communication"
        case completedToday = "Completed Today"
        case needsAttention = "Needs Attention"
        
        var iconName: String {
            switch self {
            case .all: return "list.bullet"
            case .active: return "checkmark.circle.fill"
            case .inactive: return "pause.circle.fill"
            case .productivity: return "chart.line.uptrend.xyaxis"
            case .health: return "heart.fill"
            case .learning: return "book.fill"
            case .communication: return "bubble.left.and.bubble.right.fill"
            case .completedToday: return "checkmark.circle"
            case .needsAttention: return "exclamationmark.triangle.fill"
            }
        }
    }
    
    enum HabitSort: String, CaseIterable {
        case created = "Created"
        case alphabetical = "Alphabetical"
        case category = "Category"
        case streak = "Streak"
        case completionRate = "Completion Rate"
        case lastCompleted = "Last Completed"
        
        var iconName: String {
            switch self {
            case .created: return "plus.circle"
            case .alphabetical: return "textformat.abc"
            case .category: return "folder"
            case .streak: return "flame.fill"
            case .completionRate: return "percent"
            case .lastCompleted: return "clock"
            }
        }
    }
    
    private let dataService = DataService.shared
    
    init() {
        loadHabits()
        setupBindings()
    }
    
    private func setupBindings() {
        $searchText
            .combineLatest($selectedFilter, $selectedSort, $habits)
            .map { [weak self] searchText, filter, sort, habits in
                self?.filterAndSortHabits(habits: habits, searchText: searchText, filter: filter, sort: sort) ?? []
            }
            .assign(to: &$filteredHabits)
    }
    
    func loadHabits() {
        isLoading = true
        errorMessage = nil
        
        Task.detached { [weak self] in
            do {
                let loadedHabits = try await self?.dataService.loadHabits() ?? []
                await MainActor.run {
                    self?.habits = loadedHabits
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
    
    func createHabit(_ habit: Habit) {
        Task.detached { [weak self] in
            do {
                let createdHabit = try await self?.dataService.createHabit(habit) ?? habit
                await MainActor.run {
                    self?.habits.append(createdHabit)
                    self?.showingHabitCreation = false
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func updateHabit(_ habit: Habit) {
        Task.detached { [weak self] in
            do {
                let updatedHabit = try await self?.dataService.updateHabit(habit) ?? habit
                await MainActor.run {
                    if let index = self?.habits.firstIndex(where: { $0.id == habit.id }) {
                        self?.habits[index] = updatedHabit
                    }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func deleteHabit(_ habit: Habit) {
        Task.detached { [weak self] in
            do {
                try await self?.dataService.deleteHabit(habit.id)
                await MainActor.run {
                    self?.habits.removeAll { $0.id == habit.id }
                }
            } catch {
                await MainActor.run {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func completeHabit(_ habitId: UUID, value: Int = 1, note: String = "") {
        guard let index = habits.firstIndex(where: { $0.id == habitId }) else { return }
        var habit = habits[index]
        habit.addCompletion(value: value, note: note)
        updateHabit(habit)
    }
    
    func toggleHabitActive(_ habitId: UUID) {
        guard let index = habits.firstIndex(where: { $0.id == habitId }) else { return }
        var habit = habits[index]
        habit.isActive.toggle()
        updateHabit(habit)
    }
    
    private func filterAndSortHabits(habits: [Habit], searchText: String, filter: HabitFilter, sort: HabitSort) -> [Habit] {
        var filtered = habits
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { habit in
                habit.title.localizedCaseInsensitiveContains(searchText) ||
                habit.description.localizedCaseInsensitiveContains(searchText) ||
                habit.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Apply category/status filter
        switch filter {
        case .all:
            break
        case .active:
            filtered = filtered.filter { $0.isActive }
        case .inactive:
            filtered = filtered.filter { !$0.isActive }
        case .productivity:
            filtered = filtered.filter { $0.category == .productivity }
        case .health:
            filtered = filtered.filter { $0.category == .health }
        case .learning:
            filtered = filtered.filter { $0.category == .learning }
        case .communication:
            filtered = filtered.filter { $0.category == .communication }
        case .completedToday:
            filtered = filtered.filter { $0.isCompletedToday() }
        case .needsAttention:
            filtered = filtered.filter { habit in
                !habit.isCompletedToday() && habit.isActive && habit.streak > 0
            }
        }
        
        // Apply sorting
        switch sort {
        case .created:
            filtered.sort { $0.createdAt > $1.createdAt }
        case .alphabetical:
            filtered.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .category:
            filtered.sort { $0.category.rawValue.localizedCaseInsensitiveCompare($1.category.rawValue) == .orderedAscending }
        case .streak:
            filtered.sort { $0.currentStreak > $1.currentStreak }
        case .completionRate:
            filtered.sort { $0.completionRate > $1.completionRate }
        case .lastCompleted:
            filtered.sort { habit1, habit2 in
                let date1 = habit1.completions.last?.date ?? Date.distantPast
                let date2 = habit2.completions.last?.date ?? Date.distantPast
                return date1 > date2
            }
        }
        
        return filtered
    }
    
    // MARK: - Habit Statistics
    
    var habitStats: HabitStats {
        let total = habits.count
        let active = habits.filter { $0.isActive }.count
        let completedToday = habits.filter { $0.isCompletedToday() }.count
        let averageStreak = habits.isEmpty ? 0.0 : Double(habits.reduce(0) { $0 + $1.currentStreak }) / Double(habits.count)
        let averageCompletionRate = habits.isEmpty ? 0.0 : habits.reduce(0.0) { $0 + $1.completionRate } / Double(habits.count)
        
        return HabitStats(
            total: total,
            active: active,
            completedToday: completedToday,
            averageStreak: averageStreak,
            averageCompletionRate: averageCompletionRate
        )
    }
    
    func habitsForCategory(_ category: Habit.HabitCategory) -> [Habit] {
        return habits.filter { $0.category == category }
    }
    
    func habitsForUser(_ userId: UUID) -> [Habit] {
        return habits.filter { $0.userId == userId }
    }
    
    func habitsCompletedToday() -> [Habit] {
        return habits.filter { $0.isCompletedToday() }
    }
    
    func habitsNeedingAttention() -> [Habit] {
        return habits.filter { habit in
            !habit.isCompletedToday() && habit.isActive && habit.streak > 0
        }
    }
    
    func topStreakHabits(limit: Int = 5) -> [Habit] {
        return habits
            .sorted { $0.currentStreak > $1.currentStreak }
            .prefix(limit)
            .map { $0 }
    }
    
    func habitsForDate(_ date: Date) -> [(Habit, [HabitCompletion])] {
        return habits.map { habit in
            (habit, habit.completionsForDate(date))
        }
    }
    
    func habitsForWeek(_ date: Date) -> [(Habit, [HabitCompletion])] {
        return habits.map { habit in
            (habit, habit.completionsForWeek(date))
        }
    }
    
    // MARK: - Calendar Functions
    
    func getCompletionsForDate(_ date: Date) -> [UUID: [HabitCompletion]] {
        var completions: [UUID: [HabitCompletion]] = [:]
        for habit in habits {
            completions[habit.id] = habit.completionsForDate(date)
        }
        return completions
    }
    
    func getStreakForDate(_ date: Date, habitId: UUID) -> Int {
        guard let habit = habits.first(where: { $0.id == habitId }) else { return 0 }
        
        let calendar = Calendar.current
        var currentDate = calendar.startOfDay(for: date)
        var streak = 0
        
        while habit.completionsForDate(currentDate).count > 0 {
            streak += 1
            currentDate = calendar.date(byAdding: .day, value: -habit.frequency.daysInterval, to: currentDate) ?? currentDate
        }
        
        return streak
    }
    
    func getDailyCompletionRate(for date: Date) -> Double {
        let activeHabits = habits.filter { $0.isActive }
        guard !activeHabits.isEmpty else { return 0.0 }
        
        let completedCount = activeHabits.filter { habit in
            !habit.completionsForDate(date).isEmpty
        }.count
        
        return Double(completedCount) / Double(activeHabits.count)
    }
    
    func getWeeklyCompletionData(for date: Date) -> [Date: Double] {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: date) else { return [:] }
        
        var weekData: [Date: Double] = [:]
        var currentDate = weekInterval.start
        
        while currentDate < weekInterval.end {
            weekData[currentDate] = getDailyCompletionRate(for: currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return weekData
    }
    
    // MARK: - Recommendations
    
    func getHabitRecommendations(for userId: UUID) -> [Habit] {
        // Return sample business habits that aren't already created
        let existingTitles = habits.map { $0.title.lowercased() }
        let sampleHabits = Habit.sampleBusinessHabits(userId: userId)
        
        return sampleHabits.filter { habit in
            !existingTitles.contains(habit.title.lowercased())
        }
    }
    
    func suggestHabitBasedOnPerformance(for userId: UUID) -> Habit? {
        // Analyze user's task completion patterns and suggest relevant habits
        // This is a simplified version - in a real app, this would use more sophisticated analysis
        
        let productivityHabits = [
            "Daily Priority Setting",
            "Time Blocking",
            "Weekly Review",
            "Email Processing",
            "Focus Sessions"
        ]
        
        let randomHabit = productivityHabits.randomElement() ?? "Daily Priority Setting"
        return Habit(
            title: randomHabit,
            description: "Suggested based on your productivity patterns",
            category: .productivity,
            frequency: .daily,
            userId: userId
        )
    }
}

struct HabitStats {
    let total: Int
    let active: Int
    let completedToday: Int
    let averageStreak: Double
    let averageCompletionRate: Double
}
