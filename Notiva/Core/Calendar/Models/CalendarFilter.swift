//
//  CalendarFilter.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

enum CalendarFilter: CaseIterable, Identifiable {
    case all
    case today
    case upcoming
    case overdue

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .all:
            String(localized: "calendar.filter.all")
        case .today:
            String(localized: "calendar.filter.today")
        case .upcoming:
            String(localized: "calendar.filter.upcoming")
        case .overdue:
            String(localized: "calendar.filter.overdue")
        }
    }

    var icon: String {
        switch self {
        case .all:
            "calendar"
        case .today:
            "sun.max.fill"
        case .upcoming:
            "clock.fill"
        case .overdue:
            "exclamationmark.circle.fill"
        }
    }
}
