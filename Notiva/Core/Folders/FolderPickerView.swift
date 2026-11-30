//
//  FolderPickerView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI
import SwiftData

struct FolderPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @StateObject private var viewModel = FolderPickerViewModel()
    @State private var selectedFolder: Folder?

    let onSave: (Folder?) -> Void

    init(
        selectedFolder: Folder?,
        onSave: @escaping (Folder?) -> Void
    ) {
        _selectedFolder = State(initialValue: selectedFolder)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ColorConstants.appBackground
                    .ignoresSafeArea()

                content
            }
            .navigationTitle(String(localized: "folders.picker.title"))
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: Text("folders.picker.search.placeholder")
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
                        onSave(selectedFolder)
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
                viewModel.loadFolders(context: modelContext)
            }
        }
    }

    private var content: some View {
        List {
            Section {
                noFolderRow
                    .listRowBackground(ColorConstants.cardBackground)

                if viewModel.filteredFolders.isEmpty {
                    emptyState
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.filteredFolders) { folder in
                        folderRow(folder)
                            .listRowBackground(ColorConstants.cardBackground)
                    }
                }
            } header: {
                Text("folders.picker.section.title")
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.secondaryText)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private var noFolderRow: some View {
        Button {
            selectedFolder = nil
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(ColorConstants.secondaryBackground)
                        .frame(width: 34, height: 34)

                    Image(systemName: "tray")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ColorConstants.secondaryText)
                }

                Text("folders.picker.noFolder")
                    .font(FontConstants.body)
                    .foregroundStyle(ColorConstants.primaryText)

                Spacer()

                if selectedFolder == nil {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(ColorConstants.accent)
                }
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func folderRow(_ folder: Folder) -> some View {
        let folderColor = FolderColor.color(for: folder.colorName)
        return Button {
            selectedFolder = folder
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(folderColor.opacity(0.14))
                        .frame(width: 34, height: 34)

                    Image(systemName: FolderIcon.systemName(for: folder.iconName))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(folderColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(folder.title)
                        .font(FontConstants.bodyMedium)
                        .foregroundStyle(ColorConstants.primaryText)

                    Text(String(format: String(localized: "folders.picker.item.count"), folder.notes.count, folder.taskLists.count))
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.tertiaryText)
                }

                Spacer()

                if selectedFolder?.id == folder.id {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(ColorConstants.accent)
                }
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("folder.picker.\(folder.title)")
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                String(localized: "folders.picker.empty.title"),
                systemImage: "folder"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text("folders.picker.empty.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    FolderPickerView(selectedFolder: nil) { _ in }
        .modelContainer(for: [
            Folder.self,
            Note.self,
            NoteTag.self,
            TaskList.self,
            TaskItem.self
        ], inMemory: true)
}
