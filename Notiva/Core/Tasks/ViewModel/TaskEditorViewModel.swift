//
//  TaskEditorViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import Combine

@MainActor
final class TaskEditorViewModel: ObservableObject {
    @Published var title: String
    @Published var details: String
    @Published var priority: TaskPriority
    @Published var hasDueDate: Bool
    @Published var dueDate: Date
    @Published var isCompleted: Bool

    private let draftID = UUID()
    let editingTask: TaskItem?
    let maximumDueDate: Date?
    
    @Published var hasReminder: Bool
    @Published var reminderDate: Date

    init(
        task: TaskItem? = nil,
        maximumDueDate: Date? = nil
    ) {
        self.editingTask = task
        self.maximumDueDate = maximumDueDate
        self.title = task?.title ?? ""
        self.details = task?.details ?? ""
        self.priority = task?.priority ?? .medium
        self.hasDueDate = task?.dueDate != nil
        self.dueDate = task?.dueDate ?? maximumDueDate ?? Date()
        self.isCompleted = task?.isCompleted ?? false
        self.hasReminder = task?.hasReminder ?? false
        self.reminderDate = task?.reminderDate ?? Date().addingTimeInterval(3600)
    }

    var dueDateRange: ClosedRange<Date> {
        let today = Calendar.current.startOfDay(for: Date())
        let upper = maximumDueDate ?? .distantFuture
        let lower = min(today, dueDate, upper)
        return lower...upper
    }

    var reminderLowerBound: Date {
        min(reminderDate, Date())
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var navigationTitleKey: String {
        editingTask == nil ? String(localized: "tasks.editor.new.title") : String(localized: "tasks.editor.edit.title")
    }

    func buildTask() -> TaskItem {
        TaskItem(
            id: editingTask?.id ?? draftID,
            title: normalizedTitle,
            details: normalizedDetails,
            createdAt: editingTask?.createdAt ?? Date(),
            updatedAt: Date(),
            dueDate: normalizedDueDate,
            isCompleted: isCompleted,
            priority: priority,
            hasReminder: hasReminder,
            reminderDate: hasReminder ? reminderDate : nil
        )
    }

    private var normalizedDueDate: Date? {
        guard hasDueDate else {
            return nil
        }

        guard let maximumDueDate else {
            return dueDate
        }

        return min(dueDate, maximumDueDate)
    }

    private var normalizedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var normalizedDetails: String {
        details.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
