//
//  TeamView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct TeamView: View {
    @StateObject private var viewModel = TeamViewModel()
    @State private var showingFilters = false
    @State private var showingMemberDetail = false
    @State private var selectedMember: TeamMember?
    @State private var selectedTab: TeamTab = .members
    
    enum TeamTab: String, CaseIterable {
        case members = "Members"
        case chat = "Chat"
        case performance = "Performance"
        
        var iconName: String {
            switch self {
            case .members: return "person.3.fill"
            case .chat: return "bubble.left.and.bubble.right.fill"
            case .performance: return "chart.bar.fill"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab Selector
                TeamTabSelector(selectedTab: $selectedTab)
                
                // Content based on selected tab
                switch selectedTab {
                case .members:
                    TeamMembersView(
                        viewModel: viewModel,
                        showingFilters: $showingFilters,
                        selectedMember: $selectedMember,
                        showingMemberDetail: $showingMemberDetail
                    )
                case .chat:
                    TeamChatView(viewModel: viewModel)
                case .performance:
                    TeamPerformanceView(viewModel: viewModel)
                }
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("Team")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        if selectedTab == .members {
                            viewModel.showingMemberCreation = true
                        } else if selectedTab == .chat {
                            viewModel.showingChatCreation = true
                        }
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 18, weight: .semibold))
                    }
                }
            }
        }
        .sheet(isPresented: $viewModel.showingMemberCreation) {
            TeamMemberCreationView { member in
                viewModel.createTeamMember(member)
            }
        }
        .sheet(item: $selectedMember) { member in
            TeamMemberDetailView(member: member) { updatedMember in
                viewModel.updateTeamMember(updatedMember)
            } onDelete: { memberToDelete in
                viewModel.deleteTeamMember(memberToDelete)
                selectedMember = nil
            }
        }
        .sheet(isPresented: $showingFilters) {
            TeamFiltersView(
                selectedFilter: $viewModel.selectedFilter,
                selectedSort: $viewModel.selectedSort
            )
        }
        .preferredColorScheme(.dark)
    }
}

