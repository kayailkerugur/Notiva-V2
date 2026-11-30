//
//  TasksViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class TasksViewModel: ObservableObject {
    @Published var tasks: [TaskItem] = []
    @Published var searchText: String = ""
    @Published var errorMessage: String?

    var filteredTasks: [TaskItem] {
        let sortedTasks = tasks.sorted {
            if $0.isCompleted != $1.isCompleted {
                return !$0.isCompleted && $1.isCompleted
            }

            return $0.updatedAt > $1.updatedAt
        }

        let trimmedSearchText = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedSearchText.isEmpty else {
            return sortedTasks
        }

        return sortedTasks.filter {
            $0.title.localizedCaseInsensitiveContains(trimmedSearchText) ||
            $0.details.localizedCaseInsensitiveContains(trimmedSearchText)
        }
    }

    var hasTasks: Bool {
        !tasks.isEmpty
    }

    func loadTasks(context: ModelContext) {
        let descriptor = FetchDescriptor<TaskItem>(
            sortBy: [
                SortDescriptor(\TaskItem.updatedAt, order: .reverse)
            ]
        )

        do {
            tasks = try context.fetch(descriptor)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveTask(_ task: TaskItem, context: ModelContext) {
        let taskId = task.id

        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate<TaskItem> { item in
                item.id == taskId
            }
        )

        do {
            if let existingTask = try context.fetch(descriptor).first {
                existingTask.title = task.title
                existingTask.details = task.details
                existingTask.dueDate = task.dueDate
                existingTask.priority = task.priority
                existingTask.isCompleted = task.isCompleted
                existingTask.updatedAt = Date()
            } else {
                context.insert(task)
            }

            try context.save()
            loadTasks(context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleCompleted(_ task: TaskItem, context: ModelContext) {
        task.isCompleted.toggle()
        task.updatedAt = Date()

        do {
            try context.save()
            loadTasks(context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteTask(_ task: TaskItem, context: ModelContext) {
        context.delete(task)

        do {
            try context.save()
            loadTasks(context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
}
