//
//  TaskListDetailView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI
import SwiftData

struct TaskListDetailView: View {
    @Environment(\.modelContext) private var modelContext

    let taskList: TaskList

    @StateObject private var viewModel = TaskListDetailViewModel()
    @State private var editorDestination: TaskEditorDestination?
    @State private var taskToDelete: TaskItem?
    
    @State private var isCompletedSectionExpanded = true

    private var activeTasks: [TaskItem] {
        viewModel.filteredTasks.filter { !$0.isCompleted }
    }

    private var completedTasks: [TaskItem] {
        viewModel.filteredTasks.filter { $0.isCompleted }
    }

    var body: some View {
        ZStack {
            ColorConstants.appBackground
                .ignoresSafeArea()

            content
        }
        .navigationTitle(taskList.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: Text("tasks.search.placeholder")
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editorDestination = .create
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                }
                .accessibilityLabel(String(localized: "tasks.add.accessibility"))
            }
        }
        .sheet(item: $editorDestination) { destination in
            TaskEditorView(
                task: destination.task,
                maximumDueDate: taskList.dueDate
            ) { task in
                viewModel.saveTask(task, in: taskList, context: modelContext)
            }
        }
        .confirmationDialog(
            String(localized: "tasks.delete.dialog.title"),
            isPresented: Binding(
                get: {
                    taskToDelete != nil
                },
                set: { newValue in
                    if !newValue {
                        taskToDelete = nil
                    }
                }
            ),
            titleVisibility: .visible
        ) {
            Button(String(localized: "tasks.delete.dialog.confirm"), role: .destructive) {
                if let taskToDelete {
                    viewModel.deleteTask(taskToDelete, in: taskList, context: modelContext)
                    self.taskToDelete = nil
                }
            }

            Button(String(localized: "common.cancel"), role: .cancel) {
                taskToDelete = nil
            }
        } message: {
            Text("tasks.delete.dialog.message")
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
            viewModel.loadTasks(for: taskList, context: modelContext)
        }
    }

    private var content: some View {
        List {
            Section {
                header
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                if viewModel.filteredTasks.isEmpty {
                    emptyState
                        .padding(.top, 48)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    activeTasksSection

                    if !completedTasks.isEmpty {
                        completedTasksSection
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(ColorConstants.appBackground)
    }

    private var activeTasksSection: some View {
        ForEach(activeTasks) { task in
            taskRow(task)
                .moveDisabled(!viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .onMove { indexSet, newOffset in
            viewModel.moveTasks(
                from: indexSet,
                to: newOffset,
                in: taskList,
                context: modelContext
            )
        }
    }

    private var completedTasksSection: some View {
        Section {
            if isCompletedSectionExpanded {
                ForEach(completedTasks) { task in
                    taskRow(task)
                }
            }
        } header: {
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                    isCompletedSectionExpanded.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isCompletedSectionExpanded ? "chevron.down" : "chevron.right")
                        .font(.system(size: 12, weight: .semibold))

                    Text(String(localized: "tasks.detail.completed"))
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.secondaryText)

                    Text("\(completedTasks.count)")
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.tertiaryText)

                    Spacer()
                }
                .padding(.vertical, 6)
            }
            .buttonStyle(.plain)
        }
    }

    private func taskRow(_ task: TaskItem) -> some View {
        TaskCardView(
            task: task,
            onToggleCompleted: {
                viewModel.toggleCompleted(task, in: taskList, context: modelContext)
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
            editorDestination = .edit(task)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                taskToDelete = task
            } label: {
                Label(String(localized: "tasks.action.delete"), systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            Button {
                viewModel.toggleCompleted(task, in: taskList, context: modelContext)
            } label: {
                Label(
                    task.isCompleted ? String(localized: "tasks.action.markIncomplete") : String(localized: "tasks.action.markComplete"),
                    systemImage: task.isCompleted ? "circle" : "checkmark.circle"
                )
            }
            .tint(ColorConstants.success)

            Button {
                viewModel.updatePriority(task, priority: .high, in: taskList, context: modelContext)
            } label: {
                Label(String(localized: "tasks.priority.high"), systemImage: TaskPriority.high.icon)
            }
            .tint(ColorConstants.danger)

            Button {
                viewModel.updatePriority(task, priority: .medium, in: taskList, context: modelContext)
            } label: {
                Label(String(localized: "tasks.priority.medium"), systemImage: TaskPriority.medium.icon)
            }
            .tint(ColorConstants.warning)

            Button {
                viewModel.updatePriority(task, priority: .low, in: taskList, context: modelContext)
            } label: {
                Label(String(localized: "tasks.priority.low"), systemImage: TaskPriority.low.icon)
            }
            .tint(ColorConstants.success)
        }
        .contextMenu {
            Button {
                editorDestination = .edit(task)
            } label: {
                Label(String(localized: "tasks.action.edit"), systemImage: "pencil")
            }

            Button {
                viewModel.toggleCompleted(task, in: taskList, context: modelContext)
            } label: {
                Label(
                    task.isCompleted ? String(localized: "tasks.action.markIncomplete") : String(localized: "tasks.action.markComplete"),
                    systemImage: task.isCompleted ? "circle" : "checkmark.circle"
                )
            }

            Button(role: .destructive) {
                taskToDelete = task
            } label: {
                Label(String(localized: "tasks.action.delete"), systemImage: "trash")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("tasks.detail.header.title")
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)

            HStack(spacing: 12) {
                statCard(
                    title: String(localized: "tasks.detail.total"),
                    value: "\(viewModel.tasks.count)",
                    icon: "checklist"
                )

                statCard(
                    title: String(localized: "tasks.detail.completed"),
                    value: "\(completedCount)",
                    icon: "checkmark.circle.fill"
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(ColorConstants.softAccent)
                    .frame(width: 34, height: 34)

                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ColorConstants.accent)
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

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                viewModel.hasTasks ? String(localized: "tasks.search.empty.title") : String(localized: "tasks.empty.title"),
                systemImage: "checklist"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text(viewModel.hasTasks ? "tasks.search.empty.description" : "tasks.empty.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        } actions: {
            Button {
                editorDestination = .create
            } label: {
                Text("tasks.empty.action")
                    .font(FontConstants.button)
            }
            .buttonStyle(.borderedProminent)
            .tint(ColorConstants.accent)
        }
        .frame(maxWidth: .infinity)
    }

    private var completedCount: Int {
        viewModel.tasks.filter { $0.isCompleted }.count
    }
}

private enum TaskEditorDestination: Identifiable {
    case create
    case edit(TaskItem)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let task):
            return task.id.uuidString
        }
    }

    var task: TaskItem? {
        switch self {
        case .create:
            return nil
        case .edit(let task):
            return task
        }
    }
}

#Preview {
    NavigationStack {
        TaskListDetailView(
            taskList: TaskList(
                title: "Market Listem",
                tasks: [
                    TaskItem(title: "Süt al", isCompleted: true),
                    TaskItem(title: "Kahve al")
                ]
            )
        )
    }
    .modelContainer(for: [
        Note.self,
        NoteTag.self,
        TaskList.self,
        TaskItem.self
    ], inMemory: true)
}
