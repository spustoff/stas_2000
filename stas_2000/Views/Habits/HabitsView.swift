//
//  HabitsView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct HabitsView: View {
    @StateObject private var viewModel = HabitViewModel()
    @State private var showingFilters = false
    @State private var showingHabitDetail = false
    @State private var selectedHabit: Habit?
    @State private var selectedTab: HabitTab = .today
    
    enum HabitTab: String, CaseIterable {
        case today = "Today"
        case habits = "Habits"
        case calendar = "Calendar"
        case stats = "Stats"
        
        var iconName: String {
            switch self {
            case .today: return "sun.max.fill"
            case .habits: return "list.bullet"
            case .calendar: return "calendar"
            case .stats: return "chart.bar.fill"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab Selector
                HabitTabSelector(selectedTab: $selectedTab)
                
                // Content based on selected tab
                switch selectedTab {
                case .today:
                    TodayHabitsView(viewModel: viewModel)
                case .habits:
                    AllHabitsView(
                        viewModel: viewModel,
                        showingFilters: $showingFilters,
                        selectedHabit: $selectedHabit,
                        showingHabitDetail: $showingHabitDetail
                    )
                case .calendar:
                    HabitCalendarView(viewModel: viewModel)
                case .stats:
                    HabitStatsView(viewModel: viewModel)
                }
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("Habits")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.showingHabitCreation = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 18, weight: .semibold))
                    }
                }
            }
        }
        .sheet(isPresented: $viewModel.showingHabitCreation) {
            HabitCreationView { habit in
                viewModel.createHabit(habit)
            }
        }
        .sheet(item: $selectedHabit) { habit in
            HabitDetailView(habit: habit) { updatedHabit in
                viewModel.updateHabit(updatedHabit)
            } onDelete: { habitToDelete in
                viewModel.deleteHabit(habitToDelete)
                selectedHabit = nil
            }
        }
        .sheet(isPresented: $showingFilters) {
            HabitFiltersView(
                selectedFilter: $viewModel.selectedFilter,
                selectedSort: $viewModel.selectedSort
            )
        }
        .preferredColorScheme(.dark)
    }
}

struct HabitTabSelector: View {
    @Binding var selectedTab: HabitsView.HabitTab
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(HabitsView.HabitTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 6) {
                        Image(systemName: tab.iconName)
                            .font(.system(size: 16))
                        
                        Text(tab.rawValue)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(selectedTab == tab ? Color(hex: "#fcc418") ?? .yellow : .white.opacity(0.6))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            }
        }
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

struct TodayHabitsView: View {
    @ObservedObject var viewModel: HabitViewModel
    
    var todaysHabits: [Habit] {
        viewModel.habits.filter { $0.isActive }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Today's overview
                TodayOverviewCard(
                    completedCount: todaysHabits.filter { $0.isCompletedToday() }.count,
                    totalCount: todaysHabits.count
                )
                
                // Habits list
                if todaysHabits.isEmpty {
                    EmptyTodayHabitsView {
                        viewModel.showingHabitCreation = true
                    }
                } else {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Today's Habits")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 4)
                        
                        VStack(spacing: 12) {
                            ForEach(todaysHabits) { habit in
                                TodayHabitCardView(habit: habit) {
                                    viewModel.completeHabit(habit.id)
                                }
                            }
                        }
                    }
                }
                
                // Motivational section
                if !todaysHabits.isEmpty {
                    MotivationalSection(habits: todaysHabits)
                }
            }
            .padding(16)
            .padding(.bottom, 100)
        }
    }
}

struct TodayOverviewCard: View {
    let completedCount: Int
    let totalCount: Int
    
    var completionPercentage: Double {
        guard totalCount > 0 else { return 0.0 }
        return Double(completedCount) / Double(totalCount)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Progress")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("\(completedCount) of \(totalCount) completed")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                // Circular progress
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 8)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: completionPercentage)
                        .stroke(Color(hex: "#3cc45b") ?? .green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1.0), value: completionPercentage)
                    
                    Text("\(Int(completionPercentage * 100))%")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
            // Progress bar
            ProgressView(value: completionPercentage)
                .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#3cc45b") ?? .green))
                .scaleEffect(x: 1, y: 2, anchor: .center)
        }
        .padding(20)
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
}

struct TodayHabitCardView: View {
    let habit: Habit
    let onComplete: () -> Void
    
