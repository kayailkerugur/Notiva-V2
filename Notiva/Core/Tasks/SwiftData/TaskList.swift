//
//  TaskList.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData

@Model
final class TaskList {
    @Attribute(.unique) var id: UUID
    var title: String
    var iconName: String
    var dueDate: Date?
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \TaskItem.list)
    var tasks: [TaskItem]

    var folder: Folder?

    init(
        id: UUID = UUID(),
        title: String,
        iconName: String = "checklist",
        dueDate: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        tasks: [TaskItem] = [],
        folder: Folder? = nil
    ) {
        self.id = id
        self.title = title
        self.iconName = iconName
        self.dueDate = dueDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.tasks = tasks
        self.folder = folder
    }
}
