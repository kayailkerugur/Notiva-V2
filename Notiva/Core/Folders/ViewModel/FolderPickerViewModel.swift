//
//  FolderPickerViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class FolderPickerViewModel: ObservableObject {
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

    func loadFolders(context: ModelContext) {
        do {
            folders = try context.fetch(
                FetchDescriptor<Folder>(
                    sortBy: [
                        SortDescriptor(\Folder.updatedAt, order: .reverse)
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
