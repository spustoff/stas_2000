//
//  ProjectsView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct ProjectsView: View {
    @StateObject private var viewModel = ProjectViewModel()
    @State private var showingFilters = false
    @State private var showingProjectDetail = false
    @State private var selectedProject: Project?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and Filter Bar
                ProjectSearchAndFilterBar(
                    searchText: $viewModel.searchText,
                    selectedFilter: $viewModel.selectedFilter,
                    selectedSort: $viewModel.selectedSort,
                    showingFilters: $showingFilters
                )
                
                // Project List
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Loading projects...")
                        .foregroundColor(.white)
                    Spacer()
                } else if viewModel.filteredProjects.isEmpty {
                    EmptyProjectsView(filter: viewModel.selectedFilter) {
                        viewModel.showingProjectCreation = true
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.filteredProjects) { project in
                                ProjectCardView(project: project) {
                                    selectedProject = project
                                    showingProjectDetail = true
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 100)
                    }
                }
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("Projects")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.showingProjectCreation = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 18, weight: .semibold))
                    }
                }
            }
        }
        .sheet(isPresented: $viewModel.showingProjectCreation) {
            ProjectCreationView { project in
                viewModel.createProject(project)
            }
        }
        .sheet(item: $selectedProject) { project in
            ProjectDetailView(project: project) { updatedProject in
                viewModel.updateProject(updatedProject)
            } onDelete: { projectToDelete in
                viewModel.deleteProject(projectToDelete)
                selectedProject = nil
            }
        }
        .sheet(isPresented: $showingFilters) {
            ProjectFiltersView(
                selectedFilter: $viewModel.selectedFilter,
                selectedSort: $viewModel.selectedSort
            )
        }
        .preferredColorScheme(.dark)
    }
}

struct ProjectSearchAndFilterBar: View {
    @Binding var searchText: String
    @Binding var selectedFilter: ProjectViewModel.ProjectFilter
    @Binding var selectedSort: ProjectViewModel.ProjectSort
    @Binding var showingFilters: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                
                TextField("Search projects...", text: $searchText)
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

struct ProjectCardView: View {
    let project: Project
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                HStack {
                    // Project color indicator
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: project.color) ?? .blue)
                        .frame(width: 4, height: 40)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(project.name)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                        
                        if !project.description.isEmpty {
                            Text(project.description)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        // Status badge
                        Text(project.status.rawValue)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(Color(hex: project.status.color) ?? .blue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(hex: project.status.color)?.opacity(0.2) ?? .blue.opacity(0.2))
                            .cornerRadius(8)
                        
                        // Team size
                        HStack(spacing: 2) {
                            Image(systemName: "person.2.fill")
                                .font(.system(size: 10))
                            Text("\(project.teamMemberIds.count)")
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.6))
                    }
                }
                
                // Progress bar (placeholder - would need task data)
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Progress")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Spacer()
                        
                        Text("0%") // Placeholder
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    ProgressView(value: 0.0) // Placeholder
                        .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: project.color) ?? .blue))
                        .scaleEffect(x: 1, y: 0.5, anchor: .center)
                }
                
                // Footer
                HStack {
                    // Start date
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                        
                        Text(project.startDate.formatted(date: .abbreviated, time: .omitted))
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.white.opacity(0.6))
                    
                    Spacer()
                    
                    // Due date
                    if let endDate = project.endDate {
                        HStack(spacing: 4) {
                            Image(systemName: "flag")
                                .font(.system(size: 12))
                            
                            Text(endDate.formatted(date: .abbreviated, time: .omitted))
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(project.isOverdue ? Color(hex: "#ff3b30") ?? .red : .white.opacity(0.6))
                    }
                    
                    // Task count
                    HStack(spacing: 4) {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 12))
                        
                        Text("\(project.taskIds.count)")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(project.isOverdue ? Color(hex: "#ff3b30") ?? .red : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct EmptyProjectsView: View {
    let filter: ProjectViewModel.ProjectFilter
    let onCreateProject: () -> Void
    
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
            
            Button(action: onCreateProject) {
                HStack {
                    Image(systemName: "plus")
                    Text("Create Your First Project")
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
        case .completed:
            return "checkmark.circle"
        case .overdue:
            return "exclamationmark.triangle"
        case .active:
            return "folder.fill"
        default:
            return "folder"
        }
    }
    
    private var emptyStateTitle: String {
        switch filter {
        case .completed:
            return "No Completed Projects"
        case .overdue:
            return "No Overdue Projects"
        case .active:
            return "No Active Projects"
        default:
            return "No Projects Yet"
        }
    }
    
    private var emptyStateMessage: String {
        switch filter {
        case .completed:
            return "Complete some projects to see them here"
        case .overdue:
            return "Great! You're staying on top of your deadlines"
        case .active:
            return "Start some projects to see them here"
        default:
            return "Organize your work by creating your first project"
        }
    }
}

struct ProjectFiltersView: View {
    @Binding var selectedFilter: ProjectViewModel.ProjectFilter
    @Binding var selectedSort: ProjectViewModel.ProjectSort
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
                        ForEach(ProjectViewModel.ProjectFilter.allCases, id: \.self) { filter in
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
                        ForEach(ProjectViewModel.ProjectSort.allCases, id: \.self) { sort in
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
    ProjectsView()
}
