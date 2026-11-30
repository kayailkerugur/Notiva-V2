//
//  GlobalSearchView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI
import SwiftData

struct GlobalSearchView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @StateObject private var viewModel = GlobalSearchViewModel()

    @State private var selectedNote: Note?
    @State private var selectedTaskList: TaskList?
    @State private var selectedFolder: Folder?

    var body: some View {
        NavigationStack {
            ZStack {
                ColorConstants.appBackground
                    .ignoresSafeArea()

                content
            }
            .navigationTitle(String(localized: "globalSearch.title"))
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $viewModel.query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: Text("globalSearch.placeholder")
            )
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Text("common.cancel")
                    }
                }
            }
            .navigationDestination(item: $selectedNote) { note in
                NoteDetailView(note: note)
            }
            .navigationDestination(item: $selectedTaskList) { taskList in
                TaskListDetailView(taskList: taskList)
            }
            .navigationDestination(item: $selectedFolder) { folder in
                FolderDetailView(folder: folder)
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
                viewModel.loadData(context: modelContext)
            }
            .onAppear {
                viewModel.loadData(context: modelContext)
            }
        }
    }

    private var content: some View {
        List {
            Section {
                header
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                if viewModel.isEmpty {
                    emptyState
                        .padding(.top, 48)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.results) { result in
                        GlobalSearchResultRowView(result: result)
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
                                handleResultTap(result)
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
            Text(viewModel.isSearchActive ? "globalSearch.results.title" : "globalSearch.recent.title")
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)

            Text(viewModel.isSearchActive ? "globalSearch.results.description" : "globalSearch.recent.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                String(localized: viewModel.isSearchActive ? "globalSearch.empty.title" : "globalSearch.recent.empty.title"),
                systemImage: "magnifyingglass"
            )
            .font(FontConstants.title3)
            .foregroundStyle(ColorConstants.primaryText)
        } description: {
            Text(viewModel.isSearchActive ? "globalSearch.empty.description" : "globalSearch.recent.empty.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }

    private func handleResultTap(_ result: GlobalSearchResult) {
        switch result.type {
        case .note:
            selectedNote = result.note

        case .task:
            selectedTaskList = result.taskList

        case .taskList:
            selectedTaskList = result.taskList

        case .folder:
            selectedFolder = result.folder
        }
    }
}

#Preview {
    GlobalSearchView()
        .modelContainer(for: [
            Folder.self,
            Note.self,
            NoteTag.self,
            TaskList.self,
            TaskItem.self
        ], inMemory: true)
}
