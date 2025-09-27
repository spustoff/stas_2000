//
//  TaskCreationView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct TaskCreationView: View {
    let onSave: (TaskItem) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var description = ""
    @State private var selectedPriority: TaskItem.Priority = .medium
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var estimatedTime: Double = 1.0 // in hours
    @State private var hasEstimatedTime = false
    @State private var tags: [String] = []
    @State private var newTag = ""
    @State private var subtasks: [String] = []
    @State private var newSubtask = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Basic Info
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Task Details")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Title")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                            
                            TextField("Enter task title", text: $title)
                                .textFieldStyle(CustomTextFieldStyle())
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                            
                            TextField("Enter task description (optional)", text: $description)
                                .textFieldStyle(CustomTextFieldStyle())
                                .lineLimit(3)
                        }
                    }
                    
                    // Priority
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Priority")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            ForEach(TaskItem.Priority.allCases, id: \.self) { priority in
                                PriorityButton(
                                    priority: priority,
                                    isSelected: selectedPriority == priority
                                ) {
                                    selectedPriority = priority
                                }
                            }
                        }
                    }
                    
                    // Due Date
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Due Date")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Toggle("", isOn: $hasDueDate)
                                .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#fcc418") ?? .yellow))
                        }
                        
                        if hasDueDate {
                            DatePicker("Select due date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(CompactDatePickerStyle())
                                .colorScheme(.dark)
                        }
                    }
                    
                    // Estimated Time
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Estimated Time")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Toggle("", isOn: $hasEstimatedTime)
                                .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#fcc418") ?? .yellow))
                        }
                        
                        if hasEstimatedTime {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("\(estimatedTime, specifier: "%.1f") hours")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                    
                                    Spacer()
                                }
                                
                                Slider(value: $estimatedTime, in: 0.5...8.0, step: 0.5)
                                    .accentColor(Color(hex: "#fcc418") ?? .yellow)
                            }
                        }
                    }
                    
                    // Tags
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Tags")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        // Add tag input
                        HStack {
                            TextField("Add tag", text: $newTag)
                                .textFieldStyle(CustomTextFieldStyle())
                            
                            Button("Add") {
                                addTag()
                            }
                            .disabled(newTag.isEmpty)
                            .foregroundColor(newTag.isEmpty ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 14, weight: .semibold))
                        }
                        
                        // Tags display
                        if !tags.isEmpty {
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 8) {
                                ForEach(tags, id: \.self) { tag in
                                    TagView(tag: tag) {
                                        removeTag(tag)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Subtasks
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Subtasks")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        // Add subtask input
                        HStack {
                            TextField("Add subtask", text: $newSubtask)
                                .textFieldStyle(CustomTextFieldStyle())
                            
                            Button("Add") {
                                addSubtask()
                            }
                            .disabled(newSubtask.isEmpty)
                            .foregroundColor(newSubtask.isEmpty ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 14, weight: .semibold))
                        }
                        
                        // Subtasks display
                        if !subtasks.isEmpty {
                            VStack(spacing: 8) {
                                ForEach(Array(subtasks.enumerated()), id: \.offset) { index, subtask in
                                    SubtaskRowView(subtask: subtask) {
                                        removeSubtask(at: index)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white.opacity(0.8))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTask()
                    }
                    .disabled(title.isEmpty)
                    .foregroundColor(title.isEmpty ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func addTag() {
        let trimmedTag = newTag.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTag.isEmpty && !tags.contains(trimmedTag) {
            tags.append(trimmedTag)
            newTag = ""
        }
    }
    
    private func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
    }
    
    private func addSubtask() {
        let trimmedSubtask = newSubtask.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedSubtask.isEmpty {
            subtasks.append(trimmedSubtask)
            newSubtask = ""
        }
    }
    
    private func removeSubtask(at index: Int) {
        subtasks.remove(at: index)
    }
    
    private func saveTask() {
        var task = TaskItem(
            title: title,
            description: description,
            priority: selectedPriority,
            dueDate: hasDueDate ? dueDate : nil
        )
        
        task.tags = tags
        task.estimatedTime = hasEstimatedTime ? estimatedTime * 3600 : nil // Convert to seconds
        task.subtasks = subtasks.map { Subtask(title: $0) }
        
        onSave(task)
        dismiss()
    }
}

struct PriorityButton: View {
    let priority: TaskItem.Priority
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Circle()
                    .fill(Color(hex: priority.color) ?? .blue)
                    .frame(width: 16, height: 16)
                
                Text(priority.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? Color(hex: "#3e4464") ?? .blue : .white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
            .cornerRadius(8)
        }
    }
}

struct TagView: View {
    let tag: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(tag)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white)
                .lineLimit(1)
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.white.opacity(0.2))
        .cornerRadius(12)
    }
}

struct SubtaskRowView: View {
    let subtask: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "circle")
                .foregroundColor(.white.opacity(0.6))
                .font(.system(size: 16))
            
            Text(subtask)
                .font(.system(size: 14))
                .foregroundColor(.white)
                .lineLimit(1)
            
            Spacer()
            
            Button(action: onRemove) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.white.opacity(0.6))
                    .font(.system(size: 16))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.1))
        .cornerRadius(8)
    }
}

#Preview {
    TaskCreationView { _ in }
}
