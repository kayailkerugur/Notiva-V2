//
//  HomeView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI
import SwiftData

private enum QuickAddEditorDestination: Identifiable {
    case note
    case taskList
    case folder

    var id: String {
        switch self {
        case .note:
            return "note"
        case .taskList:
            return "taskList"
        case .folder:
            return "folder"
        }
    }
}

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedNote: Note?
    @State private var selectedTaskList: TaskList?
    @State private var isShowingSettings = false
    @State private var isShowingGlobalSearch = false
    @State private var isShowingQuickAdd = false
    @State private var pendingQuickAdd: QuickAddAction?
    @State private var quickAddEditorDestination: QuickAddEditorDestination?

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ColorConstants.appBackground
                .ignoresSafeArea()

            content
            
            quickAddButton
                    .padding(.trailing, 22)
                    .padding(.bottom, 22)
        }
        .navigationTitle(String(localized: "tab.home"))
        .navigationDestination(item: $selectedNote) { note in
            NoteDetailView(note: note)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 16, weight: .semibold))
                }
                .accessibilityLabel(String(localized: "settings.title"))
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingGlobalSearch = true
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .semibold))
                }
                .accessibilityLabel(String(localized: "globalSearch.title"))
            }
        }
        .sheet(isPresented: $isShowingGlobalSearch) {
            GlobalSearchView()
        }
        .navigationDestination(isPresented: $isShowingSettings) {
            SettingsView()
        }
        .navigationDestination(item: $selectedTaskList) { taskList in
            TaskListDetailView(taskList: taskList)
        }
        .sheet(isPresented: $isShowingQuickAdd, onDismiss: {
            guard let action = pendingQuickAdd else { return }
            pendingQuickAdd = nil
            switch action {
            case .note: quickAddEditorDestination = .note
            case .taskList: quickAddEditorDestination = .taskList
            case .folder: quickAddEditorDestination = .folder
            }
        }) {
            QuickAddMenuView { action in
                pendingQuickAdd = action
                isShowingQuickAdd = false
            }
            .presentationDetents([.height(360)])
            .presentationCornerRadius(32)
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $quickAddEditorDestination) { destination in
            switch destination {
            case .note:
                NoteEditorView(note: nil) { note in
                    let saver = NotesViewModel()
                    let saved = saver.saveNote(note, context: modelContext)
                    viewModel.loadDashboardData(context: modelContext)
                    return saved
                }

            case .taskList:
                TaskListEditorView(taskList: nil) { taskList in
                    let saver = TaskListsViewModel()
                    let saved = saver.saveTaskList(taskList, context: modelContext)
                    viewModel.loadDashboardData(context: modelContext)
                    return saved
                }

            case .folder:
                FolderEditorView(folder: nil) { folder in
                    let saver = FoldersViewModel()
                    let saved = saver.saveFolder(folder, context: modelContext)
                    viewModel.loadDashboardData(context: modelContext)
                    return saved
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
            viewModel.loadDashboardData(context: modelContext)
        }
        .onAppear {
            viewModel.loadDashboardData(context: modelContext)
        }
    }

    private var quickAddButton: some View {
        Button {
            isShowingQuickAdd = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(ColorConstants.accent)
                .clipShape(Circle())
                .shadow(radius: 10, y: 4)
        }
        .accessibilityLabel(String(localized: "quickAdd.title"))
    }
    
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerCard
                statsGrid
                progressCard
                todayTasksSection
                overdueTasksSection
                recentNotesSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("home.dashboard.title")
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)

            Text("home.dashboard.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .notivaCard()
    }

    private var statsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 12
        ) {
            statCard(
                title: String(localized: "home.stats.notes"),
                value: "\(viewModel.totalNotesCount)",
                icon: "note.text",
                color: ColorConstants.note
            )

            statCard(
                title: String(localized: "home.stats.taskLists"),
                value: "\(viewModel.totalTaskListsCount)",
                icon: "checklist",
                color: ColorConstants.accent
            )

            statCard(
                title: String(localized: "home.stats.tasks"),
                value: "\(viewModel.totalTasksCount)",
                icon: "checkmark.circle",
                color: ColorConstants.warning
            )

            statCard(
                title: String(localized: "home.stats.completed"),
                value: "\(viewModel.completedTasksCount)",
                icon: "checkmark.circle.fill",
                color: ColorConstants.success
            )
        }
    }

    private func statCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.14))
                    .frame(width: 38, height: 38)

                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)
            }

            Text(value)
                .font(FontConstants.title3)
                .foregroundStyle(ColorConstants.primaryText)

            Text(title)
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .notivaCard()
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("home.progress.title")
                    .font(FontConstants.headline)
                    .foregroundStyle(ColorConstants.primaryText)

                Spacer()

                Text("\(Int(viewModel.completionProgress * 100))%")
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)
            }

            ProgressView(value: viewModel.completionProgress)
                .tint(ColorConstants.accent)

            Text("home.progress.description")
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .padding(18)
        .notivaCard()
    }

    private var todayTasksSection: some View {
        dashboardSection(
            title: String(localized: "home.todayTasks.title"),
            emptyTitle: String(localized: "home.todayTasks.empty"),
            icon: "sun.max.fill",
            items: Array(viewModel.todayTasks.prefix(3))
        )
    }

    private var overdueTasksSection: some View {
        dashboardSection(
            title: String(localized: "home.overdueTasks.title"),
            emptyTitle: String(localized: "home.overdueTasks.empty"),
            icon: "exclamationmark.circle.fill",
            items: Array(viewModel.overdueTasks.prefix(3)),
            dangerStyle: true
        )
    }

    private func dashboardSection(
        title: String,
        emptyTitle: String,
        icon: String,
        items: [TaskItem],
        dangerStyle: Bool = false
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: title,
                icon: icon,
                color: dangerStyle ? ColorConstants.danger : ColorConstants.accent
            )

            if items.isEmpty {
                emptyMiniCard(title: emptyTitle)
            } else {
                VStack(spacing: 10) {
                    ForEach(items) { task in
                        taskMiniRow(task, dangerStyle: dangerStyle)
                    }
                }
            }
        }
    }

    private var recentNotesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: String(localized: "home.recentNotes.title"),
                icon: "note.text",
                color: ColorConstants.note
            )

            if viewModel.recentNotes.isEmpty {
                emptyMiniCard(title: String(localized: "home.recentNotes.empty"))
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.recentNotes) { note in
                        noteMiniRow(note)
                    }
                }
            }
        }
    }

    private func sectionHeader(title: String, icon: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(color)

            Text(title)
                .font(FontConstants.headline)
                .foregroundStyle(ColorConstants.primaryText)

            Spacer()
        }
    }

    private func taskMiniRow(_ task: TaskItem, dangerStyle: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(task.isCompleted ? ColorConstants.success : ColorConstants.tertiaryText)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(FontConstants.bodyMedium)
                    .foregroundStyle(dangerStyle ? ColorConstants.danger : ColorConstants.primaryText)
                    .lineLimit(1)
                    .strikethrough(task.isCompleted)

                if let dueDate = task.dueDate {
                    Text(dueDate.formatted(date: .abbreviated, time: .omitted))
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.tertiaryText)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ColorConstants.tertiaryText)
        }
        .padding(14)
        .notivaCard()
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onTapGesture {
            if let list = task.list {
                selectedTaskList = list
            }
        }
    }

    private func noteMiniRow(_ note: Note) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(note.title)
                    .font(FontConstants.bodyMedium)
                    .foregroundStyle(ColorConstants.primaryText)
                    .lineLimit(1)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(ColorConstants.tertiaryText)
            }

            Text(note.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? String(localized: "notes.card.noContent") : note.content)
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.secondaryText)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .notivaCard()
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onTapGesture {
            selectedNote = note
        }
    }

    private func emptyMiniCard(title: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles")
                .foregroundStyle(ColorConstants.tertiaryText)

            Text(title)
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)

            Spacer()
        }
        .padding(14)
        .notivaCard()
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .modelContainer(for: [
        Note.self,
        NoteTag.self,
        TaskList.self,
        TaskItem.self
    ], inMemory: true)
}
