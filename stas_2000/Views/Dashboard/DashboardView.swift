//
//  DashboardView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var projectViewModel = ProjectViewModel()
    @StateObject private var habitViewModel = HabitViewModel()
    @StateObject private var teamViewModel = TeamViewModel()
    @State private var smartSuggestions: [SmartSuggestion] = []
    @State private var showingSmartSuggestions = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Header
                    DashboardHeaderView()
                    
                    // Quick Stats
                    QuickStatsView(
                        taskStats: taskViewModel.taskStats,
                        projectStats: projectViewModel.projectStats,
                        habitStats: habitViewModel.habitStats,
                        teamStats: teamViewModel.teamStats
                    )
                    
                    // Smart Suggestions
                    if !smartSuggestions.isEmpty {
                        SmartSuggestionsCardView(suggestions: smartSuggestions) {
                            showingSmartSuggestions = true
                        }
                    }
                    
                    // Today's Focus
                    TodaysFocusView(
                        todaysTasks: taskViewModel.tasksDueToday(),
                        habitsToComplete: habitViewModel.habitsNeedingAttention()
                    )
                    
                    // Recent Activity
                    RecentActivityView(
                        recentTasks: Array(taskViewModel.tasks.prefix(5)),
                        recentProjects: Array(projectViewModel.projects.prefix(3))
                    )
                    
                    // Team Performance
                    DashboardTeamPerformanceView(
                        topPerformers: teamViewModel.topPerformers(limit: 3),
                        recentlyJoined: teamViewModel.recentlyJoined(days: 7)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationBarHidden(true)
        }
        .onAppear {
            loadSmartSuggestions()
        }
        .sheet(isPresented: $showingSmartSuggestions) {
            SmartSuggestionsDetailView(suggestions: smartSuggestions)
        }
    }
    
    private func loadSmartSuggestions() {
        Task {
            do {
                let suggestions = try await DataService.shared.loadSmartSuggestions()
                await MainActor.run {
                    self.smartSuggestions = suggestions.filter { !$0.isDismissed }.prefix(3).map { $0 }
                }
            } catch {
                print("Error loading smart suggestions: \(error)")
            }
        }
    }
}

struct DashboardHeaderView: View {
    @State private var currentTime = Date()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Ready to boost your productivity?")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                Button(action: {
                    // Profile action
                }) {
                    Circle()
                        .fill(Color(hex: "#fcc418") ?? .yellow)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                                .font(.system(size: 20))
                        )
                }
            }
            
            Text(currentTime.formatted(date: .complete, time: .omitted))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(.horizontal, 4)
        .padding(.top, 20)
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
                currentTime = Date()
            }
        }
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: currentTime)
        switch hour {
        case 5..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        case 17..<22:
            return "Good Evening"
        default:
            return "Good Night"
        }
    }
}

struct QuickStatsView: View {
    let taskStats: TaskStats
    let projectStats: ProjectStats
    let habitStats: HabitStats
    let teamStats: TeamStats
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Overview")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                StatCard(
                    title: "Tasks",
                    value: "\(taskStats.completed)/\(taskStats.total)",
                    subtitle: "Completed",
                    color: Color(hex: "#3cc45b") ?? .green,
                    icon: "checkmark.circle.fill"
                )
                
                StatCard(
                    title: "Projects",
                    value: "\(projectStats.active)",
                    subtitle: "Active",
                    color: Color(hex: "#fcc418") ?? .yellow,
                    icon: "folder.fill"
                )
                
                StatCard(
                    title: "Habits",
                    value: "\(habitStats.completedToday)",
                    subtitle: "Today",
                    color: Color(hex: "#007aff") ?? .blue,
                    icon: "chart.line.uptrend.xyaxis"
                )
                
                StatCard(
                    title: "Team",
                    value: "\(teamStats.activeMembers)",
                    subtitle: "Active",
                    color: Color(hex: "#af52de") ?? .purple,
                    icon: "person.3.fill"
                )
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 20))
                
                Spacer()
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct SmartSuggestionsCardView: View {
    let suggestions: [SmartSuggestion]
    let onTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Smart Suggestions")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("View All") {
                    onTap()
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
            }
            .padding(.horizontal, 4)
            
            VStack(spacing: 12) {
                ForEach(suggestions.prefix(2)) { suggestion in
                    SuggestionRowView(suggestion: suggestion)
                }
            }
        }
    }
}

struct SuggestionRowView: View {
    let suggestion: SmartSuggestion
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: suggestion.type.iconName)
                .foregroundColor(Color(hex: suggestion.type.color) ?? .blue)
                .font(.system(size: 16))
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(suggestion.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(suggestion.description)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.white.opacity(0.4))
                .font(.system(size: 12))
        }
        .padding(12)
        .background(Color.white.opacity(0.1))
        .cornerRadius(8)
    }
}

