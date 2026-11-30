//
//  TaskListEditorView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct TaskListEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: TaskListEditorViewModel
    @FocusState private var isTitleFocused: Bool

    let onSave: (TaskListDraft) -> Bool
    
    @State private var isShowingFolderPicker = false

    init(
        taskList: TaskList? = nil,
        onSave: @escaping (TaskListDraft) -> Bool
    ) {
        _viewModel = StateObject(wrappedValue: TaskListEditorViewModel(taskList: taskList))
        self.onSave = onSave
    }

    @State private var isShowingSaveError = false

    private func save() {
        if onSave(viewModel.buildTaskList()) {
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
                        dueDateSection
                        folderSection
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
            .sheet(isPresented: $isShowingFolderPicker) {
                FolderPickerView(selectedFolder: viewModel.selectedFolder) { folder in
                    viewModel.selectedFolder = folder
                }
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
                    .accessibilityIdentifier("tasklist.editor.save")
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
    
    private var iconPickerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("tasks.lists.editor.icon.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 52), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(TaskListIcon.allCases) { icon in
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
    
    private var folderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("tasks.lists.editor.folder.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            Button {
                isShowingFolderPicker = true
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(ColorConstants.softAccent)
                            .frame(width: 36, height: 36)

                        Image(systemName: folderIconName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(ColorConstants.accent)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(folderTitle)
                            .font(FontConstants.bodyMedium)
                            .foregroundStyle(ColorConstants.primaryText)

                        Text("tasks.lists.editor.folder.helper")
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
            .accessibilityIdentifier("tasklist.editor.folder")
        }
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

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("tasks.lists.editor.title.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            TextField(String(localized: "tasks.lists.editor.title.placeholder"), text: $viewModel.title)
                .font(FontConstants.title3)
                .foregroundStyle(ColorConstants.primaryText)
                .accessibilityIdentifier("tasklist.editor.title")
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
    
    private var dueDateSection: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $viewModel.hasDueDate) {
                Label {
                    Text("tasks.lists.editor.dueDate.toggle")
                        .font(FontConstants.body)
                        .foregroundStyle(ColorConstants.primaryText)
                } icon: {
                    Image(systemName: "calendar")
                        .foregroundStyle(ColorConstants.accent)
                }
            }
            .padding(.vertical, 14)

            if viewModel.hasDueDate {
                Divider()
                    .background(ColorConstants.divider)

                DatePicker(
                    String(localized: "tasks.lists.editor.dueDate.label"),
                    selection: $viewModel.dueDate,
                    in: min(Calendar.current.startOfDay(for: Date()), viewModel.dueDate)...,
                    displayedComponents: [.date]
                )
                .font(FontConstants.body)
                .padding(.vertical, 14)
            }
        }
        .padding(.horizontal, 16)
        .background(ColorConstants.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(ColorConstants.border, lineWidth: 1)
        }
    }
}
