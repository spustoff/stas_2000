//
//  TaskDetailView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct TaskDetailView: View {
    let task: TaskItem
    let onSave: (TaskItem) -> Void
    let onDelete: (TaskItem) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var editedTask: TaskItem
    @State private var isEditing = false
    @State private var showingDeleteAlert = false
    @State private var showingTimeTracker = false
    @State private var newSubtaskTitle = ""
    
    init(task: TaskItem, onSave: @escaping (TaskItem) -> Void, onDelete: @escaping (TaskItem) -> Void) {
        self.task = task
        self.onSave = onSave
        self.onDelete = onDelete
        self._editedTask = State(initialValue: task)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with status and priority
                    TaskHeaderView(task: editedTask, isEditing: isEditing) { updatedTask in
                        editedTask = updatedTask
                    }
                    
                    // Description
                    if !editedTask.description.isEmpty || isEditing {
                        TaskDescriptionView(task: editedTask, isEditing: isEditing) { updatedTask in
                            editedTask = updatedTask
                        }
                    }
                    
                    // Due date and time info
                    TaskTimeInfoView(task: editedTask, isEditing: isEditing) { updatedTask in
                        editedTask = updatedTask
                    }
                    
                    // Tags
                    if !editedTask.tags.isEmpty || isEditing {
                        TaskTagsView(task: editedTask, isEditing: isEditing) { updatedTask in
                            editedTask = updatedTask
                        }
                    }
                    
                    // Subtasks
                    TaskSubtasksView(
                        task: editedTask,
                        isEditing: isEditing,
                        newSubtaskTitle: $newSubtaskTitle
                    ) { updatedTask in
                        editedTask = updatedTask
                    }
                    
                    // Time tracking
                    TaskTimeTrackingView(task: editedTask) {
                        showingTimeTracker = true
                    }
                    
                    // Activity/History (placeholder)
                    TaskActivityView(task: editedTask)
                }
                .padding(16)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle(isEditing ? "Edit Task" : "Task Details")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(isEditing ? "Cancel" : "Close") {
                        if isEditing {
                            editedTask = task
                            isEditing = false
                        } else {
                            dismiss()
                        }
                    }
                    .foregroundColor(.white.opacity(0.8))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        if !isEditing {
                            Menu {
                                Button("Edit Task") {
                                    isEditing = true
                                }
                                
                                Button("Duplicate Task") {
                                    duplicateTask()
                                }
                                
                                Button("Delete Task", role: .destructive) {
                                    showingDeleteAlert = true
                                }
                            } label: {
                                Image(systemName: "ellipsis.circle")
                                    .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            }
                        } else {
                            Button("Save") {
                                saveChanges()
                            }
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 16, weight: .semibold))
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingTimeTracker) {
            TimeTrackerView(task: editedTask) { timeSpent in
                editedTask.addTimeSpent(timeSpent)
                onSave(editedTask)
            }
        }
        .alert("Delete Task", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete(task)
            }
        } message: {
            Text("Are you sure you want to delete this task? This action cannot be undone.")
        }
        .preferredColorScheme(.dark)
    }
    
    private func saveChanges() {
        onSave(editedTask)
        isEditing = false
    }
    
    private func duplicateTask() {
        var duplicatedTask = editedTask
        duplicatedTask.title = "\(editedTask.title) (Copy)"
        duplicatedTask.status = .todo
        duplicatedTask.timeSpent = 0
        duplicatedTask.createdAt = Date()
        duplicatedTask.updatedAt = Date()
        onSave(duplicatedTask)
        dismiss()
    }
}

