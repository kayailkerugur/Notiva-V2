//
//  NoteFilter.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import Foundation

enum NoteFilter: CaseIterable, Identifiable {
    case all
    case pinned
    case favorites

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .all:
            String(localized: "notes.filter.all")
        case .pinned:
            String(localized: "notes.filter.pinned")
        case .favorites:
            String(localized: "notes.filter.favorites")
        }
    }

    var icon: String {
        switch self {
        case .all:
            "note.text"
        case .pinned:
            "pin.fill"
        case .favorites:
            "star.fill"
        }
    }
}
