//
//  TaskPriority.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

enum TaskPriority: String, CaseIterable, Identifiable, Codable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var title: String {
        switch self {
        case .low:
            String(localized: "tasks.priority.low")
        case .medium:
            String(localized: "tasks.priority.medium")
        case .high:
            String(localized: "tasks.priority.high")
        }
    }

    var icon: String {
        switch self {
        case .low:
            "arrow.down.circle"
        case .medium:
            "minus.circle"
        case .high:
            "exclamationmark.circle"
        }
    }
}
