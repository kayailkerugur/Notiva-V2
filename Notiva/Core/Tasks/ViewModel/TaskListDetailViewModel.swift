//
//  TaskListDetailViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine
import SwiftUI

@MainActor
final class TaskListDetailViewModel: ObservableObject {
    private let notifications: any TaskReminderScheduling

    init(notifications: (any TaskReminderScheduling)? = nil) {
        self.notifications = notifications ?? NotificationManager.shared
    }

    @Published var tasks: [TaskItem] = []
    @Published var searchText: String = ""
    @Published var errorMessage: String?

    var filteredTasks: [TaskItem] {
        let base = tasks.sorted {
            if $0.isCompleted != $1.isCompleted {
                return !$0.isCompleted && $1.isCompleted
            }
            return $0.orderIndex < $1.orderIndex
        }

        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !q.isEmpty else { return base }

        return base.filter {
            $0.title.localizedCaseInsensitiveContains(q) ||
            $0.details.localizedCaseInsensitiveContains(q)
        }
    }

    var hasTasks: Bool {
        !tasks.isEmpty
    }

    func loadTasks(for taskList: TaskList, context: ModelContext) {
        let listId = taskList.id

        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate<TaskItem> { task in
                task.list?.id == listId
            },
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
    
    func moveTasks(from source: IndexSet, to destination: Int, in taskList: TaskList, context: ModelContext) {
        guard searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        var currentTasks = filteredTasks.filter { !$0.isCompleted }
        guard source.allSatisfy({ currentTasks.indices.contains($0) }),
              (0...currentTasks.count).contains(destination) else { return }

        currentTasks.move(fromOffsets: source, toOffset: destination)

        for (index, task) in currentTasks.enumerated() {
            task.orderIndex = index
        }

        do {
            try context.save()
            loadTasks(for: taskList, context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func saveTask(_ task: TaskItem, in taskList: TaskList, context: ModelContext) -> Bool {
        let taskId = task.id
        clampTaskDueDate(task, by: taskList)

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
                existingTask.list = taskList
                existingTask.updatedAt = Date()
                existingTask.hasReminder = task.hasReminder
                existingTask.reminderDate = task.reminderDate
            } else {
                task.orderIndex = (taskList.tasks.map(\.orderIndex).max() ?? -1) + 1
                context.insert(task)
                task.list = taskList
            }

            taskList.updatedAt = Date()

            try context.save()
            handleReminder(for: task)
            loadTasks(for: taskList, context: context)
            return true
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func clampTaskDueDate(_ task: TaskItem, by taskList: TaskList) {
        guard let listDueDate = taskList.dueDate else {
            return
        }

        if task.dueDate == nil || task.dueDate! > listDueDate {
            task.dueDate = listDueDate
        }
    }
    
    private func handleReminder(for task: TaskItem) {
        notifications.cancelTaskReminder(id: task.id)

        guard
            task.hasReminder,
            let reminderDate = task.reminderDate,
            reminderDate > Date(),
            !task.isCompleted
        else {
            return
        }

        notifications.scheduleTaskReminder(
            id: task.id,
            title: task.title,
            body: String(localized: "tasks.notification.body"),
            date: reminderDate
        )
    }
    
    func updatePriority(
        _ task: TaskItem,
        priority: TaskPriority,
        in taskList: TaskList,
        context: ModelContext
    ) {
        task.priority = priority
        task.updatedAt = Date()
        taskList.updatedAt = Date()

        do {
            try context.save()
            loadTasks(for: taskList, context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    func toggleCompleted(_ task: TaskItem, in taskList: TaskList, context: ModelContext) {
        task.isCompleted.toggle()
        task.updatedAt = Date()
        taskList.updatedAt = Date()

        do {
            try context.save()
            loadTasks(for: taskList, context: context)
            if task.isCompleted {
                notifications.cancelTaskReminder(id: task.id)
            } else {
                handleReminder(for: task)
            }
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    func deleteTask(_ task: TaskItem, in taskList: TaskList, context: ModelContext) {
        let reminderID = task.id
        context.delete(task)
        taskList.updatedAt = Date()

        do {
            try context.save()
            notifications.cancelTaskReminder(id: reminderID)
            loadTasks(for: taskList, context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
}
