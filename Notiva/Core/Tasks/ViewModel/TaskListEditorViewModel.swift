//
//  TaskListEditorViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import Combine

@MainActor
final class TaskListEditorViewModel: ObservableObject {
    @Published var title: String
    @Published var selectedIcon: TaskListIcon
    @Published var hasDueDate: Bool
    @Published var dueDate: Date
    
    @Published var selectedFolder: Folder?

    private let draftID = UUID()
    let editingTaskList: TaskList?

    init(taskList: TaskList? = nil) {
        self.editingTaskList = taskList
        self.title = taskList?.title ?? ""
        self.selectedIcon = TaskListIcon(rawValue: taskList?.iconName ?? "") ?? .checklist
        self.hasDueDate = taskList?.dueDate != nil
        self.dueDate = taskList?.dueDate ?? Date()
        self.selectedFolder = taskList?.folder
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var navigationTitleKey: String {
        editingTaskList == nil ? String(localized: "tasks.lists.editor.new.title") : String(localized: "tasks.lists.editor.edit.title")
    }

    func buildTaskList() -> TaskListDraft {
        TaskListDraft(
            id: editingTaskList?.id ?? draftID,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            iconName: selectedIcon.rawValue,
            dueDate: hasDueDate ? dueDate : nil,
            createdAt: editingTaskList?.createdAt ?? Date(),
            updatedAt: Date(),
            folder: selectedFolder
        )
    }
}
