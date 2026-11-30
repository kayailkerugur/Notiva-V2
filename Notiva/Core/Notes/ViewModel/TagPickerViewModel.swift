//
//  TagPickerViewModel.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class TagPickerViewModel: ObservableObject {
    @Published var tags: [NoteTag] = []
    @Published var searchText: String = ""
    @Published var errorMessage: String?
    
    var filteredTags: [NoteTag] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmed.isEmpty else {
            return tags.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
        
        return tags
            .filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
    
    var canCreateTag: Bool {
        let normalized = normalizedSearchText
        
        guard !normalized.isEmpty else {
            return false
        }
        
        return !tags.contains {
            $0.name.localizedCaseInsensitiveCompare(normalized) == .orderedSame
        }
    }
    
    var normalizedSearchText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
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
    
    func createTag(context: ModelContext) -> NoteTag? {
        let name = normalizedSearchText
        
        guard !name.isEmpty else {
            return nil
        }
        
        if let existingTag = tags.first(where: {
            $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame
        }) {
            return existingTag
        }
        
        let tag = NoteTag(name: name)
        
        do {
            context.insert(tag)
            try context.save()
            loadTags(context: context)
            return tag
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
    
    func updateTag(_ tag: NoteTag, newName: String, context: ModelContext) {
        let normalizedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !normalizedName.isEmpty else {
            return
        }
        
        let isDuplicate = tags.contains {
            $0.id != tag.id &&
            $0.name.localizedCaseInsensitiveCompare(normalizedName) == .orderedSame
        }
        
        guard !isDuplicate else {
            errorMessage = String(localized: "notes.tags.error.duplicate")
            return
        }
        
        tag.name = normalizedName
        
        do {
            try context.save()
            loadTags(context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func deleteTag(_ tag: NoteTag, context: ModelContext) {
        do {
            let notes = try context.fetch(FetchDescriptor<Note>())
            
            for note in notes {
                note.tags.removeAll { $0.id == tag.id }
            }
            
            context.delete(tag)
            try context.save()
            loadTags(context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
}
