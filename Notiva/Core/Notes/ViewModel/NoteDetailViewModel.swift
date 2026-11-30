//
//  NoteDetailViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 1.05.2026.
//

import Foundation
import SwiftData
import PhotosUI
import SwiftUI
import Combine

@MainActor
final class NoteDetailViewModel: ObservableObject {
    @Published var content: String
    @Published var selectedTextStyle: NoteTextStyle
    @Published var selectedTextColor: NoteTextColor
    @Published var isAutoSaveEnabled: Bool
    @Published var imageFileNames: [String]
    @Published var hasUnsavedChanges = false
    @Published var errorMessage: String?

    private var addedImageFileNames: Set<String> = []

    let note: Note

    init(note: Note) {
        self.note = note
        self.content = note.content
        self.selectedTextStyle = note.textStyle
        self.selectedTextColor = note.textColor
        self.isAutoSaveEnabled = note.isAutoSaveEnabled
        self.imageFileNames = note.imageFileNames
    }

    var title: String {
        note.title
    }

    var canSave: Bool {
        !note.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var metaText: String {
        note.updatedAt.formatted(date: .abbreviated, time: .shortened)
    }

    func markAsChanged() {
        hasUnsavedChanges = true
    }

    @discardableResult
    func save(context: ModelContext) -> Bool {
        let removedImages = Set(note.imageFileNames).subtracting(imageFileNames)
        note.content = content.trimmingCharacters(in: .whitespacesAndNewlines)
        note.textStyle = selectedTextStyle
        note.textColor = selectedTextColor
        note.isAutoSaveEnabled = isAutoSaveEnabled
        note.imageFileNames = imageFileNames
        note.updatedAt = Date()

        do {
            try context.save()
            removedImages.forEach { NoteImageStorage.deleteImage(fileName: $0) }
            addedImageFileNames.subtract(imageFileNames)
            hasUnsavedChanges = false
            return true
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
            return false
        }
    }

    func removeImage(_ fileName: String) {
        imageFileNames.removeAll { $0 == fileName }
        if addedImageFileNames.remove(fileName) != nil {
            NoteImageStorage.deleteImage(fileName: fileName)
        }
        markAsChanged()
    }

    func discardChanges() {
        addedImageFileNames.forEach { NoteImageStorage.deleteImage(fileName: $0) }
        addedImageFileNames.removeAll()
        content = note.content
        selectedTextStyle = note.textStyle
        selectedTextColor = note.textColor
        isAutoSaveEnabled = note.isAutoSaveEnabled
        imageFileNames = note.imageFileNames
        hasUnsavedChanges = false
    }

    func saveImage(from item: PhotosPickerItem) async {
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                return
            }

            let fileName = try NoteImageStorage.saveImage(data: data)
            addedImageFileNames.insert(fileName)
            imageFileNames.append(fileName)
            markAsChanged()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
