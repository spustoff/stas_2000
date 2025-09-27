//
//  TasksView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct TasksView: View {
    @StateObject private var viewModel = TaskViewModel()
    @State private var showingFilters = false
    @State private var showingTaskDetail = false
    @State private var selectedTask: TaskItem?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and Filter Bar
                SearchAndFilterBar(
                    searchText: $viewModel.searchText,
                    selectedFilter: $viewModel.selectedFilter,
                    selectedSort: $viewModel.selectedSort,
                    showingFilters: $showingFilters
                )
                
                // Task List
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Loading tasks...")
                        .foregroundColor(.white)
                    Spacer()
                } else if viewModel.filteredTasks.isEmpty {
                    EmptyTasksView(filter: viewModel.selectedFilter) {
                        viewModel.showingTaskCreation = true
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.filteredTasks) { task in
                                TaskCardView(task: task) {
                                    selectedTask = task
                                    showingTaskDetail = true
                                } onToggleStatus: {
                                    viewModel.toggleTaskStatus(task)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 100)
                    }
                }
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.showingTaskCreation = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 18, weight: .semibold))
                    }
                }
            }
        }
        .sheet(isPresented: $viewModel.showingTaskCreation) {
            TaskCreationView { task in
                viewModel.createTask(task)
            }
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task) { updatedTask in
                viewModel.updateTask(updatedTask)
            } onDelete: { taskToDelete in
                viewModel.deleteTask(taskToDelete)
                selectedTask = nil
            }
        }
        .sheet(isPresented: $showingFilters) {
            TaskFiltersView(
                selectedFilter: $viewModel.selectedFilter,
                selectedSort: $viewModel.selectedSort
            )
        }
        .preferredColorScheme(.dark)
    }
}

struct SearchAndFilterBar: View {
    @Binding var searchText: String
    @Binding var selectedFilter: TaskViewModel.TaskFilter
    @Binding var selectedSort: TaskViewModel.TaskSort
    @Binding var showingFilters: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                
                TextField("Search tasks...", text: $searchText)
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

struct FilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundColor(isSelected ? Color(hex: "#3e4464") ?? .blue : .white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
            .cornerRadius(16)
        }
    }
}

struct TaskCardView: View {
    let task: TaskItem
    let onTap: () -> Void
    let onToggleStatus: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    Button(action: onToggleStatus) {
                        Image(systemName: task.status == .completed ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(task.status == .completed ? Color(hex: "#3cc45b") ?? .green : .white.opacity(0.6))
                            .font(.system(size: 20))
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(task.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .strikethrough(task.status == .completed)
                            .multilineTextAlignment(.leading)
                        
                        if !task.description.isEmpty {
                            Text(task.description)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        // Priority indicator
                        Circle()
                            .fill(Color(hex: task.priority.color) ?? .blue)
                            .frame(width: 8, height: 8)
                        
                        // Status badge
                        Text(task.status.rawValue)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(Color(hex: task.status.color) ?? .blue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(hex: task.status.color)?.opacity(0.2) ?? .blue.opacity(0.2))
                            .cornerRadius(8)
                    }
                }
                
                // Footer
                HStack {
                    // Due date
                    if let dueDate = task.dueDate {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 12))
                            
                            Text(dueDate.formatted(date: .abbreviated, time: .omitted))
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(task.isOverdue ? Color(hex: "#ff3b30") ?? .red : .white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    // Time spent
                    if task.timeSpent > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                            
                            Text(formatTimeInterval(task.timeSpent))
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.6))
                    }
                    
                    // Subtasks progress
                    if !task.subtasks.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "list.bullet")
                                .font(.system(size: 12))
                            
                            Text("\(task.subtasks.filter { $0.isCompleted }.count)/\(task.subtasks.count)")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.6))
                    }
                }
                
                // Progress bar for subtasks
                if !task.subtasks.isEmpty {
                    ProgressView(value: task.completionPercentage)
                        .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#3cc45b") ?? .green))
                        .scaleEffect(x: 1, y: 0.5, anchor: .center)
                }
            }
            .padding(16)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(task.isOverdue ? Color(hex: "#ff3b30") ?? .red : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatTimeInterval(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = Int(interval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct EmptyTasksView: View {
    let filter: TaskViewModel.TaskFilter
    let onCreateTask: () -> Void
    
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
            
            Button(action: onCreateTask) {
                HStack {
                    Image(systemName: "plus")
                    Text("Create Your First Task")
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
        case .highPriority:
            return "exclamationmark.circle"
        default:
            return "list.bullet"
        }
    }
    
    private var emptyStateTitle: String {
        switch filter {
        case .completed:
            return "No Completed Tasks"
        case .overdue:
            return "No Overdue Tasks"
        case .highPriority:
            return "No High Priority Tasks"
        default:
            return "No Tasks Yet"
        }
    }
    
    private var emptyStateMessage: String {
        switch filter {
        case .completed:
            return "Complete some tasks to see them here"
        case .overdue:
            return "Great! You're staying on top of your deadlines"
        case .highPriority:
            return "No urgent tasks at the moment"
        default:
            return "Start organizing your work by creating your first task"
        }
    }
}

struct TaskFiltersView: View {
    @Binding var selectedFilter: TaskViewModel.TaskFilter
    @Binding var selectedSort: TaskViewModel.TaskSort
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
                        ForEach(TaskViewModel.TaskFilter.allCases, id: \.self) { filter in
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
                        ForEach(TaskViewModel.TaskSort.allCases, id: \.self) { sort in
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

struct FilterOptionView: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                }
            }
            .foregroundColor(isSelected ? Color(hex: "#3e4464") ?? .blue : .white)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isSelected ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
            .cornerRadius(8)
        }
    }
}

#Preview {
    TasksView()
}
