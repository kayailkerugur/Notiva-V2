//
//  FolderIcon.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

enum FolderIcon: String, CaseIterable, Identifiable {
    case folder
    case briefcase
    case book
    case graduation
    case house
    case star
    case heart
    case lightbulb
    case tray

    var id: String { rawValue }

    var systemName: String {
        switch self {
        case .folder:
            "folder.fill"
        case .briefcase:
            "briefcase.fill"
        case .book:
            "book.fill"
        case .graduation:
            "graduationcap.fill"
        case .house:
            "house.fill"
        case .star:
            "star.fill"
        case .heart:
            "heart.fill"
        case .lightbulb:
            "lightbulb.fill"
        case .tray:
            "tray.full.fill"
        }
    }

    static func systemName(for rawValue: String) -> String {
        FolderIcon(rawValue: rawValue)?.systemName ?? rawValue
    }
}
