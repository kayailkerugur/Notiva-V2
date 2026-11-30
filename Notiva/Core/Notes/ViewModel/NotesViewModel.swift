//
//  NotesViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class NotesViewModel: ObservableObject {
    @Published var notes: [Note] = []
    @Published var searchText: String = ""
    @Published var errorMessage: String?
    @Published var selectedFilter: NoteFilter = .all
    
    @Published var tags: [NoteTag] = []
    @Published var selectedTag: NoteTag?

    var filteredNotes: [Note] {
        let filteredByType: [Note]

        switch selectedFilter {
        case .all:
            filteredByType = notes
        case .pinned:
            filteredByType = notes.filter { $0.isPinned }
        case .favorites:
            filteredByType = notes.filter { $0.isFavorite }
        }

        let filteredByTag: [Note]

        if let selectedTag {
            filteredByTag = filteredByType.filter { note in
                note.tags.contains { $0.id == selectedTag.id }
            }
        } else {
            filteredByTag = filteredByType
        }

        let trimmedSearchText = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedSearchText.isEmpty else {
            return sortNotes(filteredByTag)
        }

        return filteredByTag
            .map { note in
                (note: note, score: searchScore(for: note, query: trimmedSearchText))
            }
            .filter { $0.score > 0 }
            .sorted {
                if $0.score != $1.score {
                    return $0.score > $1.score
                }

                return $0.note.updatedAt > $1.note.updatedAt
            }
            .map { $0.note }
    }

    var hasNotes: Bool {
        !notes.isEmpty
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func loadTags(context: ModelContext) {
        let descriptor = FetchDescriptor<NoteTag>(
            sortBy: [
                SortDescriptor(\NoteTag.name, order: .forward)
            ]
        )

        do {
            tags = try context.fetch(descriptor)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func sortNotes(_ notes: [Note]) -> [Note] {
        notes.sorted {
            if $0.isPinned != $1.isPinned {
                return $0.isPinned && !$1.isPinned
            }

            return $0.updatedAt > $1.updatedAt
        }
    }

    private func searchScore(for note: Note, query: String) -> Int {
        let normalizedQuery = query.normalizedForSearch
        let words = normalizedQuery
            .split(separator: " ")
            .map(String.init)

        guard !normalizedQuery.isEmpty else {
            return 0
        }

        var score = 0

        let title = note.title.normalizedForSearch
        let content = note.content.normalizedForSearch
        let tags = note.tags.map { $0.name.normalizedForSearch }

        if title == normalizedQuery {
            score += 120
        }

        if title.hasPrefix(normalizedQuery) {
            score += 90
        }

        if title.contains(normalizedQuery) {
            score += 70
        }

        if tags.contains(where: { $0 == normalizedQuery }) {
            score += 80
        }

        if tags.contains(where: { $0.contains(normalizedQuery) }) {
            score += 50
        }

        if content.contains(normalizedQuery) {
            score += 30
        }

        for word in words {
            if title.contains(word) {
                score += 20
            }

            if content.contains(word) {
                score += 8
            }

            if tags.contains(where: { $0.contains(word) }) {
                score += 14
            }
        }

        guard score > 0 else { return 0 }

        if note.isPinned {
            score += 8
        }

        if note.isFavorite {
            score += 5
        }

        return score
    }

    func loadNotes(context: ModelContext) {
        let descriptor = FetchDescriptor<Note>(
            sortBy: [
                SortDescriptor(\Note.updatedAt, order: .reverse)
            ]
        )

        do {
            notes = try context.fetch(descriptor)
            loadTags(context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func saveNote(_ note: NoteDraft, context: ModelContext) -> Bool {
        let noteId = note.id

        let descriptor = FetchDescriptor<Note>(
            predicate: #Predicate<Note> { item in
                item.id == noteId
            }
        )

        do {
            let existingNote: Note
            if let storedNote = try context.fetch(descriptor).first {
                existingNote = storedNote
            } else {
                existingNote = Note(id: note.id, title: note.title, content: note.content, createdAt: note.createdAt)
                context.insert(existingNote)
            }
            existingNote.title = note.title
            existingNote.content = note.content
            existingNote.isPinned = note.isPinned
            existingNote.isFavorite = note.isFavorite
            existingNote.updatedAt = Date()
            existingNote.tags = note.tags.filter { !$0.isDeleted && $0.modelContext != nil }
            existingNote.folder = note.folder
            existingNote.textStyle = note.textStyle
            existingNote.textColor = note.textColor
            existingNote.isAutoSaveEnabled = note.isAutoSaveEnabled
            existingNote.imageFileNames = note.imageFileNames

            try context.save()
            loadNotes(context: context)
            return true
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteNote(_ note: Note, context: ModelContext) {
        let imageFileNames = note.imageFileNames
        context.delete(note)

        do {
            try context.save()
            imageFileNames.forEach { NoteImageStorage.deleteImage(fileName: $0) }
            loadNotes(context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    func togglePinned(_ note: Note, context: ModelContext) {
        note.isPinned.toggle()
        note.updatedAt = Date()

        do {
            try context.save()
            loadNotes(context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }

    func toggleFavorite(_ note: Note, context: ModelContext) {
        note.isFavorite.toggle()
        note.updatedAt = Date()

        do {
            try context.save()
            loadNotes(context: context)
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
        }
    }
    
    var isSearchActive: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var emptyTitleKey: String {
        if isSearchActive {
            return String(localized: "notes.search.empty.title")
        }

        if selectedTag != nil {
            return String(localized: "notes.filter.empty.tag.title")
        }

        switch selectedFilter {
        case .all:
            return String(localized: "notes.empty.title")
        case .pinned:
            return String(localized: "notes.filter.empty.pinned.title")
        case .favorites:
            return String(localized: "notes.filter.empty.favorites.title")
        }
    }

    var emptyDescriptionKey: String {
        if isSearchActive {
            return String(localized: "notes.search.empty.description")
        }

        if selectedTag != nil {
            return String(localized: "notes.filter.empty.tag.description")
        }

        switch selectedFilter {
        case .all:
            return String(localized: "notes.empty.description")
        case .pinned:
            return String(localized: "notes.filter.empty.pinned.description")
        case .favorites:
            return String(localized: "notes.filter.empty.favorites.description")
        }
    }
}
