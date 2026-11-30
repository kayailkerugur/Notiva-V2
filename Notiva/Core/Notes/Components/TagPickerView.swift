//
//  TagPickerView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI
import SwiftData

struct TagPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @StateObject private var viewModel = TagPickerViewModel()
    @State private var selectedTags: [NoteTag]
    
    @State private var tagToEdit: NoteTag?
    @State private var tagToDelete: NoteTag?
    @State private var editedTagName: String = ""
    
    let onSave: ([NoteTag]) -> Void
    
    init(
        selectedTags: [NoteTag],
        onSave: @escaping ([NoteTag]) -> Void
    ) {
        _selectedTags = State(initialValue: selectedTags)
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ColorConstants.appBackground
                    .ignoresSafeArea()
                
                content
            }
            .navigationTitle(String(localized: "notes.tags.title"))
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: Text("notes.tags.search.placeholder")
            )
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Text("common.cancel")
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        onSave(selectedTags)
                        dismiss()
                    } label: {
                        Text("common.done")
                            .font(FontConstants.button)
                    }
                }
            }
            .alert(
                String(localized: "common.error"),
                isPresented: Binding(
                    get: {
                        viewModel.errorMessage != nil
                    },
                    set: { newValue in
                        if !newValue {
                            viewModel.clearError()
                        }
                    }
                )
            ) {
                Button(String(localized: "common.ok")) {
                    viewModel.clearError()
                }
            } message: {
                Text(viewModel.errorMessage ?? String(localized: "common.unknownError"))
            }
            .task {
                viewModel.loadTags(context: modelContext)
            }
            .alert(
                String(localized: "notes.tags.edit.title"),
                isPresented: Binding(
                    get: {
                        tagToEdit != nil
                    },
                    set: { newValue in
                        if !newValue {
                            tagToEdit = nil
                            editedTagName = ""
                        }
                    }
                )
            ) {
                TextField(String(localized: "notes.tags.edit.placeholder"), text: $editedTagName)

                Button(String(localized: "common.cancel"), role: .cancel) {
                    tagToEdit = nil
                    editedTagName = ""
                }

                Button(String(localized: "common.save")) {
                    if let tagToEdit {
                        viewModel.updateTag(tagToEdit, newName: editedTagName, context: modelContext)
                    }

                    tagToEdit = nil
                    editedTagName = ""
                }
            } message: {
                Text("notes.tags.edit.message")
            }
            .confirmationDialog(
                String(localized: "notes.tags.delete.title"),
                isPresented: Binding(
                    get: {
                        tagToDelete != nil
                    },
                    set: { newValue in
                        if !newValue {
                            tagToDelete = nil
                        }
                    }
                ),
                titleVisibility: .visible
            ) {
                Button(String(localized: "notes.tags.delete.confirm"), role: .destructive) {
                    if let tagToDelete {
                        selectedTags.removeAll { $0.id == tagToDelete.id }
                        viewModel.deleteTag(tagToDelete, context: modelContext)
                        self.tagToDelete = nil
                    }
                }

                Button(String(localized: "common.cancel"), role: .cancel) {
                    tagToDelete = nil
                }
            } message: {
                Text("notes.tags.delete.message")
            }
        }
    }
    
    private var content: some View {
        List {
            if !selectedTags.isEmpty {
                Section {
                    selectedTagsSection
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } header: {
                    Text("notes.tags.selected")
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.secondaryText)
                }
            }
            
            if viewModel.canCreateTag {
                Section {
                    Button {
                        if let tag = viewModel.createTag(context: modelContext) {
                            toggleSelection(tag)
                            viewModel.searchText = ""
                        }
                    } label: {
                        Label {
                            Text(String(format: String(localized: "notes.tags.create"), viewModel.normalizedSearchText))
                                .font(FontConstants.bodyMedium)
                                .foregroundStyle(ColorConstants.primaryText)
                        } icon: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(ColorConstants.accent)
                        }
                    }
                    .listRowBackground(ColorConstants.cardBackground)
                }
            }
            
            Section {
                if viewModel.filteredTags.isEmpty {
                    emptyTagsView
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.filteredTags) { tag in
                        tagRow(tag)
                            .listRowBackground(ColorConstants.cardBackground)
                    }
                }
            } header: {
                Text("notes.tags.available")
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.secondaryText)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
    
    private var selectedTagsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(selectedTags) { tag in
                    Button {
                        toggleSelection(tag)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "tag.fill")
                                .font(.system(size: 12, weight: .semibold))
                            
                            Text("#\(tag.name)")
                                .font(FontConstants.subheadline)
                            
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundStyle(ColorConstants.accent)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(ColorConstants.softAccent)
                        .clipShape(Capsule())
                        .overlay {
                            Capsule()
                                .stroke(ColorConstants.accent.opacity(0.18), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    private func tagRow(_ tag: NoteTag) -> some View {
        Button {
            toggleSelection(tag)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(ColorConstants.softAccent)
                        .frame(width: 34, height: 34)
                    
                    Image(systemName: "tag.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ColorConstants.accent)
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    Text("#\(tag.name)")
                        .font(FontConstants.bodyMedium)
                        .foregroundStyle(ColorConstants.primaryText)
                    
                    Text("notes.tags.row.subtitle")
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.tertiaryText)
                }
                
                Spacer()
                
                if isSelected(tag) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(ColorConstants.accent)
                }
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                tagToEdit = tag
                editedTagName = tag.name
            } label: {
                Label(String(localized: "notes.tags.action.edit"), systemImage: "pencil")
            }
            
            Button(role: .destructive) {
                tagToDelete = tag
            } label: {
                Label(String(localized: "notes.tags.action.delete"), systemImage: "trash")
            }
        }
    }
    
    private var emptyTagsView: some View {
        ContentUnavailableView {
            Label(
                String(localized: "notes.tags.empty.title"),
                systemImage: "tag"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text("notes.tags.empty.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
    }
    
    private func isSelected(_ tag: NoteTag) -> Bool {
        selectedTags.contains { $0.id == tag.id }
    }
    
    private func toggleSelection(_ tag: NoteTag) {
        if let index = selectedTags.firstIndex(where: { $0.id == tag.id }) {
            selectedTags.remove(at: index)
        } else {
            selectedTags.append(tag)
        }
    }
}

#Preview {
    TagPickerView(selectedTags: []) { _ in }
        .modelContainer(for: [
            Note.self,
            NoteTag.self
        ], inMemory: true)
}
