//
//  TaskEditorView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct TaskEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: TaskEditorViewModel
    @FocusState private var focusedField: TaskEditorField?

    let onSave: (TaskItem) -> Bool

    init(
        task: TaskItem? = nil,
        maximumDueDate: Date? = nil,
        onSave: @escaping (TaskItem) -> Bool
    ) {
        _viewModel = StateObject(
            wrappedValue: TaskEditorViewModel(
                task: task,
                maximumDueDate: maximumDueDate
            )
        )
        self.onSave = onSave
    }

    @State private var isShowingSaveError = false

    private func save() {
        if onSave(viewModel.buildTask()) {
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
                        detailsField
                        prioritySection
                        dueDateSection
                        reminderSection
                        completedSection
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
                        focusedField = nil
                        dismiss()
                    } label: {
                        Text("common.cancel")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        focusedField = nil
                        save()
                    } label: {
                        Text("common.save")
                            .font(FontConstants.button)
                    }
                    .accessibilityIdentifier("task.editor.save")
                    .disabled(!viewModel.canSave)
                }

                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button {
                        focusedField = nil
                    } label: {
                        Text("common.done")
                            .font(FontConstants.button)
                    }
                }
            }
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("tasks.editor.title.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            TextField(String(localized: "tasks.editor.title.placeholder"), text: $viewModel.title)
                .font(FontConstants.title3)
                .foregroundStyle(ColorConstants.primaryText)
                .accessibilityIdentifier("task.editor.title")
                .focused($focusedField, equals: .title)
                .submitLabel(.next)
                .onSubmit {
                    focusedField = .details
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

    private var detailsField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("tasks.editor.details.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            TextEditor(text: $viewModel.details)
                .font(FontConstants.body)
                .foregroundStyle(ColorConstants.primaryText)
                .focused($focusedField, equals: .details)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 150)
                .padding(12)
                .background(ColorConstants.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(ColorConstants.border, lineWidth: 1)
                }
                .overlay(alignment: .topLeading) {
                    if viewModel.details.isEmpty {
                        Text("tasks.editor.details.placeholder")
                            .font(FontConstants.body)
                            .foregroundStyle(ColorConstants.tertiaryText)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 20)
                            .allowsHitTesting(false)
                    }
                }
        }
    }

    private var prioritySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("tasks.editor.priority.label")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            Picker(String(localized: "tasks.editor.priority.label"), selection: $viewModel.priority) {
                ForEach(TaskPriority.allCases) { priority in
                    Label(priority.title, systemImage: priority.icon)
                        .tag(priority)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    private var reminderSection: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $viewModel.hasReminder) {
                Label {
                    Text("tasks.editor.reminder.toggle")
                        .font(FontConstants.body)
                        .foregroundStyle(ColorConstants.primaryText)
                } icon: {
                    Image(systemName: "bell")
                        .foregroundStyle(ColorConstants.accent)
                }
            }
            .padding(.vertical, 14)

            if viewModel.hasReminder {
                Divider()
                    .background(ColorConstants.divider)

                DatePicker(
                    String(localized: "tasks.editor.reminder.label"),
                    selection: $viewModel.reminderDate,
                    in: viewModel.reminderLowerBound...,
                    displayedComponents: [.date, .hourAndMinute]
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

    private var dueDateSection: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $viewModel.hasDueDate) {
                Label {
                    Text("tasks.editor.dueDate.toggle")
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
                    String(localized: "tasks.editor.dueDate.label"),
                    selection: $viewModel.dueDate,
                    in: viewModel.dueDateRange,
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
    
    private var completedSection: some View {
        Toggle(isOn: $viewModel.isCompleted) {
            Label {
                Text("tasks.editor.completed")
                    .font(FontConstants.body)
                    .foregroundStyle(ColorConstants.primaryText)
            } icon: {
                Image(systemName: "checkmark.circle")
                    .foregroundStyle(ColorConstants.success)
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

private enum TaskEditorField {
    case title
    case details
}
