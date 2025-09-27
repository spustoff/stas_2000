//
//  TimeTracking.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation

struct TimeEntry: Identifiable, Codable, Hashable {
    let id = UUID()
    var taskId: UUID?
    var projectId: UUID?
    var userId: UUID
    var description: String
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval // in seconds
    var isRunning: Bool
    var tags: [String]
    var billable: Bool
    var hourlyRate: Double?
    var createdAt: Date
    var updatedAt: Date
    
    init(taskId: UUID? = nil, projectId: UUID? = nil, userId: UUID, description: String = "") {
        self.taskId = taskId
        self.projectId = projectId
        self.userId = userId
        self.description = description
        self.startTime = Date()
        self.endTime = nil
        self.duration = 0
        self.isRunning = true
        self.tags = []
        self.billable = false
        self.hourlyRate = nil
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    var earnings: Double {
        guard let rate = hourlyRate, billable else { return 0.0 }
        return (duration / 3600) * rate
    }
    
    mutating func stop() {
        guard isRunning else { return }
        
        endTime = Date()
        duration = endTime!.timeIntervalSince(startTime)
        isRunning = false
        updatedAt = Date()
    }
    
    mutating func resume() {
        guard !isRunning else { return }
        
        startTime = Date()
        endTime = nil
        isRunning = true
        updatedAt = Date()
    }
    
    mutating func updateDuration(_ newDuration: TimeInterval) {
        self.duration = newDuration
        if !isRunning {
            self.endTime = Date(timeInterval: newDuration, since: startTime)
        }
        self.updatedAt = Date()
    }
}

struct TimeReport: Identifiable, Codable {
    let id = UUID()
    var title: String
    var startDate: Date
    var endDate: Date
    var userId: UUID?
    var projectId: UUID?
    var taskId: UUID?
    var entries: [TimeEntry]
    var createdAt: Date
    
    init(title: String, startDate: Date, endDate: Date, userId: UUID? = nil, projectId: UUID? = nil, taskId: UUID? = nil) {
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.userId = userId
        self.projectId = projectId
        self.taskId = taskId
        self.entries = []
        self.createdAt = Date()
    }
    
    var totalDuration: TimeInterval {
        return entries.reduce(0) { $0 + $1.duration }
    }
    
    var totalEarnings: Double {
        return entries.reduce(0) { $0 + $1.earnings }
    }
    
    var formattedTotalDuration: String {
        let hours = Int(totalDuration) / 3600
        let minutes = Int(totalDuration) % 3600 / 60
        
        if hours > 0 {
            return String(format: "%d hours %d minutes", hours, minutes)
        } else {
            return String(format: "%d minutes", minutes)
        }
    }
    
    func entriesGroupedByDay() -> [Date: [TimeEntry]] {
        let calendar = Calendar.current
        return Dictionary(grouping: entries) { entry in
            calendar.startOfDay(for: entry.startTime)
        }
    }
    
    func entriesGroupedByProject() -> [UUID: [TimeEntry]] {
        return Dictionary(grouping: entries.filter { $0.projectId != nil }) { entry in
            entry.projectId!
        }
    }
    
    func entriesGroupedByTask() -> [UUID: [TimeEntry]] {
        return Dictionary(grouping: entries.filter { $0.taskId != nil }) { entry in
            entry.taskId!
        }
    }
}

struct TimerSession: Identifiable, Codable {
    let id = UUID()
    var name: String
    var taskId: UUID?
    var projectId: UUID?
    var userId: UUID
    var startTime: Date
    var pausedTime: TimeInterval // total paused time in seconds
    var isRunning: Bool
    var isPaused: Bool
    var targetDuration: TimeInterval? // in seconds
    var breaks: [TimerBreak]
    var createdAt: Date
    
    init(name: String, taskId: UUID? = nil, projectId: UUID? = nil, userId: UUID, targetDuration: TimeInterval? = nil) {
        self.name = name
        self.taskId = taskId
        self.projectId = projectId
        self.userId = userId
        self.startTime = Date()
        self.pausedTime = 0
        self.isRunning = true
        self.isPaused = false
        self.targetDuration = targetDuration
        self.breaks = []
        self.createdAt = Date()
    }
    
    var currentDuration: TimeInterval {
        guard isRunning else { return 0 }
        let elapsed = Date().timeIntervalSince(startTime)
        return elapsed - pausedTime
    }
    
    var remainingTime: TimeInterval? {
        guard let target = targetDuration else { return nil }
        return max(0, target - currentDuration)
    }
    
    var isCompleted: Bool {
        guard let target = targetDuration else { return false }
        return currentDuration >= target
    }
    
    mutating func pause() {
        guard isRunning && !isPaused else { return }
        isPaused = true
        breaks.append(TimerBreak(startTime: Date()))
    }
    
    mutating func resume() {
        guard isRunning && isPaused else { return }
        isPaused = false
        if var lastBreak = breaks.last {
            lastBreak.endTime = Date()
            lastBreak.duration = lastBreak.endTime!.timeIntervalSince(lastBreak.startTime)
            breaks[breaks.count - 1] = lastBreak
            pausedTime += lastBreak.duration
        }
    }
    
    mutating func stop() -> TimeEntry {
        isRunning = false
        isPaused = false
        
        // Complete any ongoing break
        if var lastBreak = breaks.last, lastBreak.endTime == nil {
            lastBreak.endTime = Date()
            lastBreak.duration = lastBreak.endTime!.timeIntervalSince(lastBreak.startTime)
            breaks[breaks.count - 1] = lastBreak
            pausedTime += lastBreak.duration
        }
        
        let entry = TimeEntry(taskId: taskId, projectId: projectId, userId: userId, description: name)
        var mutableEntry = entry
        mutableEntry.startTime = startTime
        mutableEntry.endTime = Date()
        mutableEntry.duration = currentDuration
        mutableEntry.isRunning = false
        
        return mutableEntry
    }
}

struct TimerBreak: Identifiable, Codable {
    let id = UUID()
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval // in seconds
    
    init(startTime: Date) {
        self.startTime = startTime
        self.endTime = nil
        self.duration = 0
    }
}
