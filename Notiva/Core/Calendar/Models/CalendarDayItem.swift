//
//  CalendarDayItem.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

struct CalendarDayItem: Identifiable {
    let id: UUID
    let title: String
    let date: Date
    let type: CalendarItemType
    let isCompleted: Bool
    
    let taskId: UUID?
    let taskListId: UUID?
    
    var isOverdue: Bool {
        guard !isCompleted else { return false }
        return date < Calendar.current.startOfDay(for: Date())
    }
}
