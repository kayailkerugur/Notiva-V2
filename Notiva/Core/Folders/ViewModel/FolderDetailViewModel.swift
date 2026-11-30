//
//  FolderDetailViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class FolderDetailViewModel: ObservableObject {
    @Published var notes: [Note] = []
    @Published var taskLists: [TaskList] = []
    @Published var searchText: String = ""
    @Published var errorMessage: String?

    var filteredNotes: [Note] {
        let sortedNotes = notes.sorted { $0.updatedAt > $1.updatedAt }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !query.isEmpty else {
            return sortedNotes
        }

        return sortedNotes.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.content.localizedCaseInsensitiveContains(query)
        }
    }

    var filteredTaskLists: [TaskList] {
        let sortedLists = taskLists.sorted { $0.updatedAt > $1.updatedAt }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !query.isEmpty else {
            return sortedLists
        }

        return sortedLists.filter {
            $0.title.localizedCaseInsensitiveContains(query)
        }
    }

    var isEmpty: Bool {
        notes.isEmpty && taskLists.isEmpty
    }

    func loadContent(for folder: Folder, context: ModelContext) {
        let folderId = folder.id

        do {
            let notesDescriptor = FetchDescriptor<Note>(
                predicate: #Predicate<Note> { note in
                    note.folder?.id == folderId
                },
                sortBy: [
                    SortDescriptor(\Note.updatedAt, order: .reverse)
                ]
            )

            let taskListsDescriptor = FetchDescriptor<TaskList>(
                predicate: #Predicate<TaskList> { taskList in
                    taskList.folder?.id == folderId
                },
                sortBy: [
                    SortDescriptor(\TaskList.updatedAt, order: .reverse)
                ]
            )

            notes = try context.fetch(notesDescriptor)
            taskLists = try context.fetch(taskListsDescriptor)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
    
    func removeNoteFromFolder(
        _ note: Note,
        folder: Folder,
        context: ModelContext
    ) {
        note.folder = nil
        note.updatedAt = Date()
        folder.updatedAt = Date()

        do {
            try context.save()
            loadContent(for: folder, context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    func removeTaskListFromFolder(
        _ taskList: TaskList,
        folder: Folder,
        context: ModelContext
    ) {
        taskList.folder = nil
        taskList.updatedAt = Date()
        folder.updatedAt = Date()

        do {
            try context.save()
            loadContent(for: folder, context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }
}
