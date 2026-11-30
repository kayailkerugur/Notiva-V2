//
//  TaskListsViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class TaskListsViewModel: ObservableObject {
    private let notifications: any TaskReminderScheduling

    init(notifications: (any TaskReminderScheduling)? = nil) {
        self.notifications = notifications ?? NotificationManager.shared
    }

    @Published var taskLists: [TaskList] = []
    @Published var searchText: String = ""
    @Published var errorMessage: String?

    var filteredTaskLists: [TaskList] {
        let sortedLists = taskLists.sorted {
            $0.updatedAt > $1.updatedAt
        }

        let trimmedSearchText = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedSearchText.isEmpty else {
            return sortedLists
        }

        return sortedLists.filter {
            $0.title.localizedCaseInsensitiveContains(trimmedSearchText)
        }
    }

    var hasTaskLists: Bool {
        !taskLists.isEmpty
    }

    func loadTaskLists(context: ModelContext) {
        let descriptor = FetchDescriptor<TaskList>(
            sortBy: [
                SortDescriptor(\TaskList.updatedAt, order: .reverse)
            ]
        )

        do {
            taskLists = try context.fetch(descriptor)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func saveTaskList(_ taskList: TaskListDraft, context: ModelContext) -> Bool {
        let listId = taskList.id

        let descriptor = FetchDescriptor<TaskList>(
            predicate: #Predicate<TaskList> { item in
                item.id == listId
            }
        )

        do {
            if let existingList = try context.fetch(descriptor).first {
                existingList.title = taskList.title
                existingList.iconName = taskList.iconName
                existingList.dueDate = taskList.dueDate
                existingList.updatedAt = Date()
                existingList.folder = taskList.folder

                clampTaskDueDates(in: existingList)
            } else {
                let newList = TaskList(id: taskList.id, title: taskList.title, iconName: taskList.iconName,
                                       dueDate: taskList.dueDate, createdAt: taskList.createdAt)
                context.insert(newList)
                newList.folder = taskList.folder
            }

            try context.save()
            loadTaskLists(context: context)
            return true
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func clampTaskDueDates(in taskList: TaskList) {
        guard let listDueDate = taskList.dueDate else {
            return
        }

        for task in taskList.tasks {
            if task.dueDate == nil || task.dueDate! > listDueDate {
                task.dueDate = listDueDate
                task.updatedAt = Date()
            }
        }
    }

    func deleteTaskList(_ taskList: TaskList, context: ModelContext) {
        let reminderIDs = taskList.tasks.map(\.id)
        context.delete(taskList)

        do {
            try context.save()
            reminderIDs.forEach { notifications.cancelTaskReminder(id: $0) }
            loadTaskLists(context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
}
