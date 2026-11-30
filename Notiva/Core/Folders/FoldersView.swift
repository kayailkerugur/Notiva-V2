//
//  FoldersView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI
import SwiftData

struct FoldersView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = FoldersViewModel()
    @State private var editorDestination: FolderEditorDestination?
    @State private var folderToDelete: Folder?
    @State private var selectedFolder: Folder?

    var body: some View {
        ZStack {
            ColorConstants.appBackground
                .ignoresSafeArea()

            content
        }
        .navigationTitle(String(localized: "folders.title"))
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: Text("folders.search.placeholder")
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editorDestination = .create
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                }
                .accessibilityLabel(String(localized: "folders.add.accessibility"))
            }
        }
        .navigationDestination(item: $selectedFolder) { folder in
            FolderDetailView(folder: folder)
        }
        .sheet(item: $editorDestination) { destination in
            FolderEditorView(folder: destination.folder) { folder in
                viewModel.saveFolder(folder, context: modelContext)
            }
        }
        .confirmationDialog(
            String(localized: "folders.delete.dialog.title"),
            isPresented: Binding(
                get: {
                    folderToDelete != nil
                },
                set: { newValue in
                    if !newValue {
                        folderToDelete = nil
                    }
                }
            ),
            titleVisibility: .visible
        ) {
            Button(String(localized: "folders.delete.dialog.confirm"), role: .destructive) {
                if let folderToDelete {
                    viewModel.deleteFolder(folderToDelete, context: modelContext)
                    self.folderToDelete = nil
                }
            }

            Button(String(localized: "common.cancel"), role: .cancel) {
                folderToDelete = nil
            }
        } message: {
            Text("folders.delete.dialog.message")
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
            viewModel.loadFolders(context: modelContext)
        }
        .onAppear {
            viewModel.loadFolders(context: modelContext)
        }
    }

    private var content: some View {
        List {
            Section {
                header
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                if viewModel.filteredFolders.isEmpty {
                    emptyState
                        .padding(.top, 48)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.filteredFolders) { folder in
                        FolderCardView(folder: folder)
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
                                selectedFolder = folder
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    folderToDelete = folder
                                } label: {
                                    Label(String(localized: "folders.action.delete"), systemImage: "trash")
                                }
                            }
                            .contextMenu {
                                Button {
                                    editorDestination = .edit(folder)
                                } label: {
                                    Label(String(localized: "folders.action.edit"), systemImage: "pencil")
                                }

                                Button(role: .destructive) {
                                    folderToDelete = folder
                                } label: {
                                    Label(String(localized: "folders.action.delete"), systemImage: "trash")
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("folders.header.title")
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)

            Text("folders.header.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                viewModel.hasFolders ? String(localized: "folders.search.empty.title") : String(localized: "folders.empty.title"),
                systemImage: "folder"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text(viewModel.hasFolders ? "folders.search.empty.description" : "folders.empty.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        } actions: {
            Button {
                editorDestination = .create
            } label: {
                Text("folders.empty.action")
                    .font(FontConstants.button)
            }
            .buttonStyle(.borderedProminent)
            .tint(ColorConstants.accent)
        }
        .frame(maxWidth: .infinity)
    }
}

private enum FolderEditorDestination: Identifiable {
    case create
    case edit(Folder)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let folder):
            return folder.id.uuidString
        }
    }

    var folder: Folder? {
        switch self {
        case .create:
            return nil
        case .edit(let folder):
            return folder
        }
    }
}

#Preview {
    NavigationStack {
        FoldersView()
    }
    .modelContainer(for: [
        Folder.self,
        Note.self,
        NoteTag.self,
        TaskList.self,
        TaskItem.self
    ], inMemory: true)
}
