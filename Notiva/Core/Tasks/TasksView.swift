//
//  TasksView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI
import SwiftData

struct TasksView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = TaskListsViewModel()
    @State private var editorDestination: TaskListEditorDestination?
    @State private var taskListToDelete: TaskList?
    @State private var selectedTaskList: TaskList?

    var body: some View {
        ZStack {
            ColorConstants.appBackground
                .ignoresSafeArea()

            taskListsContent
        }
        .navigationTitle(String(localized: "tasks.title"))
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: Text("tasks.lists.search.placeholder")
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editorDestination = .create
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                }
                .accessibilityLabel(String(localized: "tasks.lists.add.accessibility"))
            }
        }
        .navigationDestination(item: $selectedTaskList) { taskList in
            TaskListDetailView(taskList: taskList)
        }
        .sheet(item: $editorDestination) { destination in
            TaskListEditorView(taskList: destination.taskList) { taskList in
                viewModel.saveTaskList(taskList, context: modelContext)
            }
        }
        .confirmationDialog(
            String(localized: "tasks.lists.delete.dialog.title"),
            isPresented: Binding(
                get: {
                    taskListToDelete != nil
                },
                set: { newValue in
                    if !newValue {
                        taskListToDelete = nil
                    }
                }
            ),
            titleVisibility: .visible
        ) {
            Button(String(localized: "tasks.lists.delete.dialog.confirm"), role: .destructive) {
                if let taskListToDelete {
                    viewModel.deleteTaskList(taskListToDelete, context: modelContext)
                    self.taskListToDelete = nil
                }
            }

            Button(String(localized: "common.cancel"), role: .cancel) {
                taskListToDelete = nil
            }
        } message: {
            Text("tasks.lists.delete.dialog.message")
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
            viewModel.loadTaskLists(context: modelContext)
        }
    }

    private var taskListsContent: some View {
        List {
            Section {
                tasksHeader
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                if viewModel.filteredTaskLists.isEmpty {
                    emptyState
                        .padding(.top, 48)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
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
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    taskListToDelete = taskList
                                } label: {
                                    Label(String(localized: "tasks.lists.action.delete"), systemImage: "trash")
                                }
                            }
                            .contextMenu {
                                Button {
                                    editorDestination = .edit(taskList)
                                } label: {
                                    Label(String(localized: "tasks.lists.action.edit"), systemImage: "pencil")
                                }

                                Button(role: .destructive) {
                                    taskListToDelete = taskList
                                } label: {
                                    Label(String(localized: "tasks.lists.action.delete"), systemImage: "trash")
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

    private var tasksHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("tasks.lists.header.title")
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)

            Text("tasks.lists.header.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                viewModel.hasTaskLists ? String(localized: "tasks.lists.search.empty.title") : String(localized: "tasks.lists.empty.title"),
                systemImage: "checklist"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text(viewModel.hasTaskLists ? "tasks.lists.search.empty.description" : "tasks.lists.empty.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        } actions: {
            Button {
                editorDestination = .create
            } label: {
                Text("tasks.lists.empty.action")
                    .font(FontConstants.button)
            }
            .buttonStyle(.borderedProminent)
            .tint(ColorConstants.accent)
        }
        .frame(maxWidth: .infinity)
    }
}

private enum TaskListEditorDestination: Identifiable {
    case create
    case edit(TaskList)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let taskList):
            return taskList.id.uuidString
        }
    }

    var taskList: TaskList? {
        switch self {
        case .create:
            return nil
        case .edit(let taskList):
            return taskList
        }
    }
}

#Preview {
    NavigationStack {
        TasksView()
    }
    .modelContainer(for: [
        Note.self,
        NoteTag.self,
        TaskList.self,
        TaskItem.self
    ], inMemory: true)
}