    var isCompleted: Bool {
        habit.isCompletedToday()
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Habit icon
            Image(systemName: habit.iconName)
                .foregroundColor(Color(hex: habit.color) ?? .blue)
                .font(.system(size: 24))
                .frame(width: 40, height: 40)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
            
            // Habit info
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .strikethrough(isCompleted)
                    .opacity(isCompleted ? 0.7 : 1.0)
                
                HStack(spacing: 12) {
                    // Streak
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(Color(hex: "#ff9500") ?? .orange)
                            .font(.system(size: 12))
                        
                        Text("\(habit.currentStreak) day streak")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    // Frequency
                    Text(habit.frequency.rawValue)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            Spacer()
            
            // Complete button
            Button(action: onComplete) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "plus.circle")
                    .foregroundColor(isCompleted ? Color(hex: "#3cc45b") ?? .green : Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 28))
            }
            .disabled(isCompleted)
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isCompleted ? Color(hex: "#3cc45b") ?? .green : Color.clear, lineWidth: 2)
        )
    }
}

struct AllHabitsView: View {
    @ObservedObject var viewModel: HabitViewModel
    @Binding var showingFilters: Bool
    @Binding var selectedHabit: Habit?
    @Binding var showingHabitDetail: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Search and Filter Bar
            HabitSearchAndFilterBar(
                searchText: $viewModel.searchText,
                selectedFilter: $viewModel.selectedFilter,
                selectedSort: $viewModel.selectedSort,
                showingFilters: $showingFilters
            )
            
            // Habits List
            if viewModel.isLoading {
                Spacer()
                ProgressView("Loading habits...")
                    .foregroundColor(.white)
                Spacer()
            } else if viewModel.filteredHabits.isEmpty {
                EmptyHabitsView(filter: viewModel.selectedFilter) {
                    viewModel.showingHabitCreation = true
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.filteredHabits) { habit in
                            HabitCardView(habit: habit) {
                                selectedHabit = habit
                                showingHabitDetail = true
                            } onToggleActive: {
                                viewModel.toggleHabitActive(habit.id)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
        }
    }
}

struct HabitSearchAndFilterBar: View {
    @Binding var searchText: String
    @Binding var selectedFilter: HabitViewModel.HabitFilter
    @Binding var selectedSort: HabitViewModel.HabitSort
    @Binding var showingFilters: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                
                TextField("Search habits...", text: $searchText)
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            
            // Filter Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FilterChip(
                        title: selectedFilter.rawValue,
                        icon: selectedFilter.iconName,
                        isSelected: true
                    ) {
                        showingFilters = true
                    }
                    
                    FilterChip(
                        title: "Sort: \(selectedSort.rawValue)",
                        icon: selectedSort.iconName,
                        isSelected: false
                    ) {
                        showingFilters = true
                    }
                    
                    Spacer(minLength: 16)
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 16)
        .background(Color(hex: "#3e4464") ?? .blue)
    }
}

struct HabitCardView: View {
    let habit: Habit
    let onTap: () -> Void
    let onToggleActive: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    // Habit icon and info
                    HStack(spacing: 12) {
                        Image(systemName: habit.iconName)
                            .foregroundColor(Color(hex: habit.color) ?? .blue)
                            .font(.system(size: 20))
                            .frame(width: 32, height: 32)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(6)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(habit.title)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.leading)
                            
                            Text(habit.category.rawValue)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: habit.category.color) ?? .blue)
                        }
                    }
                    
                    Spacer()
                    
                    // Active toggle
                    Button(action: onToggleActive) {
                        Image(systemName: habit.isActive ? "pause.circle.fill" : "play.circle.fill")
                            .foregroundColor(habit.isActive ? Color(hex: "#fcc418") ?? .yellow : .white.opacity(0.6))
                            .font(.system(size: 20))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // Stats
                HStack {
                    // Current streak
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(Color(hex: "#ff9500") ?? .orange)
                            .font(.system(size: 12))
                        
                        Text("\(habit.currentStreak)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("day streak")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    // Completion rate
                    HStack(spacing: 4) {
                        Text("\(Int(habit.completionRate * 100))%")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#3cc45b") ?? .green)
                        
                        Text("completion")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    // Frequency
                    Text(habit.frequency.rawValue)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(4)
                }
                
                // Progress bar
                ProgressView(value: habit.completionRate)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: habit.color) ?? .blue))
                    .scaleEffect(x: 1, y: 0.5, anchor: .center)
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .opacity(habit.isActive ? 1.0 : 0.6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct HabitCalendarView: View {
    @ObservedObject var viewModel: HabitViewModel
    @State private var selectedDate = Date()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Calendar
                CalendarView(selectedDate: $selectedDate, viewModel: viewModel)
                
                // Selected date habits
                SelectedDateHabitsView(date: selectedDate, viewModel: viewModel)
            }
            .padding(16)
            .padding(.bottom, 100)
        }
    }
}