struct TodaysFocusView: View {
    let todaysTasks: [TaskItem]
    let habitsToComplete: [Habit]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Today's Focus")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            VStack(spacing: 12) {
                if !todaysTasks.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Due Today")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        ForEach(todaysTasks.prefix(3)) { task in
                            TaskRowView(task: task)
                        }
                    }
                }
                
                if !habitsToComplete.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Habits to Complete")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        ForEach(habitsToComplete.prefix(3)) { habit in
                            HabitRowView(habit: habit)
                        }
                    }
                }
                
                if todaysTasks.isEmpty && habitsToComplete.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color(hex: "#3cc45b") ?? .green)
                            .font(.system(size: 40))
                        
                        Text("All caught up!")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Great job staying on top of your tasks and habits")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .padding(20)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
            }
        }
    }
}

struct TaskRowView: View {
    let task: TaskItem
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: task.priority.color) ?? .blue)
                .frame(width: 8, height: 8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                if let dueDate = task.dueDate {
                    Text(dueDate.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.white.opacity(0.4))
                .font(.system(size: 10))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }
}

struct HabitRowView: View {
    let habit: Habit
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: habit.iconName)
                .foregroundColor(Color(hex: habit.color) ?? .blue)
                .font(.system(size: 16))
                .frame(width: 20, height: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text("\(habit.currentStreak) day streak")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            Button(action: {
                // Complete habit action
            }) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(Color(hex: "#3cc45b") ?? .green)
                    .font(.system(size: 20))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }
}

struct RecentActivityView: View {
    let recentTasks: [TaskItem]
    let recentProjects: [Project]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activity")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            VStack(spacing: 8) {
                ForEach(recentTasks.prefix(3)) { task in
                    ActivityRowView(
                        title: task.title,
                        subtitle: "Task updated",
                        time: task.updatedAt,
                        icon: "checkmark.circle.fill",
                        color: Color(hex: task.status.color) ?? .blue
                    )
                }
                
                ForEach(recentProjects.prefix(2)) { project in
                    ActivityRowView(
                        title: project.name,
                        subtitle: "Project updated",
                        time: project.updatedAt,
                        icon: "folder.fill",
                        color: Color(hex: project.color) ?? .blue
                    )
                }
            }
        }
    }
}

struct ActivityRowView: View {
    let title: String
    let subtitle: String
    let time: Date
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 16))
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            Text(timeAgo(from: time))
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct DashboardTeamPerformanceView: View {
    let topPerformers: [TeamMember]
    let recentlyJoined: [TeamMember]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Team Highlights")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            if !topPerformers.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Top Performers")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    ForEach(topPerformers) { member in
                        TeamMemberRowView(member: member, showStats: true)
                    }
                }
            }
            
            if !recentlyJoined.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("New Team Members")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    ForEach(recentlyJoined) { member in
                        TeamMemberRowView(member: member, showStats: false)
                    }
                }
            }
        }
    }
}

struct TeamMemberRowView: View {
    let member: TeamMember
    let showStats: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: "#fcc418") ?? .yellow)
                .frame(width: 32, height: 32)
                .overlay(
                    Text(String(member.name.prefix(1)))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(member.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(showStats ? "\(member.stats.tasksCompleted) tasks completed" : member.role.rawValue)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            if showStats {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Level \(member.stats.currentLevel)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    
                    Text("\(member.stats.experiencePoints) XP")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }
}

struct SmartSuggestionsDetailView: View {
    let suggestions: [SmartSuggestion]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(suggestions) { suggestion in
                        DetailedSuggestionCard(suggestion: suggestion)
                    }
                }
                .padding(16)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("Smart Suggestions")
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

struct DetailedSuggestionCard: View {
    let suggestion: SmartSuggestion
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: suggestion.type.iconName)
                    .foregroundColor(Color(hex: suggestion.type.color) ?? .blue)
                    .font(.system(size: 24))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(suggestion.type.rawValue)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: suggestion.type.color) ?? .blue)
                }
                
                Spacer()
                
                VStack {
                    ForEach(0..<suggestion.priority, id: \.self) { _ in
                        Circle()
                            .fill(Color(hex: "#fcc418") ?? .yellow)
                            .frame(width: 4, height: 4)
                    }
                }
            }
            
            Text(suggestion.description)
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))
                .lineLimit(nil)
            
            HStack {
                Button("Dismiss") {
                    // Dismiss suggestion
                }
                .foregroundColor(.white.opacity(0.6))
                .font(.system(size: 14, weight: .medium))
                
                Spacer()
                
                Button("Take Action") {
                    // Handle suggestion action
                }
                .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(hex: "#fcc418") ?? .yellow)
                .cornerRadius(16)
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    DashboardView()
}
