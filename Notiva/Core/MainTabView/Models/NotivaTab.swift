//
//  NotivaTab.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import Foundation

enum NotivaTab: Hashable {
    case home
    case folders
    case notes
    case tasks
    case calendar

    var title: String {
        switch self {
        case .home:
            String(localized: "tab.home")
        case .notes:
            String(localized: "tab.notes")
        case .tasks:
            String(localized: "tab.tasks")
        case .calendar:
            String(localized: "tab.calendar")
        case .folders:
            String(localized: "tab.folders")
        }
    }

    var icon: String {
        switch self {
        case .home:
            "house.fill"
        case .notes:
            "note.text"
        case .tasks:
            "checklist"
        case .calendar:
            "calendar"
        case .folders:
            "folder"
        }
    }
}