struct TaskHeaderView: View {
    let task: TaskItem
    let isEditing: Bool
    let onUpdate: (TaskItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title
            if isEditing {
                TextField("Task title", text: Binding(
                    get: { task.title },
                    set: { newTitle in
                        var updatedTask = task
                        updatedTask.title = newTitle
                        updatedTask.updatedAt = Date()
                        onUpdate(updatedTask)
                    }
                ))
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .textFieldStyle(PlainTextFieldStyle())
            } else {
                Text(task.title)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
            }
            
            // Status and Priority
            HStack {
                // Status picker
                if isEditing {
                    Menu {
                        ForEach(TaskItem.TaskStatus.allCases, id: \.self) { status in
                            Button(status.rawValue) {
                                var updatedTask = task
                                updatedTask.updateStatus(status)
                                onUpdate(updatedTask)
                            }
                        }
                    } label: {
                        HStack {
                            Text(task.status.rawValue)
                                .font(.system(size: 14, weight: .semibold))
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(hex: task.status.color) ?? .blue)
                        .cornerRadius(12)
                    }
                } else {
                    Text(task.status.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(hex: task.status.color) ?? .blue)
                        .cornerRadius(12)
                }
                
                // Priority picker
                if isEditing {
                    Menu {
                        ForEach(TaskItem.Priority.allCases, id: \.self) { priority in
                            Button(priority.rawValue) {
                                var updatedTask = task
                                updatedTask.priority = priority
                                updatedTask.updatedAt = Date()
                                onUpdate(updatedTask)
                            }
                        }
                    } label: {
                        HStack {
                            Circle()
                                .fill(Color(hex: task.priority.color) ?? .blue)
                                .frame(width: 8, height: 8)
                            Text(task.priority.rawValue)
                                .font(.system(size: 14, weight: .semibold))
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                    }
                } else {
                    HStack {
                        Circle()
                            .fill(Color(hex: task.priority.color) ?? .blue)
                            .frame(width: 8, height: 8)
                        Text(task.priority.rawValue)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                
                Spacer()
            }
        }
    }
}

struct TaskDescriptionView: View {
    let task: TaskItem
    let isEditing: Bool
    let onUpdate: (TaskItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            if isEditing {
                TextField("Task description", text: Binding(
                    get: { task.description },
                    set: { newDescription in
                        var updatedTask = task
                        updatedTask.description = newDescription
                        updatedTask.updatedAt = Date()
                        onUpdate(updatedTask)
                    }
                ))
                .font(.system(size: 14))
                .foregroundColor(.white)
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
            } else {
                Text(task.description.isEmpty ? "No description" : task.description)
                    .font(.system(size: 14))
                    .foregroundColor(task.description.isEmpty ? .white.opacity(0.6) : .white)
                    .padding(12)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            }
        }
    }
}

struct TaskTimeInfoView: View {
    let task: TaskItem
    let isEditing: Bool
    let onUpdate: (TaskItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Time Information")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                // Due date
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 20)
                    
                    Text("Due Date")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    if let dueDate = task.dueDate {
                        if isEditing {
                            DatePicker("", selection: Binding(
                                get: { dueDate },
                                set: { newDate in
                                    var updatedTask = task
                                    updatedTask.dueDate = newDate
                                    updatedTask.updatedAt = Date()
                                    onUpdate(updatedTask)
                                }
                            ), displayedComponents: [.date, .hourAndMinute])
                            .labelsHidden()
                            .colorScheme(.dark)
                        } else {
                            Text(dueDate.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(size: 14))
                                .foregroundColor(task.isOverdue ? Color(hex: "#ff3b30") ?? .red : .white.opacity(0.8))
                        }
                    } else {
                        Text("No due date")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                
                // Time spent
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 20)
                    
                    Text("Time Spent")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text(formatTimeInterval(task.timeSpent))
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                // Estimated time
                if let estimatedTime = task.estimatedTime {
                    HStack {
                        Image(systemName: "hourglass")
                            .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                            .font(.system(size: 16))
                            .frame(width: 20)
                        
                        Text("Estimated")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text(formatTimeInterval(estimatedTime))
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                // Created and updated
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 16))
                        .frame(width: 20)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Created: \(task.createdAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("Updated: \(task.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(8)
        }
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

struct TaskTagsView: View {
    let task: TaskItem
    let isEditing: Bool
    let onUpdate: (TaskItem) -> Void
    @State private var newTag = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tags")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            if isEditing {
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
            }
            
            if !task.tags.isEmpty {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(task.tags, id: \.self) { tag in
                        HStack {
                            Text(tag)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            
                            if isEditing {
                                Button(action: {
                                    removeTag(tag)
                                }) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(12)
                    }
                }
            } else if !isEditing {
                Text("No tags")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(12)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            }
        }
    }
    
    private func addTag() {
        let trimmedTag = newTag.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTag.isEmpty && !task.tags.contains(trimmedTag) {
            var updatedTask = task
            updatedTask.tags.append(trimmedTag)
            updatedTask.updatedAt = Date()
            onUpdate(updatedTask)
            newTag = ""
        }
    }
    
    private func removeTag(_ tag: String) {
        var updatedTask = task
        updatedTask.tags.removeAll { $0 == tag }
        updatedTask.updatedAt = Date()
        onUpdate(updatedTask)
    }
}

struct TaskSubtasksView: View {
    let task: TaskItem
    let isEditing: Bool
    @Binding var newSubtaskTitle: String
    let onUpdate: (TaskItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Subtasks")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                if !task.subtasks.isEmpty {
                    Text("\(task.subtasks.filter { $0.isCompleted }.count)/\(task.subtasks.count)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            if isEditing {
                HStack {
                    TextField("Add subtask", text: $newSubtaskTitle)
                        .textFieldStyle(CustomTextFieldStyle())
                    
                    Button("Add") {
                        addSubtask()
                    }
                    .disabled(newSubtaskTitle.isEmpty)
                    .foregroundColor(newSubtaskTitle.isEmpty ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 14, weight: .semibold))
                }
            }
            
