//
//  NoteEditorViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import Foundation
import Combine

@MainActor
final class NoteEditorViewModel: ObservableObject {
    @Published var title: String
    @Published var content: String
    @Published var isPinned: Bool
    @Published var isFavorite: Bool
    @Published var selectedTags: [NoteTag]
    @Published var selectedFolder: Folder?
    @Published var selectedTextStyle: NoteTextStyle
    @Published var selectedTextColor: NoteTextColor
    @Published var isAutoSaveEnabled: Bool
    @Published var imageFileNames: [String]
    @Published var hasUnsavedChanges = false
    
    private let draftID = UUID()
    let editingNote: Note?
    
    init(note: Note? = nil) {
        self.editingNote = note
        self.title = note?.title ?? ""
        self.content = note?.content ?? ""
        self.isPinned = note?.isPinned ?? false
        self.isFavorite = note?.isFavorite ?? false
        self.selectedTags = note?.tags ?? []
        self.selectedFolder = note?.folder
        self.selectedTextStyle = note?.textStyle ?? .regular
        self.selectedTextColor = note?.textColor ?? .primary
        self.isAutoSaveEnabled = note?.isAutoSaveEnabled ?? true
        self.imageFileNames = note?.imageFileNames ?? []
    }
    
    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var navigationTitleKey: String {
        editingNote == nil ? String(localized: "notes.editor.new.title") : String(localized: "notes.editor.edit.title")
    }
    
    func buildNote() -> NoteDraft {
        NoteDraft(
            id: editingNote?.id ?? draftID,
            title: normalizedTitle,
            content: content.trimmingCharacters(in: .whitespacesAndNewlines),
            createdAt: editingNote?.createdAt ?? Date(),
            updatedAt: Date(),
            isPinned: isPinned,
            isFavorite: isFavorite,
            tags: selectedTags,
            folder: selectedFolder,
            textStyle: selectedTextStyle,
            textColor: selectedTextColor,
            isAutoSaveEnabled: isAutoSaveEnabled,
            imageFileNames: imageFileNames
        )
    }
    
    private var normalizedTitle: String {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !trimmedTitle.isEmpty {
            return trimmedTitle
        }
        
        return String(localized: "notes.editor.untitled")
    }
    
    func markAsChanged() {
        
        hasUnsavedChanges = true
        
    }
    
}
