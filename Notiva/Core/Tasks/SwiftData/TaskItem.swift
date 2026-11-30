//
//  TaskItem.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData

@Model
final class TaskItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var details: String
    var createdAt: Date
    var updatedAt: Date
    var dueDate: Date?
    var isCompleted: Bool
    var priorityRawValue: String
    var orderIndex: Int

    var list: TaskList?
    
    var hasReminder: Bool
    var reminderDate: Date?

    init(
        id: UUID = UUID(),
        title: String,
        details: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        priority: TaskPriority = .medium,
        orderIndex: Int = 0,
        list: TaskList? = nil,
        hasReminder: Bool = false,
        reminderDate: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.priorityRawValue = priority.rawValue
        self.list = list
        self.orderIndex = orderIndex
        self.hasReminder = hasReminder
        self.reminderDate = reminderDate
    }

    var priority: TaskPriority {
        get {
            TaskPriority(rawValue: priorityRawValue) ?? .medium
        }
        set {
            priorityRawValue = newValue.rawValue
        }
    }
}
