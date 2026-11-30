//
//  TaskListIcon.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

enum TaskListIcon: String, CaseIterable, Identifiable {
    case checklist
    case cart
    case book
    case laptop
    case briefcase
    case house
    case heart
    case flag

    var id: String { rawValue }

    var systemName: String {
        switch self {
        case .checklist:
            "checklist"
        case .cart:
            "cart.fill"
        case .book:
            "book.fill"
        case .laptop:
            "laptopcomputer"
        case .briefcase:
            "briefcase.fill"
        case .house:
            "house.fill"
        case .heart:
            "heart.fill"
        case .flag:
            "flag.fill"
        }
    }

    static func systemName(for rawValue: String) -> String {
        TaskListIcon(rawValue: rawValue)?.systemName ?? rawValue
    }
}
