//
//  FoldersViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class FoldersViewModel: ObservableObject {
    @Published var folders: [Folder] = []
    @Published var searchText: String = ""
    @Published var errorMessage: String?

    var filteredFolders: [Folder] {
        let sortedFolders = folders.sorted {
            $0.updatedAt > $1.updatedAt
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !query.isEmpty else {
            return sortedFolders
        }

        return sortedFolders.filter {
            $0.title.localizedCaseInsensitiveContains(query)
        }
    }

    var hasFolders: Bool {
        !folders.isEmpty
    }

    func loadFolders(context: ModelContext) {
        let descriptor = FetchDescriptor<Folder>(
            sortBy: [
                SortDescriptor(\Folder.updatedAt, order: .reverse)
            ]
        )

        do {
            folders = try context.fetch(descriptor)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func saveFolder(_ folder: FolderDraft, context: ModelContext) -> Bool {
        let folderId = folder.id

        let descriptor = FetchDescriptor<Folder>(
            predicate: #Predicate<Folder> { item in
                item.id == folderId
            }
        )

        do {
            if let existingFolder = try context.fetch(descriptor).first {
                existingFolder.title = folder.title
                existingFolder.iconName = folder.iconName
                existingFolder.updatedAt = Date()
                existingFolder.colorName = folder.colorName
            } else {
                context.insert(Folder(id: folder.id, title: folder.title, iconName: folder.iconName, colorName: folder.colorName, createdAt: folder.createdAt, updatedAt: folder.updatedAt))
            }

            try context.save()
            loadFolders(context: context)
            return true
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteFolder(_ folder: Folder, context: ModelContext) {
        for note in folder.notes {
            note.folder = nil
        }

        for taskList in folder.taskLists {
            taskList.folder = nil
        }

        context.delete(folder)

        do {
            try context.save()
            loadFolders(context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
}
