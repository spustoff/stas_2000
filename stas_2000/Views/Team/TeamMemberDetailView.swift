//
//  TeamMemberDetailView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct TeamMemberDetailView: View {
    let member: TeamMember
    let onSave: (TeamMember) -> Void
    let onDelete: (TeamMember) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Member Header
                    TeamMemberDetailHeader(member: member)
                    
                    // Performance Stats
                    MemberPerformanceSection(member: member)
                    
                    // Skills & Role
                    MemberSkillsSection(member: member)
                    
                    // Activity & Achievements
                    MemberAchievementsSection(member: member)
                    
                    // Contact & Settings
                    MemberContactSection(member: member)
                }
                .padding(16)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle(member.name)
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
                        Button("Edit Profile") {
                            // Edit action
                        }
                        
                        Button("Send Message") {
                            // Message action
                        }
                        
                        Button("Assign Task") {
                            // Assign task action
                        }
                        
                        Button("View Projects") {
                            // View projects action
                        }
                        
                        if member.role != .admin {
                            Button("Remove from Team", role: .destructive) {
                                onDelete(member)
                            }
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

struct TeamMemberDetailHeader: View {
    let member: TeamMember
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                // Avatar
                Circle()
                    .fill(Color(hex: "#fcc418") ?? .yellow)
                    .frame(width: 80, height: 80)
                    .overlay(
                        Text(String(member.name.prefix(1)))
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                    )
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(member.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(member.role.rawValue)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    
                    if !member.department.isEmpty {
                        Text(member.department)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    HStack(spacing: 4) {
                        Circle()
                            .fill(member.isActive ? Color(hex: "#3cc45b") ?? .green : .white.opacity(0.3))
                            .frame(width: 8, height: 8)
                        
                        Text(member.isActive ? "Active" : "Inactive")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                
                Spacer()
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct MemberPerformanceSection: View {
    let member: TeamMember
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Performance")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                StatCard(
                    title: "Tasks",
                    value: "\(member.stats.tasksCompleted)",
                    subtitle: "Completed",
                    color: Color(hex: "#3cc45b") ?? .green,
                    icon: "checkmark.circle.fill"
                )
                
                StatCard(
                    title: "Projects",
                    value: "\(member.stats.projectsCompleted)",
                    subtitle: "Completed",
                    color: Color(hex: "#007aff") ?? .blue,
                    icon: "folder.fill"
                )
                
                StatCard(
                    title: "Level",
                    value: "\(member.stats.currentLevel)",
                    subtitle: "\(member.stats.experiencePoints) XP",
                    color: Color(hex: "#fcc418") ?? .yellow,
                    icon: "star.fill"
                )
                
                StatCard(
                    title: "Streak",
                    value: "\(member.stats.streakDays)",
                    subtitle: "Days",
                    color: Color(hex: "#ff9500") ?? .orange,
                    icon: "flame.fill"
                )
            }
        }
    }
}

struct MemberSkillsSection: View {
    let member: TeamMember
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Skills & Expertise")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            if member.skills.isEmpty {
                Text("No skills listed")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(member.skills, id: \.self) { skill in
                        Text(skill)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                    }
                }
            }
        }
    }
}

struct MemberAchievementsSection: View {
    let member: TeamMember
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Achievements")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            if member.achievements.isEmpty {
                Text("No achievements yet")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            } else {
                VStack(spacing: 8) {
                    ForEach(member.achievements.prefix(5)) { achievement in
                        HStack {
                            Image(systemName: achievement.iconName)
                                .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                                .font(.system(size: 20))
                                .frame(width: 32, height: 32)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(8)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(achievement.title)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                Text(achievement.description)
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.7))
                                    .lineLimit(1)
                            }
                            
                            Spacer()
                            
                            Text(timeAgo(from: achievement.unlockedAt))
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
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
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct MemberContactSection: View {
    let member: TeamMember
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Contact & Info")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "envelope")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 24)
                    
                    Text(member.email)
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
                
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 24)
                    
                    Text("Joined \(member.joinedAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
                
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 24)
                    
                    Text("Last active \(timeAgo(from: member.lastActiveAt))")
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
            }
        }
    }
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct ChatRoomView: View {
    let room: ChatRoom
    @ObservedObject var viewModel: TeamViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var messageText = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Messages List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        if room.messages.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "bubble.left.and.bubble.right")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white.opacity(0.3))
                                
                                Text("No messages yet")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                
                                Text("Start the conversation!")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            .padding(40)
                        } else {
                            ForEach(room.messages) { message in
                                ChatMessageView(message: message)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
                
                // Message Input
                HStack(spacing: 12) {
                    TextField("Type a message...", text: $messageText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(20)
                        .foregroundColor(.white)
                    
                    Button(action: sendMessage) {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(messageText.isEmpty ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 16))
                    }
                    .disabled(messageText.isEmpty)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#3e4464") ?? .blue)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle(room.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white.opacity(0.8))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("\(room.participantIds.count)") {
                        // Show participants
                    }
                    .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        
        let message = ChatMessage(
            content: messageText,
            senderId: UUID(), // Would be current user ID
            type: .text
        )
        
        viewModel.sendMessage(to: room.id, message: message)
        messageText = ""
    }
}

struct ChatMessageView: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.type == .system {
                Spacer()
                
                Text(message.content)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                
                Spacer()
            } else {
                // Regular message
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.content)
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(hex: "#fcc418") ?? .yellow)
                        .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                        .cornerRadius(16)
                    
                    Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.horizontal, 4)
                }
                
                Spacer()
            }
        }
    }
}

#Preview {
    TeamMemberDetailView(
        member: TeamMember(name: "John Doe", email: "john@example.com"),
        onSave: { _ in },
        onDelete: { _ in }
    )
}
