//
//  HabitDetailView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct HabitDetailView: View {
    let habit: Habit
    let onSave: (Habit) -> Void
    let onDelete: (Habit) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Habit Header
                    HabitDetailHeader(habit: habit)
                    
                    // Current Streak
                    HabitStreakSection(habit: habit)
                    
                    // Progress Chart
                    HabitProgressSection(habit: habit)
                    
                    // Recent Completions
                    HabitRecentCompletionsSection(habit: habit)
                    
                    // Statistics
                    HabitStatisticsSection(habit: habit)
                    
                    // Settings
                    HabitSettingsSection(habit: habit)
                }
                .padding(16)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle(habit.title)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white.opacity(0.8))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Edit Habit") {
                            // Edit action
                        }
                        
                        Button("Mark Complete") {
                            // Complete action
                        }
                        
                        Button("View History") {
                            // History action
                        }
                        
                        Button(habit.isActive ? "Pause Habit" : "Resume Habit") {
                            // Toggle active action
                        }
                        
                        Button("Delete Habit", role: .destructive) {
                            onDelete(habit)
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct HabitDetailHeader: View {
    let habit: Habit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                // Habit icon
                Image(systemName: habit.iconName)
                    .foregroundColor(Color(hex: habit.color) ?? .blue)
                    .font(.system(size: 32))
                    .frame(width: 60, height: 60)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(habit.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(habit.category.rawValue)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: habit.category.color) ?? .blue)
                    
                    Text("\(habit.frequency.rawValue) • \(habit.targetValue) \(habit.unit)")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                // Active status
                VStack {
                    Circle()
                        .fill(habit.isActive ? Color(hex: "#3cc45b") ?? .green : .white.opacity(0.3))
                        .frame(width: 12, height: 12)
                    
                    Text(habit.isActive ? "Active" : "Paused")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            if !habit.description.isEmpty {
                Text(habit.description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.top, 8)
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct HabitStreakSection: View {
    let habit: Habit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Current Streak")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(Color(hex: "#ff9500") ?? .orange)
                            .font(.system(size: 24))
                        
                        Text("\(habit.currentStreak)")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("days")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Text("Current streak")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(habit.longestStreak)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    
                    Text("Best streak")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct HabitProgressSection: View {
    let habit: Habit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Progress")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack {
                    Text("Completion Rate")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("\(Int(habit.completionRate * 100))%")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(hex: "#3cc45b") ?? .green)
                }
                
                ProgressView(value: habit.completionRate)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#3cc45b") ?? .green))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                
                HStack {
                    Text("Completed today")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Spacer()
                    
                    Image(systemName: habit.isCompletedToday() ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(habit.isCompletedToday() ? Color(hex: "#3cc45b") ?? .green : .white.opacity(0.4))
                        .font(.system(size: 16))
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct HabitRecentCompletionsSection: View {
    let habit: Habit
    
    var recentCompletions: [HabitCompletion] {
        habit.completions.suffix(7).reversed()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activity")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            if recentCompletions.isEmpty {
                Text("No completions yet")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            } else {
                VStack(spacing: 8) {
                    ForEach(recentCompletions) { completion in
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color(hex: "#3cc45b") ?? .green)
                                .font(.system(size: 16))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Completed")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                                
                                Text(completion.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            Spacer()
                            
                            if completion.value > 1 {
                                Text("\(completion.value)x")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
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

struct HabitStatisticsSection: View {
    let habit: Habit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                StatCard(
                    title: "Total",
                    value: "\(habit.completions.count)",
                    subtitle: "Completions",
                    color: Color(hex: "#fcc418") ?? .yellow,
                    icon: "checkmark.circle.fill"
                )
                
                StatCard(
                    title: "Success",
                    value: "\(Int(habit.completionRate * 100))%",
                    subtitle: "Rate",
                    color: Color(hex: "#3cc45b") ?? .green,
                    icon: "chart.line.uptrend.xyaxis"
                )
                
                StatCard(
                    title: "Best",
                    value: "\(habit.longestStreak)",
                    subtitle: "Streak",
                    color: Color(hex: "#ff9500") ?? .orange,
                    icon: "flame.fill"
                )
                
                StatCard(
                    title: "Days",
                    value: "\(daysSinceStart)",
                    subtitle: "Active",
                    color: Color(hex: "#007aff") ?? .blue,
                    icon: "calendar"
                )
            }
        }
    }
    
    private var daysSinceStart: Int {
        Calendar.current.dateComponents([.day], from: habit.startDate, to: Date()).day ?? 0
    }
}

struct HabitSettingsSection: View {
    let habit: Habit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "bell")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 24)
                    
                    Text("Reminders")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("\(habit.reminders.count) set")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.4))
                        .font(.system(size: 12))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
                
                HStack {
                    Image(systemName: "chart.bar")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 24)
                    
                    Text("View Analytics")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.4))
                        .font(.system(size: 12))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
                
                HStack {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 24)
                    
                    Text("Share Progress")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.4))
                        .font(.system(size: 12))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
            }
        }
    }
}

#Preview {
    HabitDetailView(
        habit: Habit(title: "Sample Habit", category: .productivity, userId: UUID()),
        onSave: { _ in },
        onDelete: { _ in }
    )
}