struct CalendarView: View {
    @Binding var selectedDate: Date
    @ObservedObject var viewModel: HabitViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Habit Calendar")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            // Simple calendar placeholder - in a real app, you'd use a proper calendar component
            VStack(spacing: 8) {
                Text("Calendar View")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                
                Text("Selected: \(selectedDate.formatted(date: .complete, time: .omitted))")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(GraphicalDatePickerStyle())
                    .colorScheme(.dark)
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct SelectedDateHabitsView: View {
    let date: Date
    @ObservedObject var viewModel: HabitViewModel
    
    var habitsForDate: [(Habit, [HabitCompletion])] {
        viewModel.habitsForDate(date)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Habits for \(date.formatted(date: .abbreviated, time: .omitted))")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            if habitsForDate.isEmpty {
                Text("No habits tracked on this date")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            } else {
                VStack(spacing: 8) {
                    ForEach(habitsForDate, id: \.0.id) { habit, completions in
                        HStack {
                            Image(systemName: habit.iconName)
                                .foregroundColor(Color(hex: habit.color) ?? .blue)
                                .font(.system(size: 16))
                                .frame(width: 24, height: 24)
                            
                            Text(habit.title)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            if completions.isEmpty {
                                Image(systemName: "circle")
                                    .foregroundColor(.white.opacity(0.4))
                                    .font(.system(size: 16))
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color(hex: "#3cc45b") ?? .green)
                                    .font(.system(size: 16))
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }
        }
    }
}

struct HabitStatsView: View {
    @ObservedObject var viewModel: HabitViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Overall stats
                HabitStatsOverview(stats: viewModel.habitStats)
                
                // Top streak habits
                if !viewModel.topStreakHabits().isEmpty {
                    TopStreakHabitsView(habits: viewModel.topStreakHabits())
                }
                
                // Category breakdown
                CategoryBreakdownView(habits: viewModel.habits)
                
                // Weekly progress
                WeeklyProgressView(viewModel: viewModel)
            }
            .padding(16)
            .padding(.bottom, 100)
        }
    }
}

struct HabitStatsOverview: View {
    let stats: HabitStats
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Habit Overview")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                StatCard(
                    title: "Total",
                    value: "\(stats.total)",
                    subtitle: "\(stats.active) Active",
                    color: Color(hex: "#fcc418") ?? .yellow,
                    icon: "list.bullet"
                )
                
                StatCard(
                    title: "Today",
                    value: "\(stats.completedToday)",
                    subtitle: "Completed",
                    color: Color(hex: "#3cc45b") ?? .green,
                    icon: "checkmark.circle.fill"
                )
                
                StatCard(
                    title: "Avg Streak",
                    value: String(format: "%.1f", stats.averageStreak),
                    subtitle: "Days",
                    color: Color(hex: "#ff9500") ?? .orange,
                    icon: "flame.fill"
                )
                
                StatCard(
                    title: "Success Rate",
                    value: "\(Int(stats.averageCompletionRate * 100))%",
                    subtitle: "Average",
                    color: Color(hex: "#007aff") ?? .blue,
                    icon: "percent"
                )
            }
        }
    }
}

