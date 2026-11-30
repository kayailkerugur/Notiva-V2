//
//  NoteEditorView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI

struct NoteEditorView: View {
    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel: NoteEditorViewModel
    @FocusState private var isTitleFocused: Bool

    @State private var isShowingTagPicker = false
    @State private var isShowingFolderPicker = false

    let onSave: (NoteDraft) -> Bool

    init(
        note: Note? = nil,
        onSave: @escaping (NoteDraft) -> Bool
    ) {
        _viewModel = StateObject(wrappedValue: NoteEditorViewModel(note: note))
        self.onSave = onSave
    }

    @State private var isShowingSaveError = false

    private func save() {
        if onSave(viewModel.buildNote()) {
            dismiss()
        } else {
            isShowingSaveError = true
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ColorConstants.appBackground
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        titleField
                        tagsSection
                        folderSection
                        optionsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle(viewModel.navigationTitleKey)
            .navigationBarTitleDisplayMode(.inline)
            .alert(String(localized: "common.error"), isPresented: $isShowingSaveError) {
                Button(String(localized: "common.ok"), role: .cancel) {}
            } message: {
                Text("common.saveFailed")
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isTitleFocused = false
                        dismiss()
                    } label: {
                        Text("common.cancel")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isTitleFocused = false
                        save()
                    } label: {
                        Text("common.save")
                            .font(FontConstants.button)
                    }
                    .accessibilityIdentifier("note.editor.save")
                    .disabled(!viewModel.canSave)
                }

                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button {
                        isTitleFocused = false
                    } label: {
                        Text("common.done")
                            .font(FontConstants.button)
                    }
                }
            }
            .sheet(isPresented: $isShowingTagPicker) {
                TagPickerView(selectedTags: viewModel.selectedTags) { tags in
                    viewModel.selectedTags = tags
                }
            }
            .sheet(isPresented: $isShowingFolderPicker) {
                FolderPickerView(selectedFolder: viewModel.selectedFolder) { folder in
                    viewModel.selectedFolder = folder
                }
            }
            .onAppear {
                isTitleFocused = viewModel.editingNote == nil
            }
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("notes.editor.title.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            TextField(String(localized: "notes.editor.title.placeholder"), text: $viewModel.title)
                .font(FontConstants.title3)
                .foregroundStyle(ColorConstants.primaryText)
                .accessibilityIdentifier("note.editor.title")
                .focused($isTitleFocused)
                .submitLabel(.done)
                .padding(16)
                .background(ColorConstants.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(ColorConstants.border, lineWidth: 1)
                }
        }
    }

    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("notes.editor.tags.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            Button {
                isShowingTagPicker = true
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(ColorConstants.softAccent)
                            .frame(width: 36, height: 36)

                        Image(systemName: "tag")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(ColorConstants.accent)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(tagsTitle)
                            .font(FontConstants.bodyMedium)
                            .foregroundStyle(ColorConstants.primaryText)
                            .lineLimit(1)

                        Text("notes.editor.tags.helper")
                            .font(FontConstants.caption)
                            .foregroundStyle(ColorConstants.tertiaryText)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(ColorConstants.tertiaryText)
                }
                .padding(16)
                .background(ColorConstants.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(ColorConstants.border, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)

            if !viewModel.selectedTags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.selectedTags) { tag in
                            Text("#\(tag.name)")
                                .font(FontConstants.caption)
                                .foregroundStyle(ColorConstants.accent)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(ColorConstants.softAccent)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    private var folderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("notes.editor.folder.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            Button {
                isShowingFolderPicker = true
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(folderColor.opacity(0.14))
                            .frame(width: 36, height: 36)

                        Image(systemName: folderIconName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(folderColor)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(folderTitle)
                            .font(FontConstants.bodyMedium)
                            .foregroundStyle(ColorConstants.primaryText)
                            .lineLimit(1)

                        Text("notes.editor.folder.helper")
                            .font(FontConstants.caption)
                            .foregroundStyle(ColorConstants.tertiaryText)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(ColorConstants.tertiaryText)
                }
                .padding(16)
                .background(ColorConstants.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(ColorConstants.border, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("note.editor.folder")
        }
    }

    private var optionsSection: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $viewModel.isPinned) {
                Label {
                    Text("notes.editor.pin")
                        .font(FontConstants.body)
                        .foregroundStyle(ColorConstants.primaryText)
                } icon: {
                    Image(systemName: "pin")
                        .foregroundStyle(ColorConstants.accent)
                }
            }
            .padding(.vertical, 14)

            Divider()
                .background(ColorConstants.divider)

            Toggle(isOn: $viewModel.isFavorite) {
                Label {
                    Text("notes.editor.favorite")
                        .font(FontConstants.body)
                        .foregroundStyle(ColorConstants.primaryText)
                } icon: {
                    Image(systemName: "star")
                        .foregroundStyle(ColorConstants.note)
                }
            }
            .padding(.vertical, 14)
        }
        .padding(.horizontal, 16)
        .background(ColorConstants.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(ColorConstants.border, lineWidth: 1)
        }
    }

    private var tagsTitle: String {
        if viewModel.selectedTags.isEmpty {
            return String(localized: "notes.editor.tags.empty")
        }

        return String(
            format: String(localized: "notes.editor.tags.count"),
            viewModel.selectedTags.count
        )
    }

    private var folderTitle: String {
        viewModel.selectedFolder?.title ?? String(localized: "folders.picker.noFolder")
    }

    private var folderIconName: String {
        guard let selectedFolder = viewModel.selectedFolder else {
            return "tray"
        }

        return FolderIcon.systemName(for: selectedFolder.iconName)
    }

    private var folderColor: Color {
        guard let selectedFolder = viewModel.selectedFolder else {
            return ColorConstants.secondaryText
        }

        return FolderColor.color(for: selectedFolder.colorName)
    }
}
