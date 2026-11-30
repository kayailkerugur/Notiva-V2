//
//  HomeViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var notes: [Note] = []
    @Published var taskLists: [TaskList] = []
    @Published var tasks: [TaskItem] = []
    @Published var errorMessage: String?

    var totalNotesCount: Int {
        notes.count
    }

    var totalTaskListsCount: Int {
        taskLists.count
    }

    var totalTasksCount: Int {
        tasks.count
    }

    var completedTasksCount: Int {
        tasks.filter { $0.isCompleted }.count
    }

    var todayTasks: [TaskItem] {
        tasks
            .filter { task in
                guard let dueDate = task.dueDate else {
                    return false
                }

                return Calendar.current.isDateInToday(dueDate)
            }
            .sorted {
                if $0.isCompleted != $1.isCompleted {
                    return !$0.isCompleted && $1.isCompleted
                }

                return $0.updatedAt > $1.updatedAt
            }
    }

    var overdueTasks: [TaskItem] {
        let today = Calendar.current.startOfDay(for: Date())

        return tasks
            .filter { task in
                guard let dueDate = task.dueDate else {
                    return false
                }

                return !task.isCompleted && dueDate < today
            }
            .sorted { $0.dueDate ?? Date() < $1.dueDate ?? Date() }
    }

    var recentNotes: [Note] {
        Array(
            notes
                .sorted { $0.updatedAt > $1.updatedAt }
                .prefix(3)
        )
    }

    var completionProgress: Double {
        guard totalTasksCount > 0 else {
            return 0
        }

        return Double(completedTasksCount) / Double(totalTasksCount)
    }

    func loadDashboardData(context: ModelContext) {
        do {
            notes = try context.fetch(
                FetchDescriptor<Note>(
                    sortBy: [
                        SortDescriptor(\Note.updatedAt, order: .reverse)
                    ]
                )
            )

            taskLists = try context.fetch(
                FetchDescriptor<TaskList>(
                    sortBy: [
                        SortDescriptor(\TaskList.updatedAt, order: .reverse)
                    ]
                )
            )

            tasks = try context.fetch(
                FetchDescriptor<TaskItem>(
                    sortBy: [
                        SortDescriptor(\TaskItem.updatedAt, order: .reverse)
                    ]
                )
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
}
