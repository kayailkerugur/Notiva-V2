//
//  GlobalSearchViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class GlobalSearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var notes: [Note] = []
    @Published var tasks: [TaskItem] = []
    @Published var taskLists: [TaskList] = []
    @Published var folders: [Folder] = []
    @Published var errorMessage: String?

    var results: [GlobalSearchResult] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedQuery.isEmpty else {
            return recentResults
        }

        let normalizedQuery = trimmedQuery.normalizedForSearch

        let noteResults = notes.compactMap {
            buildNoteResult($0, query: normalizedQuery)
        }

        let taskResults = tasks.compactMap {
            buildTaskResult($0, query: normalizedQuery)
        }

        let taskListResults = taskLists.compactMap {
            buildTaskListResult($0, query: normalizedQuery)
        }

        let folderResults = folders.compactMap {
            buildFolderResult($0, query: normalizedQuery)
        }

        return (noteResults + taskResults + taskListResults + folderResults)
            .filter { $0.score > 0 }
            .sorted {
                if $0.score != $1.score {
                    return $0.score > $1.score
                }

                return $0.date > $1.date
            }
    }

    var recentResults: [GlobalSearchResult] {
        let noteResults = notes.prefix(3).map {
            GlobalSearchResult(
                id: $0.id,
                title: $0.title,
                subtitle: $0.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? String(localized: "notes.card.noContent")
                : $0.content,
                type: .note,
                date: $0.updatedAt,
                note: $0,
                task: nil,
                taskList: nil,
                folder: nil,
                score: 0
            )
        }

        let taskResults = tasks.prefix(3).map {
            GlobalSearchResult(
                id: $0.id,
                title: $0.title,
                subtitle: $0.list?.title ?? String(localized: "globalSearch.subtitle.noList"),
                type: .task,
                date: $0.updatedAt,
                note: nil,
                task: $0,
                taskList: $0.list,
                folder: nil,
                score: 0
            )
        }

        let taskListResults = taskLists.prefix(3).map {
            GlobalSearchResult(
                id: $0.id,
                title: $0.title,
                subtitle: $0.folder?.title ?? String(localized: "folders.picker.noFolder"),
                type: .taskList,
                date: $0.updatedAt,
                note: nil,
                task: nil,
                taskList: $0,
                folder: nil,
                score: 0
            )
        }

        let folderResults = folders.prefix(3).map {
            GlobalSearchResult(
                id: $0.id,
                title: $0.title,
                subtitle: String(localized: "globalSearch.subtitle.folder"),
                type: .folder,
                date: $0.updatedAt,
                note: nil,
                task: nil,
                taskList: nil,
                folder: $0,
                score: 0
            )
        }

        return (noteResults + taskResults + taskListResults + folderResults)
            .sorted { $0.date > $1.date }
            .prefix(10)
            .map { $0 }
    }

    var isSearchActive: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var isEmpty: Bool {
        results.isEmpty
    }

    func loadData(context: ModelContext) {
        do {
            notes = try context.fetch(
                FetchDescriptor<Note>(
                    sortBy: [SortDescriptor(\Note.updatedAt, order: .reverse)]
                )
            )

            tasks = try context.fetch(
                FetchDescriptor<TaskItem>(
                    sortBy: [SortDescriptor(\TaskItem.updatedAt, order: .reverse)]
                )
            )

            taskLists = try context.fetch(
                FetchDescriptor<TaskList>(
                    sortBy: [SortDescriptor(\TaskList.updatedAt, order: .reverse)]
                )
            )

            folders = try context.fetch(
                FetchDescriptor<Folder>(
                    sortBy: [SortDescriptor(\Folder.updatedAt, order: .reverse)]
                )
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }

    private func buildNoteResult(_ note: Note, query: String) -> GlobalSearchResult? {
        let title = note.title.normalizedForSearch
        let content = note.content.normalizedForSearch
        let folder = note.folder?.title.normalizedForSearch ?? ""
        let tags = note.tags.map { $0.name.normalizedForSearch }

        var score = 0

        if title == query { score += 120 }
        if title.hasPrefix(query) { score += 90 }
        if title.contains(query) { score += 70 }
        if content.contains(query) { score += 30 }
        if folder.contains(query) { score += 25 }
        if tags.contains(where: { $0.contains(query) }) { score += 50 }

        guard score > 0 else {
            return nil
        }

        return GlobalSearchResult(
            id: note.id,
            title: note.title,
            subtitle: note.folder?.title ?? String(localized: "globalSearch.subtitle.note"),
            type: .note,
            date: note.updatedAt,
            note: note,
            task: nil,
            taskList: nil,
            folder: note.folder,
            score: score
        )
    }

    private func buildTaskResult(_ task: TaskItem, query: String) -> GlobalSearchResult? {
        let title = task.title.normalizedForSearch
        let details = task.details.normalizedForSearch
        let listTitle = task.list?.title.normalizedForSearch ?? ""
        let folderTitle = task.list?.folder?.title.normalizedForSearch ?? ""

        var score = 0

        if title == query { score += 120 }
        if title.hasPrefix(query) { score += 90 }
        if title.contains(query) { score += 70 }
        if details.contains(query) { score += 30 }
        if listTitle.contains(query) { score += 35 }
        if folderTitle.contains(query) { score += 25 }

        guard score > 0 else {
            return nil
        }

        return GlobalSearchResult(
            id: task.id,
            title: task.title,
            subtitle: task.list?.title ?? String(localized: "globalSearch.subtitle.noList"),
            type: .task,
            date: task.updatedAt,
            note: nil,
            task: task,
            taskList: task.list,
            folder: task.list?.folder,
            score: score
        )
    }

    private func buildTaskListResult(_ taskList: TaskList, query: String) -> GlobalSearchResult? {
        let title = taskList.title.normalizedForSearch
        let folderTitle = taskList.folder?.title.normalizedForSearch ?? ""

        var score = 0

        if title == query { score += 120 }
        if title.hasPrefix(query) { score += 90 }
        if title.contains(query) { score += 70 }
        if folderTitle.contains(query) { score += 25 }

        guard score > 0 else {
            return nil
        }

        return GlobalSearchResult(
            id: taskList.id,
            title: taskList.title,
            subtitle: taskList.folder?.title ?? String(localized: "folders.picker.noFolder"),
            type: .taskList,
            date: taskList.updatedAt,
            note: nil,
            task: nil,
            taskList: taskList,
            folder: taskList.folder,
            score: score
        )
    }

    private func buildFolderResult(_ folder: Folder, query: String) -> GlobalSearchResult? {
        let title = folder.title.normalizedForSearch

        var score = 0

        if title == query { score += 120 }
        if title.hasPrefix(query) { score += 90 }
        if title.contains(query) { score += 70 }

        guard score > 0 else {
            return nil
        }

        return GlobalSearchResult(
            id: folder.id,
            title: folder.title,
            subtitle: String(localized: "globalSearch.subtitle.folder"),
            type: .folder,
            date: folder.updatedAt,
            note: nil,
            task: nil,
            taskList: nil,
            folder: folder,
            score: score
        )
    }
}