            if !task.subtasks.isEmpty {
                VStack(spacing: 8) {
                    ForEach(Array(task.subtasks.enumerated()), id: \.element.id) { index, subtask in
                        HStack {
                            Button(action: {
                                toggleSubtask(at: index)
                            }) {
                                Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(subtask.isCompleted ? Color(hex: "#3cc45b") ?? .green : .white.opacity(0.6))
                                    .font(.system(size: 16))
                            }
                            
                            Text(subtask.title)
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                                .strikethrough(subtask.isCompleted)
                                .opacity(subtask.isCompleted ? 0.6 : 1.0)
                            
                            Spacer()
                            
                            if isEditing {
                                Button(action: {
                                    removeSubtask(at: index)
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.white.opacity(0.6))
                                        .font(.system(size: 16))
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                
                // Progress bar
                ProgressView(value: task.completionPercentage)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#3cc45b") ?? .green))
                    .scaleEffect(x: 1, y: 0.5, anchor: .center)
            } else if !isEditing {
                Text("No subtasks")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(12)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            }
        }
    }
    
    private func addSubtask() {
        let trimmedTitle = newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTitle.isEmpty {
            var updatedTask = task
            updatedTask.subtasks.append(Subtask(title: trimmedTitle))
            updatedTask.updatedAt = Date()
            onUpdate(updatedTask)
            newSubtaskTitle = ""
        }
    }
    
    private func toggleSubtask(at index: Int) {
        var updatedTask = task
        updatedTask.subtasks[index].isCompleted.toggle()
        updatedTask.updatedAt = Date()
        onUpdate(updatedTask)
    }
    
    private func removeSubtask(at index: Int) {
        var updatedTask = task
        updatedTask.subtasks.remove(at: index)
        updatedTask.updatedAt = Date()
        onUpdate(updatedTask)
    }
}

struct TaskTimeTrackingView: View {
    let task: TaskItem
    let onStartTimer: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Time Tracking")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Time Spent")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(formatTimeInterval(task.timeSpent))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                }
                
                Spacer()
                
                Button(action: onStartTimer) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Start Timer")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color(hex: "#fcc418") ?? .yellow)
                    .cornerRadius(16)
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(8)
        }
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

struct TaskActivityView: View {
    let task: TaskItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Activity")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                ActivityItemView(
                    icon: "plus.circle.fill",
                    title: "Task created",
                    time: task.createdAt,
                    color: Color(hex: "#3cc45b") ?? .green
                )
                
                if task.createdAt != task.updatedAt {
                    ActivityItemView(
                        icon: "pencil.circle.fill",
                        title: "Task updated",
                        time: task.updatedAt,
                        color: Color(hex: "#fcc418") ?? .yellow
                    )
                }
                
                if task.status == .completed {
                    ActivityItemView(
                        icon: "checkmark.circle.fill",
                        title: "Task completed",
                        time: task.updatedAt,
                        color: Color(hex: "#3cc45b") ?? .green
                    )
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(8)
        }
    }
}

struct ActivityItemView: View {
    let icon: String
    let title: String
    let time: Date
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 16))
                .frame(width: 20)
            
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
            Text(timeAgo(from: time))
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.6))
        }
    }
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct TimeTrackerView: View {
    let task: TaskItem
    let onSave: (TimeInterval) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var isRunning = false
    @State private var startTime = Date()
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 40) {
                Spacer()
                
                // Timer display
                VStack(spacing: 16) {
                    Text(task.title)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                    
                    Text(formatTimeInterval(elapsedTime))
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                }
                
                // Control buttons
                HStack(spacing: 24) {
                    Button(action: toggleTimer) {
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                            .frame(width: 60, height: 60)
                            .background(Color(hex: "#fcc418") ?? .yellow)
                            .clipShape(Circle())
                    }
                    
                    Button(action: resetTimer) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
                
                Spacer()
            }
            .padding(32)
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("Time Tracker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        stopTimer()
                        dismiss()
                    }
                    .foregroundColor(.white.opacity(0.8))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        stopTimer()
                        onSave(elapsedTime)
                        dismiss()
                    }
                    .disabled(elapsedTime == 0)
                    .foregroundColor(elapsedTime == 0 ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .preferredColorScheme(.dark)
        .onDisappear {
            stopTimer()
        }
    }
    
    private func toggleTimer() {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }
    
    private func startTimer() {
        isRunning = true
        startTime = Date()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1.0
        }
    }
    
    private func pauseTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    private func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    private func resetTimer() {
        stopTimer()
        elapsedTime = 0
    }
    
    private func formatTimeInterval(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = Int(interval) % 3600 / 60
        let seconds = Int(interval) % 60
        
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}

#Preview {
    TaskDetailView(
        task: TaskItem(title: "Sample Task", description: "This is a sample task for preview"),
        onSave: { _ in },
        onDelete: { _ in }
    )
}
