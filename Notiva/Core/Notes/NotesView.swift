//
//  NotesView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI
import SwiftData

struct NotesView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = NotesViewModel()
    @State private var editorDestination: NoteEditorDestination?
    @State private var noteToDelete: Note?
    @State private var selectedDetailNote: Note?
    
    var body: some View {
        ZStack {
            ColorConstants.appBackground
                .ignoresSafeArea()
            
            notesContent
        }
        .navigationTitle(String(localized: "notes.title"))
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: Text("notes.search.placeholder")
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editorDestination = .create
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                }
                .accessibilityLabel(String(localized: "notes.add.accessibility"))
            }
        }
        .navigationDestination(item: $selectedDetailNote) { note in
            NoteDetailView(note: note)
        }
        .sheet(item: $editorDestination) { destination in
            NoteEditorView(note: destination.note) { note in
                viewModel.saveNote(note, context: modelContext)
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
            viewModel.loadNotes(context: modelContext)
        }
        .onAppear {
            viewModel.loadNotes(context: modelContext)
        }
    }
    
    private var notesContent: some View {
        List {
            Section {
                notesHeader
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                
                filterSection
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                
                if !viewModel.tags.isEmpty {
                    tagFilterSection
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                }
                
                if viewModel.filteredNotes.isEmpty {
                    emptyState
                        .padding(.top, 48)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.filteredNotes) { note in
                        NoteCardView(
                            note: note,
                            onPinTapped: {
                                viewModel.togglePinned(note, context: modelContext)
                            },
                            onFavoriteTapped: {
                                viewModel.toggleFavorite(note, context: modelContext)
                            }
                        )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(
                            EdgeInsets(
                                top: 7,
                                leading: 20,
                                bottom: 7,
                                trailing: 20
                            )
                        )
                        .onTapGesture {
                            selectedDetailNote = note
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                viewModel.deleteNote(note, context: modelContext)
                            } label: {
                                Label(String(localized: "notes.action.delete"), systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            Button {
                                viewModel.togglePinned(note, context: modelContext)
                            } label: {
                                Label(
                                    note.isPinned ? String(localized: "notes.action.unpin") : String(localized: "notes.action.pin"),
                                    systemImage: note.isPinned ? "pin.slash" : "pin"
                                )
                            }
                            .tint(ColorConstants.accent)
                            
                            Button {
                                viewModel.toggleFavorite(note, context: modelContext)
                            } label: {
                                Label(
                                    note.isFavorite ? String(localized: "notes.action.unfavorite") : String(localized: "notes.action.favorite"),
                                    systemImage: note.isFavorite ? "star.slash" : "star"
                                )
                            }
                            .tint(ColorConstants.note)
                        }
                        .confirmationDialog(
                            String(localized: "notes.delete.dialog.title"),
                            isPresented: Binding(
                                get: {
                                    noteToDelete != nil
                                },
                                set: { newValue in
                                    if !newValue {
                                        noteToDelete = nil
                                    }
                                }
                            ),
                            titleVisibility: .visible
                        ) {
                            Button(String(localized: "notes.delete.dialog.confirm"), role: .destructive) {
                                if let noteToDelete {
                                    viewModel.deleteNote(noteToDelete, context: modelContext)
                                    self.noteToDelete = nil
                                }
                            }
                            
                            Button(String(localized: "common.cancel"), role: .cancel) {
                                noteToDelete = nil
                            }
                        } message: {
                            Text("notes.delete.dialog.message")
                        }
                        .contextMenu {
                            Button {
                                editorDestination = .edit(note)
                            } label: {
                                Label(String(localized: "notes.action.edit"), systemImage: "pencil")
                            }
                            
                            Button {
                                viewModel.togglePinned(note, context: modelContext)
                            } label: {
                                Label(
                                    note.isPinned ? String(localized: "notes.action.unpin") : String(localized: "notes.action.pin"),
                                    systemImage: note.isPinned ? "pin.slash" : "pin"
                                )
                            }
                            
                            Button {
                                viewModel.toggleFavorite(note, context: modelContext)
                            } label: {
                                Label(
                                    note.isFavorite ? String(localized: "notes.action.unfavorite") : String(localized: "notes.action.favorite"),
                                    systemImage: note.isFavorite ? "star.slash" : "star"
                                )
                            }
                            
                            Button(role: .destructive) {
                                noteToDelete = note
                            } label: {
                                Label(String(localized: "notes.action.delete"), systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(ColorConstants.appBackground)
    }
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(NoteFilter.allCases) { filter in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            viewModel.selectedFilter = filter
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: filter.icon)
                                .font(.system(size: 13, weight: .semibold))
                            
                            Text(filter.title)
                                .font(FontConstants.subheadline)
                        }
                        .foregroundStyle(
                            viewModel.selectedFilter == filter
                            ? Color.white
                            : ColorConstants.secondaryText
                        )
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            Capsule()
                                .fill(
                                    viewModel.selectedFilter == filter
                                    ? ColorConstants.accent
                                    : ColorConstants.cardBackground
                                )
                        )
                        .overlay {
                            Capsule()
                                .stroke(
                                    viewModel.selectedFilter == filter
                                    ? ColorConstants.accent
                                    : ColorConstants.border,
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private var tagFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                        viewModel.selectedTag = nil
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "tag")
                            .font(.system(size: 13, weight: .semibold))
                        
                        Text("notes.filter.tags.all")
                            .font(FontConstants.subheadline)
                    }
                    .foregroundStyle(
                        viewModel.selectedTag == nil
                        ? Color.white
                        : ColorConstants.secondaryText
                    )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(
                        Capsule()
                            .fill(
                                viewModel.selectedTag == nil
                                ? ColorConstants.accent
                                : ColorConstants.cardBackground
                            )
                    )
                    .overlay {
                        Capsule()
                            .stroke(
                                viewModel.selectedTag == nil
                                ? ColorConstants.accent
                                : ColorConstants.border,
                                lineWidth: 1
                            )
                    }
                }
                .buttonStyle(.plain)
                
                ForEach(viewModel.tags) { tag in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            viewModel.selectedTag = tag
                        }
                    } label: {
                        Text("#\(tag.name)")
                            .font(FontConstants.subheadline)
                            .foregroundStyle(
                                viewModel.selectedTag?.id == tag.id
                                ? Color.white
                                : ColorConstants.secondaryText
                            )
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                Capsule()
                                    .fill(
                                        viewModel.selectedTag?.id == tag.id
                                        ? ColorConstants.accent
                                        : ColorConstants.cardBackground
                                    )
                            )
                            .overlay {
                                Capsule()
                                    .stroke(
                                        viewModel.selectedTag?.id == tag.id
                                        ? ColorConstants.accent
                                        : ColorConstants.border,
                                        lineWidth: 1
                                    )
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private var notesHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("notes.header.title")
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)
            
            Text("notes.header.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }
    
    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                viewModel.emptyTitleKey,
                systemImage: "note.text"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text(viewModel.emptyDescriptionKey)
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        } actions: {
            Button {
                editorDestination = .create
            } label: {
                Text("notes.empty.action")
                    .font(FontConstants.button)
            }
            .buttonStyle(.borderedProminent)
            .tint(ColorConstants.accent)
        }
        .frame(maxWidth: .infinity)
    }
}

private enum NoteEditorDestination: Identifiable {
    case create
    case edit(Note)
    
    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let note):
            return note.id.uuidString
        }
    }
    
    var note: Note? {
        switch self {
        case .create:
            return nil
        case .edit(let note):
            return note
        }
    }
}

#Preview {
    NotesView()
        .modelContainer(for: Note.self, inMemory: true)
}
