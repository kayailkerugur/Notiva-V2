//
//  NoteTag.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import Foundation
import SwiftData

@Model
final class NoteTag {
    @Attribute(.unique) var id: UUID
    var name: String
    var colorHex: String
    var createdAt: Date

    var notes: [Note]

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String = "#5B67F1",
        createdAt: Date = Date(),
        notes: [Note] = []
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.createdAt = createdAt
        self.notes = notes
    }
}
