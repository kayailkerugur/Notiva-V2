//
//  CalendarItemType.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

enum CalendarItemType {
    case task
    case taskList

    var title: String {
        switch self {
        case .task:
            String(localized: "calendar.item.task")
        case .taskList:
            String(localized: "calendar.item.taskList")
        }
    }

    var icon: String {
        switch self {
        case .task:
            "checkmark.circle"
        case .taskList:
            "checklist"
        }
    }
}