struct TeamTabSelector: View {
    @Binding var selectedTab: TeamView.TeamTab
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(TeamView.TeamTab.allCases, id: \.self) { tab in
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

struct TeamMembersView: View {
    @ObservedObject var viewModel: TeamViewModel
    @Binding var showingFilters: Bool
    @Binding var selectedMember: TeamMember?
    @Binding var showingMemberDetail: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Search and Filter Bar
            TeamSearchAndFilterBar(
                searchText: $viewModel.searchText,
                selectedFilter: $viewModel.selectedFilter,
                selectedSort: $viewModel.selectedSort,
                showingFilters: $showingFilters
            )
            
            // Members List
            if viewModel.isLoading {
                Spacer()
                ProgressView("Loading team members...")
                    .foregroundColor(.white)
                Spacer()
            } else if viewModel.filteredMembers.isEmpty {
                EmptyTeamView(filter: viewModel.selectedFilter) {
                    viewModel.showingMemberCreation = true
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.filteredMembers) { member in
                            TeamMemberCardView(member: member) {
                                selectedMember = member
                                showingMemberDetail = true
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

struct TeamSearchAndFilterBar: View {
    @Binding var searchText: String
    @Binding var selectedFilter: TeamViewModel.MemberFilter
    @Binding var selectedSort: TeamViewModel.MemberSort
    @Binding var showingFilters: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                
                TextField("Search team members...", text: $searchText)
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

struct TeamMemberCardView: View {
    let member: TeamMember
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Avatar
                Circle()
                    .fill(Color(hex: "#fcc418") ?? .yellow)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Text(String(member.name.prefix(1)))
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                    )
                
                // Member info
                VStack(alignment: .leading, spacing: 4) {
                    Text(member.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text(member.role.rawValue)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    
                    if !member.department.isEmpty {
                        Text(member.department)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                
                Spacer()
                
                // Stats and status
                VStack(alignment: .trailing, spacing: 4) {
                    // Online status
                    HStack(spacing: 4) {
                        Circle()
                            .fill(member.isActive ? Color(hex: "#3cc45b") ?? .green : .white.opacity(0.3))
                            .frame(width: 8, height: 8)
                        
                        Text(member.isActive ? "Active" : "Inactive")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    // Level
                    Text("Level \(member.stats.currentLevel)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    
                    // Tasks completed
                    Text("\(member.stats.tasksCompleted) tasks")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TeamChatView: View {
    @ObservedObject var viewModel: TeamViewModel
    @State private var selectedChatRoom: ChatRoom?
    
    var body: some View {
        VStack(spacing: 16) {
            // Chat rooms list
            if viewModel.chatRooms.isEmpty {
                EmptyChatView {
                    viewModel.showingChatCreation = true
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.chatRooms) { room in
                            ChatRoomCardView(room: room) {
                                selectedChatRoom = room
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
        }
        .sheet(item: $selectedChatRoom) { room in
            ChatRoomView(room: room, viewModel: viewModel)
        }
    }
}

struct ChatRoomCardView: View {
    let room: ChatRoom
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Room type icon
                Image(systemName: room.type.iconName)
                    .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 20))
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(room.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    if let lastMessage = room.lastMessage {
                        Text(lastMessage.content)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(1)
                    } else {
                        Text("No messages yet")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    
                    Text("\(room.participantIds.count) members")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if let lastMessage = room.lastMessage {
                        Text(timeAgo(from: lastMessage.timestamp))
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    
                    if room.unreadCount > 0 {
                        Text("\(room.unreadCount)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(hex: "#ff3b30") ?? .red)
                            .cornerRadius(8)
                    }
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct TeamPerformanceView: View {
    @ObservedObject var viewModel: TeamViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Team stats overview
                TeamStatsOverview(stats: viewModel.teamStats)
                
                // Top performers
                if !viewModel.topPerformers().isEmpty {
                    TopPerformersView(performers: viewModel.topPerformers())
                }
                
                // Department breakdown
                DepartmentBreakdownView(members: viewModel.teamMembers)
                
                // Recent achievements
                RecentAchievementsView(members: viewModel.teamMembers)
            }
            .padding(16)
            .padding(.bottom, 100)
        }
    }
}

struct TeamStatsOverview: View {
    let stats: TeamStats
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Team Overview")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                StatCard(
                    title: "Members",
                    value: "\(stats.totalMembers)",
                    subtitle: "\(stats.activeMembers) Active",
                    color: Color(hex: "#fcc418") ?? .yellow,
                    icon: "person.3.fill"
                )
                
                StatCard(
                    title: "Tasks",
                    value: "\(stats.totalTasksCompleted)",
                    subtitle: "Completed",
                    color: Color(hex: "#3cc45b") ?? .green,
                    icon: "checkmark.circle.fill"
                )
                
                StatCard(
                    title: "Projects",
                    value: "\(stats.totalProjectsCompleted)",
                    subtitle: "Completed",
                    color: Color(hex: "#007aff") ?? .blue,
                    icon: "folder.fill"
                )
                
                StatCard(
                    title: "Avg Level",
                    value: String(format: "%.1f", stats.averageLevel),
                    subtitle: "Team Level",
                    color: Color(hex: "#af52de") ?? .purple,
                    icon: "star.fill"
                )
            }
        }
    }
}

struct TopPerformersView: View {
    let performers: [TeamMember]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Performers")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                ForEach(Array(performers.enumerated()), id: \.element.id) { index, member in
                    HStack(spacing: 12) {
                        // Rank
                        Text("\(index + 1)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            .frame(width: 24)
                        
                        // Avatar
                        Circle()
                            .fill(Color(hex: "#fcc418") ?? .yellow)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Text(String(member.name.prefix(1)))
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                            )
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(member.name)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text(member.role.rawValue)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(member.stats.tasksCompleted)")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color(hex: "#3cc45b") ?? .green)
                            
                            Text("tasks")
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
    }
}

struct DepartmentBreakdownView: View {
    let members: [TeamMember]
    
    var departmentCounts: [String: Int] {
        Dictionary(grouping: members, by: { $0.department })
            .mapValues { $0.count }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Department Breakdown")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                ForEach(departmentCounts.sorted(by: { $0.value > $1.value }), id: \.key) { department, count in
                    HStack {
                        Text(department.isEmpty ? "Unassigned" : department)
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

struct RecentAchievementsView: View {
    let members: [TeamMember]
    
    var recentAchievements: [Achievement] {
        members.flatMap { $0.achievements }
            .sorted { $0.unlockedAt > $1.unlockedAt }
            .prefix(5)
            .map { $0 }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Achievements")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            if recentAchievements.isEmpty {
                Text("No recent achievements")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            } else {
                VStack(spacing: 8) {
                    ForEach(recentAchievements) { achievement in
                        HStack(spacing: 12) {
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
                        .padding(12)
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

struct EmptyTeamView: View {
    let filter: TeamViewModel.MemberFilter
    let onAddMember: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "person.3")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.3))
            
            VStack(spacing: 8) {
                Text("No Team Members")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("Add team members to start collaborating")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button(action: onAddMember) {
                HStack {
                    Image(systemName: "plus")
                    Text("Add Team Member")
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
}

struct EmptyChatView: View {
    let onCreateChat: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.3))
            
            VStack(spacing: 8) {
                Text("No Chat Rooms")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("Create chat rooms to communicate with your team")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button(action: onCreateChat) {
                HStack {
                    Image(systemName: "plus")
                    Text("Create Chat Room")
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
}

struct TeamFiltersView: View {
    @Binding var selectedFilter: TeamViewModel.MemberFilter
    @Binding var selectedSort: TeamViewModel.MemberSort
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
                        ForEach(TeamViewModel.MemberFilter.allCases, id: \.self) { filter in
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
                        ForEach(TeamViewModel.MemberSort.allCases, id: \.self) { sort in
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
    TeamView()
}
