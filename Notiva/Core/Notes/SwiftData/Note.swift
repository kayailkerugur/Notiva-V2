//
//  Note.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import Foundation
import SwiftData

@Model
final class Note {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    var isFavorite: Bool

    @Relationship(inverse: \NoteTag.notes)
    var tags: [NoteTag]

    var folder: Folder?
    
    var textStyleRawValue: String
    var textColorRawValue: String
    var isAutoSaveEnabled: Bool
    var imageFileNames: [String]

    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isPinned: Bool = false,
        isFavorite: Bool = false,
        tags: [NoteTag] = [],
        folder: Folder? = nil,
        textStyle: NoteTextStyle = .regular,
        textColor: NoteTextColor = .primary,
        isAutoSaveEnabled: Bool = true,
        imageFileNames: [String] = []
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isPinned = isPinned
        self.isFavorite = isFavorite
        self.tags = tags
        self.folder = folder
        self.textStyleRawValue = textStyle.rawValue
        self.textColorRawValue = textColor.rawValue
        self.isAutoSaveEnabled = isAutoSaveEnabled
        self.imageFileNames = imageFileNames
    }
    
    var textStyle: NoteTextStyle {
        get {
            NoteTextStyle(rawValue: textStyleRawValue) ?? .regular
        }
        set {
            textStyleRawValue = newValue.rawValue
        }
    }

    var textColor: NoteTextColor {
        get {
            NoteTextColor(rawValue: textColorRawValue) ?? .primary
        }
        set {
            textColorRawValue = newValue.rawValue
        }
    }
}
