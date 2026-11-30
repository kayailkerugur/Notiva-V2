//
//  Folder.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData

@Model
final class Folder {
    @Attribute(.unique) var id: UUID
    var title: String
    var iconName: String
    var colorName: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Note.folder)
    var notes: [Note]

    @Relationship(deleteRule: .nullify, inverse: \TaskList.folder)
    var taskLists: [TaskList]

    init(
        id: UUID = UUID(),
        title: String,
        iconName: String = "folder.fill",
        colorName: String = FolderColor.blue.rawValue,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        notes: [Note] = [],
        taskLists: [TaskList] = []
    ) {
        self.id = id
        self.title = title
        self.iconName = iconName
        self.colorName = colorName
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.notes = notes
        self.taskLists = taskLists
    }
}
