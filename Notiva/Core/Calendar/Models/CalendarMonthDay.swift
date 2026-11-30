//
//  CalendarMonthDay.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

struct CalendarMonthDay: Identifiable {
    let id = UUID()
    let date: Date
    let isCurrentMonth: Bool
}
