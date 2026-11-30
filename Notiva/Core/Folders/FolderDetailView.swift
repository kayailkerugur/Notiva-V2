//
//  FolderDetailView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI
import SwiftData

private enum FolderDetailEditorDestination: Identifiable {
    case createNote
    case createTaskList

    var id: String {
        switch self {
        case .createNote:
            return "createNote"
        case .createTaskList:
            return "createTaskList"
        }
    }
}

struct FolderDetailView: View {
    @Environment(\.modelContext) private var modelContext

    let folder: Folder

    @StateObject private var viewModel = FolderDetailViewModel()
    @State private var selectedNote: Note?
    @State private var selectedTaskList: TaskList?
    
    @State private var editorDestination: FolderDetailEditorDestination?
    
    @State private var createMenuPresented = false
    
    @State private var isNotesSectionExpanded = true
    @State private var isTaskListsSectionExpanded = true

    private var folderColor: Color {
        FolderColor.color(for: folder.colorName)
    }
    
    var body: some View {
        ZStack {
            ColorConstants.appBackground
                .ignoresSafeArea()

            content
        }
        .navigationTitle(folder.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: Text("folders.detail.search.placeholder")
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreateMenu()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                }
                .accessibilityIdentifier("folder.detail.add")
            }
        }
        .confirmationDialog(
            String(localized: "folders.detail.create.title"),
            isPresented: $createMenuPresented
        ) {
            Button(String(localized: "folders.detail.create.note")) {
                editorDestination = .createNote
            }

            Button(String(localized: "folders.detail.create.taskList")) {
                editorDestination = .createTaskList
            }

            Button(String(localized: "common.cancel"), role: .cancel) {}
        }
        .navigationDestination(item: $selectedNote) { note in
            NoteDetailView(note: note)
        }
        .navigationDestination(item: $selectedTaskList) { taskList in
            TaskListDetailView(taskList: taskList)
        }
        .sheet(item: $editorDestination) { destination in
            switch destination {

            case .createNote:
                NoteEditorView(note: nil) { note in
                    var draft = note
                    draft.folder = folder
                    return saveNote(draft)
                }

            case .createTaskList:
                TaskListEditorView(taskList: nil) { list in
                    var draft = list
                    draft.folder = folder
                    return saveTaskList(draft)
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
            viewModel.loadContent(for: folder, context: modelContext)
        }
        .onAppear {
            viewModel.loadContent(for: folder, context: modelContext)
        }
    }
    
    private func showCreateMenu() {
        createMenuPresented = true
    }

    private var content: some View {
        List {
            Section {
                header
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                if viewModel.filteredNotes.isEmpty && viewModel.filteredTaskLists.isEmpty {
                    emptyState
                        .padding(.top, 48)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    if !viewModel.filteredNotes.isEmpty {
                        notesSection
                    }

                    if !viewModel.filteredTaskLists.isEmpty {
                        taskListsSection
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(ColorConstants.appBackground)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(folderColor.opacity(0.14))
                        .frame(width: 44, height: 44)

                    Image(systemName: FolderIcon.systemName(for: folder.iconName))
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(folderColor)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(folder.title)
                        .font(FontConstants.title2)
                        .foregroundStyle(ColorConstants.primaryText)

                    Text("folders.detail.subtitle")
                        .font(FontConstants.subheadline)
                        .foregroundStyle(ColorConstants.secondaryText)
                }

                Spacer()
            }

            HStack(spacing: 12) {
                statCard(
                    title: String(localized: "home.stats.notes"),
                    value: "\(viewModel.notes.count)",
                    icon: "note.text",
                    color: ColorConstants.note
                )

                statCard(
                    title: String(localized: "home.stats.taskLists"),
                    value: "\(viewModel.taskLists.count)",
                    icon: "checklist",
                    color: ColorConstants.accent
                )
            }
        }
        .padding(.bottom, 4)
    }

    private func statCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 34, height: 34)

                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(FontConstants.headline)
                    .foregroundStyle(ColorConstants.primaryText)

                Text(title)
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.secondaryText)
            }

            Spacer()
        }
        .padding(14)
        .notivaCard()
    }

    private var notesSection: some View {
        Section {
            if isNotesSectionExpanded {
                ForEach(viewModel.filteredNotes) { note in
                    NoteCardView(
                        note: note,
                        onPinTapped: {
                            let saver = NotesViewModel()
                            saver.togglePinned(note, context: modelContext)
                            viewModel.errorMessage = saver.errorMessage
                        },
                        onFavoriteTapped: {
                            let saver = NotesViewModel()
                            saver.toggleFavorite(note, context: modelContext)
                            viewModel.errorMessage = saver.errorMessage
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
                        selectedNote = note
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            viewModel.removeNoteFromFolder(
                                note,
                                folder: folder,
                                context: modelContext
                            )
                        } label: {
                            Label(
                                String(localized: "folders.detail.action.removeFromFolder"),
                                systemImage: "folder.badge.minus"
                            )
                        }
                    }
                }
            }
        } header: {
            collapsibleSectionHeader(
                title: String(localized: "folders.detail.notes"),
                count: viewModel.filteredNotes.count,
                isExpanded: isNotesSectionExpanded
            ) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                    isNotesSectionExpanded.toggle()
                }
            }
        }
    }

    private var taskListsSection: some View {
        Section {
            if isTaskListsSectionExpanded {
                ForEach(viewModel.filteredTaskLists) { taskList in
                    TaskListCardView(taskList: taskList)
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
                            selectedTaskList = taskList
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                viewModel.removeTaskListFromFolder(
                                    taskList,
                                    folder: folder,
                                    context: modelContext
                                )
                            } label: {
                                Label(
                                    String(localized: "folders.detail.action.removeFromFolder"),
                                    systemImage: "folder.badge.minus"
                                )
                            }
                        }
                }
            }
        } header: {
            collapsibleSectionHeader(
                title: String(localized: "folders.detail.taskLists"),
                count: viewModel.filteredTaskLists.count,
                isExpanded: isTaskListsSectionExpanded
            ) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                    isTaskListsSectionExpanded.toggle()
                }
            }
        }
    }
    
    private func collapsibleSectionHeader(
        title: String,
        count: Int,
        isExpanded: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                    .font(.system(size: 12, weight: .semibold))

                Text(title)
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.secondaryText)

                Text("\(count)")
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)

                Spacer()
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                viewModel.isEmpty ? String(localized: "folders.detail.empty.title") : String(localized: "folders.detail.search.empty.title"),
                systemImage: "folder"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text(viewModel.isEmpty ? "folders.detail.empty.description" : "folders.detail.search.empty.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func saveNote(_ note: NoteDraft) -> Bool {
        let saver = NotesViewModel()
        let saved = saver.saveNote(note, context: modelContext)
        viewModel.loadContent(for: folder, context: modelContext)
        return saved
    }

    private func saveTaskList(_ list: TaskListDraft) -> Bool {
        let saver = TaskListsViewModel()
        let saved = saver.saveTaskList(list, context: modelContext)
        viewModel.loadContent(for: folder, context: modelContext)
        return saved
    }
}

#Preview {
    NavigationStack {
        FolderDetailView(
            folder: Folder(
                title: "School",
                notes: [
                    Note(title: "Exam Notes", content: "Study signal processing.")
                ],
                taskLists: [
                    TaskList(title: "Assignments")
                ]
            )
        )
    }
    .modelContainer(for: [
        Folder.self,
        Note.self,
        NoteTag.self,
        TaskList.self,
        TaskItem.self
    ], inMemory: true)
}
