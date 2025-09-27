//
//  Chat.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import Foundation

struct ChatRoom: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var description: String
    var type: ChatType
    var participantIds: [UUID]
    var messages: [ChatMessage]
    var createdAt: Date
    var updatedAt: Date
    var isArchived: Bool
    var projectId: UUID?
    var taskId: UUID?
    
    enum ChatType: String, CaseIterable, Codable {
        case direct = "Direct"
        case group = "Group"
        case project = "Project"
        case task = "Task"
        
        var iconName: String {
            switch self {
            case .direct: return "person.2.fill"
            case .group: return "person.3.fill"
            case .project: return "folder.fill"
            case .task: return "checkmark.circle.fill"
            }
        }
    }
    
    init(name: String, type: ChatType, participantIds: [UUID], projectId: UUID? = nil, taskId: UUID? = nil) {
        self.name = name
        self.description = ""
        self.type = type
        self.participantIds = participantIds
        self.messages = []
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isArchived = false
        self.projectId = projectId
        self.taskId = taskId
    }
    
    var lastMessage: ChatMessage? {
        return messages.last
    }
    
    var unreadCount: Int {
        // This would be calculated based on user's last read timestamp
        return 0
    }
    
    mutating func addMessage(_ message: ChatMessage) {
        messages.append(message)
        updatedAt = Date()
    }
    
    mutating func addParticipant(_ userId: UUID) {
        if !participantIds.contains(userId) {
            participantIds.append(userId)
            updatedAt = Date()
        }
    }
    
    mutating func removeParticipant(_ userId: UUID) {
        participantIds.removeAll { $0 == userId }
        updatedAt = Date()
    }
}

struct ChatMessage: Identifiable, Codable, Hashable {
    let id = UUID()
    var content: String
    var senderId: UUID
    var timestamp: Date
    var type: MessageType
    var attachments: [MessageAttachment]
    var replyToId: UUID?
    var isEdited: Bool
    var editedAt: Date?
    var reactions: [MessageReaction]
    
    enum MessageType: String, CaseIterable, Codable {
        case text = "Text"
        case image = "Image"
        case file = "File"
        case system = "System"
        case taskUpdate = "Task Update"
        case projectUpdate = "Project Update"
        
        var iconName: String {
            switch self {
            case .text: return "text.bubble.fill"
            case .image: return "photo.fill"
            case .file: return "doc.fill"
            case .system: return "info.circle.fill"
            case .taskUpdate: return "checkmark.circle.fill"
            case .projectUpdate: return "folder.fill"
            }
        }
    }
    
    init(content: String, senderId: UUID, type: MessageType = .text) {
        self.content = content
        self.senderId = senderId
        self.timestamp = Date()
        self.type = type
        self.attachments = []
        self.replyToId = nil
        self.isEdited = false
        self.editedAt = nil
        self.reactions = []
    }
    
    mutating func edit(newContent: String) {
        self.content = newContent
        self.isEdited = true
        self.editedAt = Date()
    }
    
    mutating func addReaction(_ reaction: MessageReaction) {
        // Remove existing reaction from same user if exists
        reactions.removeAll { $0.userId == reaction.userId && $0.emoji == reaction.emoji }
        reactions.append(reaction)
    }
    
    mutating func removeReaction(userId: UUID, emoji: String) {
        reactions.removeAll { $0.userId == userId && $0.emoji == emoji }
    }
}

struct MessageAttachment: Identifiable, Codable, Hashable {
    let id = UUID()
    var fileName: String
    var fileSize: Int64
    var mimeType: String
    var url: String // local path or remote URL
    var thumbnailUrl: String?
    
    init(fileName: String, fileSize: Int64, mimeType: String, url: String) {
        self.fileName = fileName
        self.fileSize = fileSize
        self.mimeType = mimeType
        self.url = url
        self.thumbnailUrl = nil
    }
}

struct MessageReaction: Identifiable, Codable, Hashable {
    let id = UUID()
    var emoji: String
    var userId: UUID
    var timestamp: Date
    
    init(emoji: String, userId: UUID) {
        self.emoji = emoji
        self.userId = userId
        self.timestamp = Date()
    }
}