struct TopStreakHabitsView: View {
    let habits: [Habit]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Streaks")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                ForEach(Array(habits.enumerated()), id: \.element.id) { index, habit in
                    HStack {
                        // Rank
                        Text("\(index + 1)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            .frame(width: 24)
                        
                        // Habit icon
                        Image(systemName: habit.iconName)
                            .foregroundColor(Color(hex: habit.color) ?? .blue)
                            .font(.system(size: 16))
                            .frame(width: 24, height: 24)
                        
                        Text(habit.title)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(Color(hex: "#ff9500") ?? .orange)
                                .font(.system(size: 12))
                            
                            Text("\(habit.currentStreak)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
    }
}

struct CategoryBreakdownView: View {
    let habits: [Habit]
    
    var categoryCounts: [Habit.HabitCategory: Int] {
        Dictionary(grouping: habits, by: { $0.category })
            .mapValues { $0.count }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Category Breakdown")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                ForEach(categoryCounts.sorted(by: { $0.value > $1.value }), id: \.key) { category, count in
                    HStack {
                        Image(systemName: category.iconName)
                            .foregroundColor(Color(hex: category.color) ?? .blue)
                            .font(.system(size: 16))
                            .frame(width: 24, height: 24)
                        
                        Text(category.rawValue)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(count)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
    }
}

struct WeeklyProgressView: View {
    @ObservedObject var viewModel: HabitViewModel
    
    var weeklyData: [Date: Double] {
        viewModel.getWeeklyCompletionData(for: Date())
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("This Week's Progress")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            // Simple bar chart representation
            VStack(spacing: 8) {
                ForEach(weeklyData.sorted(by: { $0.key < $1.key }), id: \.key) { date, completion in
                    HStack {
                        Text(date.formatted(.dateTime.weekday(.abbreviated)))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .frame(width: 30, alignment: .leading)
                        
                        // Progress bar
                        GeometryReader { geometry in
                            HStack {
                                Rectangle()
                                    .fill(Color(hex: "#3cc45b") ?? .green)
                                    .frame(width: geometry.size.width * completion, height: 20)
                                    .cornerRadius(4)
                                
                                Spacer()
                            }
                        }
                        .frame(height: 20)
                        
                        Text("\(Int(completion * 100))%")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 40, alignment: .trailing)
                    }
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct MotivationalSection: View {
    let habits: [Habit]
    
    var motivationalMessage: String {
        let completedCount = habits.filter { $0.isCompletedToday() }.count
        let totalCount = habits.count
        
        if completedCount == totalCount {
            return "🎉 Perfect day! All habits completed!"
        } else if completedCount > totalCount / 2 {
            return "💪 Great progress! Keep it up!"
        } else if completedCount > 0 {
            return "🌟 Good start! You can do more!"
        } else {
            return "🚀 Ready to start your day?"
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Text(motivationalMessage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text("Consistency is the key to building lasting habits")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [
                    Color(hex: "#fcc418")?.opacity(0.2) ?? .yellow.opacity(0.2),
                    Color(hex: "#3cc45b")?.opacity(0.2) ?? .green.opacity(0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
}

struct EmptyTodayHabitsView: View {
    let onCreateHabit: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "sun.max")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.3))
            
            VStack(spacing: 8) {
                Text("No Habits for Today")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("Create your first habit to start building a better routine")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button(action: onCreateHabit) {
                HStack {
                    Image(systemName: "plus")
                    Text("Create Your First Habit")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color(hex: "#fcc418") ?? .yellow)
                .cornerRadius(25)
            }
        }
        .padding(40)
    }
}

struct EmptyHabitsView: View {
    let filter: HabitViewModel.HabitFilter
    let onCreateHabit: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: emptyStateIcon)
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.3))
            
            VStack(spacing: 8) {
                Text(emptyStateTitle)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(emptyStateMessage)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button(action: onCreateHabit) {
                HStack {
                    Image(systemName: "plus")
                    Text("Create Your First Habit")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color(hex: "#fcc418") ?? .yellow)
                .cornerRadius(25)
            }
            
            Spacer()
        }
    }
    
    private var emptyStateIcon: String {
        switch filter {
        case .completedToday:
            return "checkmark.circle"
        case .needsAttention:
            return "exclamationmark.triangle"
        case .active:
            return "play.circle"
        default:
            return "chart.line.uptrend.xyaxis"
        }
    }
    
    private var emptyStateTitle: String {
        switch filter {
        case .completedToday:
            return "No Completed Habits Today"
        case .needsAttention:
            return "No Habits Need Attention"
        case .active:
            return "No Active Habits"
        default:
            return "No Habits Yet"
        }
    }
    
    private var emptyStateMessage: String {
        switch filter {
        case .completedToday:
            return "Complete some habits to see them here"
        case .needsAttention:
            return "Great! All your habits are on track"
        case .active:
            return "Activate some habits to see them here"
        default:
            return "Start building better habits to boost your productivity"
        }
    }
}

struct HabitFiltersView: View {
    @Binding var selectedFilter: HabitViewModel.HabitFilter
    @Binding var selectedSort: HabitViewModel.HabitSort
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Filter by")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(HabitViewModel.HabitFilter.allCases, id: \.self) { filter in
                            FilterOptionView(
                                title: filter.rawValue,
                                icon: filter.iconName,
                                isSelected: selectedFilter == filter
                            ) {
                                selectedFilter = filter
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Sort by")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(HabitViewModel.HabitSort.allCases, id: \.self) { sort in
                            FilterOptionView(
                                title: sort.rawValue,
                                icon: sort.iconName,
                                isSelected: selectedSort == sort
                            ) {
                                selectedSort = sort
                            }
                        }
                    }
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("Filters & Sorting")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    HabitsView()
}
