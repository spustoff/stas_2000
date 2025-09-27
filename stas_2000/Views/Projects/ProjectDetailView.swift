//
//  ProjectDetailView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct ProjectDetailView: View {
    let project: Project
    let onSave: (Project) -> Void
    let onDelete: (Project) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Project Header
                    ProjectDetailHeader(project: project)
                    
                    // Project Stats
                    ProjectStatsSection(project: project)
                    
                    // Team Members
                    ProjectTeamSection(project: project)
                    
                    // Tasks Overview
                    ProjectTasksSection(project: project)
                    
                    // Milestones
                    ProjectMilestonesSection(project: project)
                    
                    // Objectives
                    ProjectObjectivesSection(project: project)
                }
                .padding(16)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle(project.name)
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
                        Button("Edit Project") {
                            // Edit action
                        }
                        
                        Button("Add Team Member") {
                            // Add member action
                        }
                        
                        Button("Create Task") {
                            // Create task action
                        }
                        
                        Button("Archive Project") {
                            // Archive action
                        }
                        
                        Button("Delete Project", role: .destructive) {
                            onDelete(project)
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

struct ProjectDetailHeader: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                // Project color indicator
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(hex: project.color) ?? .blue)
                    .frame(width: 6, height: 60)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(project.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    if !project.description.isEmpty {
                        Text(project.description)
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    // Status badge
                    Text(project.status.rawValue)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: project.status.color) ?? .blue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(hex: project.status.color)?.opacity(0.2) ?? .blue.opacity(0.2))
                        .cornerRadius(8)
                }
                
                Spacer()
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct ProjectStatsSection: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Project Overview")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                StatCard(
                    title: "Tasks",
                    value: "\(project.taskIds.count)",
                    subtitle: "Total",
                    color: Color(hex: "#fcc418") ?? .yellow,
                    icon: "list.bullet"
                )
                
                StatCard(
                    title: "Team",
                    value: "\(project.teamMemberIds.count)",
                    subtitle: "Members",
                    color: Color(hex: "#3cc45b") ?? .green,
                    icon: "person.3.fill"
                )
                
                StatCard(
                    title: "Progress",
                    value: "0%",
                    subtitle: "Complete",
                    color: Color(hex: "#007aff") ?? .blue,
                    icon: "chart.pie.fill"
                )
                
                StatCard(
                    title: "Days Left",
                    value: daysRemaining,
                    subtitle: "Remaining",
                    color: Color(hex: "#ff9500") ?? .orange,
                    icon: "calendar"
                )
            }
        }
    }
    
    private var daysRemaining: String {
        guard let endDate = project.endDate else { return "∞" }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: endDate).day ?? 0
        return days > 0 ? "\(days)" : "0"
    }
}

struct ProjectTeamSection: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Team Members")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("View All") {
                    // View all team members
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
            }
            
            if project.teamMemberIds.isEmpty {
                Text("No team members assigned")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            } else {
                VStack(spacing: 8) {
                    ForEach(project.teamMemberIds.prefix(3), id: \.self) { memberId in
                        HStack {
                            Circle()
                                .fill(Color(hex: "#fcc418") ?? .yellow)
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Text("👤")
                                        .font(.system(size: 16))
                                )
                            
                            Text("Team Member")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text("Active")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                
                if project.teamMemberIds.count > 3 {
                    Text("+ \(project.teamMemberIds.count - 3) more members")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.horizontal, 12)
                }
            }
        }
    }
}

struct ProjectTasksSection: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Tasks")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("View All") {
                    // View all tasks
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
            }
            
            if project.taskIds.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "list.bullet")
                        .font(.system(size: 32))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text("No tasks yet")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    
                    Text("Create your first task to get started")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Button("Create Task") {
                        // Create task action
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color(hex: "#fcc418") ?? .yellow)
                    .cornerRadius(16)
                }
                .padding(20)
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            } else {
                VStack(spacing: 8) {
                    ForEach(project.taskIds.prefix(5), id: \.self) { taskId in
                        HStack {
                            Circle()
                                .fill(Color(hex: "#fcc418") ?? .yellow)
                                .frame(width: 8, height: 8)
                            
                            Text("Project Task")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text("In Progress")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: "#fcc418")?.opacity(0.2) ?? .yellow.opacity(0.2))
                                .cornerRadius(4)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                
                if project.taskIds.count > 5 {
                    Text("+ \(project.taskIds.count - 5) more tasks")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.horizontal, 12)
                }
            }
        }
    }
}

struct ProjectMilestonesSection: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Milestones")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("Add Milestone") {
                    // Add milestone action
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
            }
            
            if project.milestones.isEmpty {
                Text("No milestones set")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            } else {
                VStack(spacing: 8) {
                    ForEach(project.milestones) { milestone in
                        HStack {
                            Image(systemName: milestone.isCompleted ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(milestone.isCompleted ? Color(hex: "#3cc45b") ?? .green : .white.opacity(0.6))
                                .font(.system(size: 16))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(milestone.title)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                                    .strikethrough(milestone.isCompleted)
                                
                                Text(milestone.targetDate.formatted(date: .abbreviated, time: .omitted))
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            Spacer()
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

struct ProjectObjectivesSection: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Objectives")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("Add Objective") {
                    // Add objective action
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
            }
            
            if project.objectives.isEmpty {
                Text("No objectives defined")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            } else {
                VStack(spacing: 8) {
                    ForEach(project.objectives) { objective in
                        HStack {
                            Image(systemName: objective.isCompleted ? "target" : "scope")
                                .foregroundColor(objective.isCompleted ? Color(hex: "#3cc45b") ?? .green : Color(hex: "#fcc418") ?? .yellow)
                                .font(.system(size: 16))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(objective.title)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                                    .strikethrough(objective.isCompleted)
                                
                                if let targetDate = objective.targetDate {
                                    Text("Target: \(targetDate.formatted(date: .abbreviated, time: .omitted))")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                            
                            Spacer()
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

#Preview {
    ProjectDetailView(
        project: Project(name: "Sample Project", ownerId: UUID()),
        onSave: { _ in },
        onDelete: { _ in }
    )
}
