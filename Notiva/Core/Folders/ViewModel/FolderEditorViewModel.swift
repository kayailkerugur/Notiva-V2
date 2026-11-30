//
//  FolderEditorViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import Combine

@MainActor
final class FolderEditorViewModel: ObservableObject {
    @Published var title: String
    @Published var selectedIcon: FolderIcon
    @Published var selectedColor: FolderColor

    private let draftID = UUID()
    let editingFolder: Folder?

    init(folder: Folder? = nil) {
        self.editingFolder = folder
        self.title = folder?.title ?? ""
        self.selectedIcon = FolderIcon(rawValue: folder?.iconName ?? "") ?? .folder
        self.selectedColor = FolderColor(rawValue: folder?.colorName ?? "") ?? .blue
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var navigationTitleKey: String {
        editingFolder == nil ? String(localized: "folders.editor.new.title") : String(localized: "folders.editor.edit.title")
    }

    func buildFolder() -> FolderDraft {
        FolderDraft(
            id: editingFolder?.id ?? draftID,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            iconName: selectedIcon.rawValue,
            colorName: selectedColor.rawValue,
            createdAt: editingFolder?.createdAt ?? Date(),
            updatedAt: Date()
        )
    }
}
