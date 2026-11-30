//
//  FolderEditorView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct FolderEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: FolderEditorViewModel
    @FocusState private var isTitleFocused: Bool

    let onSave: (FolderDraft) -> Bool

    init(
        folder: Folder? = nil,
        onSave: @escaping (FolderDraft) -> Bool
    ) {
        _viewModel = StateObject(wrappedValue: FolderEditorViewModel(folder: folder))
        self.onSave = onSave
    }

    @State private var isShowingSaveError = false

    private func save() {
        if onSave(viewModel.buildFolder()) {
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
                        iconPickerSection
                        colorPickerSection
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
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
                    .accessibilityIdentifier("folder.editor.save")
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
            .onAppear {
                isTitleFocused = true
            }
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("folders.editor.title.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            TextField(String(localized: "folders.editor.title.placeholder"), text: $viewModel.title)
                .font(FontConstants.title3)
                .foregroundStyle(ColorConstants.primaryText)
                .accessibilityIdentifier("folder.editor.title")
                .focused($isTitleFocused)
                .submitLabel(.done)
                .onSubmit {
                    if viewModel.canSave {
                        save()
                    }
                }
                .padding(16)
                .background(ColorConstants.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(ColorConstants.border, lineWidth: 1)
                }
        }
    }

    private var iconPickerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("folders.editor.icon.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 52), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(FolderIcon.allCases) { icon in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            viewModel.selectedIcon = icon
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    viewModel.selectedIcon == icon
                                    ? ColorConstants.softAccent
                                    : ColorConstants.cardBackground
                                )
                                .frame(width: 52, height: 52)

                            Image(systemName: icon.systemName)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(
                                    viewModel.selectedIcon == icon
                                    ? ColorConstants.accent
                                    : ColorConstants.secondaryText
                                )
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(
                                    viewModel.selectedIcon == icon
                                    ? ColorConstants.accent
                                    : ColorConstants.border,
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
            .background(ColorConstants.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(ColorConstants.border, lineWidth: 1)
            }
        }
    }
    
    private var colorPickerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("folders.editor.color.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 44), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(FolderColor.allCases) { folderColor in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            viewModel.selectedColor = folderColor
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(folderColor.color.opacity(0.18))
                                .frame(width: 44, height: 44)

                            Circle()
                                .fill(folderColor.color)
                                .frame(width: 24, height: 24)

                            if viewModel.selectedColor == folderColor {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }
                        .overlay {
                            Circle()
                                .stroke(
                                    viewModel.selectedColor == folderColor
                                    ? folderColor.color
                                    : ColorConstants.border,
                                    lineWidth: 1.5
                                )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
            .background(ColorConstants.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(ColorConstants.border, lineWidth: 1)
            }
        }
    }
}
