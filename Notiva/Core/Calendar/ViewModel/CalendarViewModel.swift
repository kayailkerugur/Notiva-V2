//
//  CalendarViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class CalendarViewModel: ObservableObject {
    @Published var selectedDate: Date = Date()
    @Published var items: [CalendarDayItem] = []
    @Published var errorMessage: String?
    @Published var displayedMonth: Date = Date()
    @Published var selectedFilter: CalendarFilter = .all

    var selectedDayItems: [CalendarDayItem] {
        items
            .filter {
                Calendar.current.isDate($0.date, inSameDayAs: selectedDate)
            }
            .sorted {
                if $0.isCompleted != $1.isCompleted {
                    return !$0.isCompleted && $1.isCompleted
                }

                return $0.date < $1.date
            }
    }
    
    var filteredItems: [CalendarDayItem] {
        let baseItems: [CalendarDayItem]

        switch selectedFilter {
        case .all:
            baseItems = selectedDayItems
        case .today:
            baseItems = items.filter {
                Calendar.current.isDateInToday($0.date)
            }
        case .upcoming:
            baseItems = items.filter {
                !$0.isCompleted &&
                $0.date >= Calendar.current.startOfDay(for: Date())
            }
        case .overdue:
            baseItems = items.filter {
                $0.isOverdue
            }
        }

        return baseItems.sorted {
            if $0.isCompleted != $1.isCompleted {
                return !$0.isCompleted && $1.isCompleted
            }

            return $0.date < $1.date
        }
    }

    var hasItemsForSelectedDay: Bool {
        !selectedDayItems.isEmpty
    }
    
    var currentSectionTitle: String {
        switch selectedFilter {
        case .all:
            return selectedDate.formatted(date: .abbreviated, time: .omitted)
        case .today:
            return String(localized: "calendar.filter.today")
        case .upcoming:
            return String(localized: "calendar.filter.upcoming")
        case .overdue:
            return String(localized: "calendar.filter.overdue")
        }
    }

    func loadCalendarItems(context: ModelContext) {
        do {
            let taskLists = try context.fetch(FetchDescriptor<TaskList>())
            let tasks = try context.fetch(FetchDescriptor<TaskItem>())

            var loadedItems: [CalendarDayItem] = []

            loadedItems.append(
                contentsOf: taskLists.compactMap { taskList -> CalendarDayItem? in
                    guard let dueDate = taskList.dueDate else {
                        return nil
                    }

                    let isCompleted = !taskList.tasks.isEmpty &&
                    taskList.tasks.allSatisfy { $0.isCompleted }

                    return CalendarDayItem(
                        id: taskList.id,
                        title: taskList.title,
                        date: dueDate,
                        type: .taskList,
                        isCompleted: isCompleted,
                        taskId: nil,
                        taskListId: taskList.id
                    )
                }
            )

            loadedItems.append(
                contentsOf: tasks.compactMap { task -> CalendarDayItem? in
                    guard let dueDate = task.dueDate else {
                        return nil
                    }

                    return CalendarDayItem(
                        id: task.id,
                        title: task.title,
                        date: dueDate,
                        type: .task,
                        isCompleted: task.isCompleted,
                        taskId: task.id,
                        taskListId: task.list?.id
                    )
                }
            )

            items = loadedItems
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
    
    var monthDays: [CalendarMonthDay] {
        let calendar = Calendar.current

        guard
            let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth),
            let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start),
            let lastWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.end.addingTimeInterval(-1))
        else {
            return []
        }

        var days: [CalendarMonthDay] = []
        var currentDate = firstWeek.start

        while currentDate < lastWeek.end {
            days.append(
                CalendarMonthDay(
                    date: currentDate,
                    isCurrentMonth: calendar.isDate(currentDate, equalTo: displayedMonth, toGranularity: .month)
                )
            )

            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }

            currentDate = nextDate
        }

        return days
    }

    var displayedMonthTitle: String {
        displayedMonth.formatted(.dateTime.month(.wide).year())
    }

    var weekDaySymbols: [String] {
        let calendar = Calendar.current
        let symbols = calendar.shortWeekdaySymbols
        let offset = calendar.firstWeekday - 1
        return Array(symbols[offset...] + symbols[..<offset])
    }
    
    func hasItems(on date: Date) -> Bool {
        items.contains {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }

    func itemCount(on date: Date) -> Int {
        items.filter {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }.count
    }

    func goToPreviousMonth() {
        guard let newMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayedMonth) else {
            return
        }

        displayedMonth = newMonth
    }

    func goToNextMonth() {
        guard let newMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayedMonth) else {
            return
        }

        displayedMonth = newMonth
    }

    func goToToday() {
        selectedDate = Date()
        displayedMonth = Date()
    }
}
