import Foundation
import SwiftData
import Testing
@testable import Notiva

@MainActor
struct NotivaTests {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Folder.self, Note.self, NoteTag.self, TaskList.self, TaskItem.self,
                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    @Test func unrelatedPinnedNotesAreExcludedFromSearch() {
        let vm = NotesViewModel()
        vm.notes = [Note(title: "Shopping", content: "Milk", isPinned: true),
                    Note(title: "Travel", content: "Paris", isFavorite: true)]
        vm.searchText = "unmatched-query"
        #expect(vm.filteredNotes.isEmpty)
    }

    @Test func taskMoveUsesDisplayedOrder() throws {
        let store = try container()
        let context = store.mainContext
        let list = TaskList(title: "Work")
        context.insert(list)
        let a = TaskItem(title: "A", updatedAt: Date(timeIntervalSince1970: 1), orderIndex: 0)
        let b = TaskItem(title: "B", updatedAt: Date(timeIntervalSince1970: 2), orderIndex: 1)
        let c = TaskItem(title: "C", updatedAt: Date(timeIntervalSince1970: 3), orderIndex: 2)
        for task in [a,b,c] { context.insert(task); task.list = list }
        try context.save()
        let vm = TaskListDetailViewModel()
        vm.loadTasks(for: list, context: context)
        vm.moveTasks(from: IndexSet(integer: 0), to: 3, in: list, context: context)
        #expect(vm.filteredTasks.map(\.title) == ["B", "C", "A"])
    }

    @Test func calendarContainsWholeWeeks() {
        let vm = CalendarViewModel()
        for month in 1...12 {
            vm.displayedMonth = Calendar.current.date(from: DateComponents(year: 2026, month: month, day: 15))!
            #expect(vm.monthDays.count % 7 == 0)
        }
    }

    @Test func removingUnsavedImageKeepsOriginalFile() throws {
        let fileName = try NoteImageStorage.saveImage(data: Data([1,2,3]))
        defer { NoteImageStorage.deleteImage(fileName: fileName) }
        let note = Note(title: "Photo", content: "", isAutoSaveEnabled: false, imageFileNames: [fileName])
        let vm = NoteDetailViewModel(note: note)
        vm.removeImage(fileName)
        #expect(FileManager.default.fileExists(atPath: NoteImageStorage.imageURL(fileName: fileName).path))
        #expect(note.imageFileNames == [fileName])
    }

    @Test func folderEditingDoesNotReparentContentsBeforeSave() throws {
        let store = try container()
        let context = store.mainContext
        let folder = Folder(title: "Original")
        let note = Note(title: "Note", content: "Text")
        context.insert(folder)
        context.insert(note)
        note.folder = folder
        try context.save()
        let editor = FolderEditorViewModel(folder: folder)
        editor.title = "Renamed"
        _ = editor.buildFolder()
        #expect(note.folder === folder)
        #expect(folder.notes.count == 1)
        #expect(try context.fetchCount(FetchDescriptor<Folder>()) == 1)
    }
}

@MainActor
struct PersistenceAndBoundaryTests {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Folder.self, Note.self, NoteTag.self, TaskList.self, TaskItem.self,
                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    @Test func pastTaskDateRangeIsValidAndPreservesDate() {
        let past = Date(timeIntervalSince1970: 1_700_000_000)
        let task = TaskItem(title: "Overdue", dueDate: past, hasReminder: true, reminderDate: past)
        let editor = TaskEditorViewModel(task: task, maximumDueDate: past)
        #expect(editor.dueDateRange.contains(past))
        #expect(editor.dueDateRange.lowerBound <= editor.dueDateRange.upperBound)
        editor.title = "Updated"
        #expect(editor.buildTask().dueDate == past)
        #expect(editor.buildTask().reminderDate == past)
        #expect(editor.reminderLowerBound <= past)
    }

    @Test func newTaskInExpiredListHasValidDateRange() {
        let past = Date(timeIntervalSince1970: 1_600_000_000)
        let editor = TaskEditorViewModel(maximumDueDate: past)
        editor.title = "New"
        editor.hasDueDate = true
        #expect(editor.dueDateRange.contains(editor.dueDate))
        #expect(editor.buildTask().dueDate == past)
    }

    @Test func taskCannotExceedListDeadline() {
        let deadline = Date().addingTimeInterval(3600)
        let editor = TaskEditorViewModel(maximumDueDate: deadline)
        editor.title = "  Test  "
        editor.hasDueDate = true
        editor.dueDate = deadline.addingTimeInterval(86400)
        #expect(editor.buildTask().dueDate == deadline)
        #expect(editor.buildTask().title == "Test")
        editor.hasDueDate = false
        #expect(editor.buildTask().dueDate == nil)
    }

    @Test func blankEditorValidationAndStableIDs() {
        let folder = FolderEditorViewModel()
        let list = TaskListEditorViewModel()
        let note = NoteEditorViewModel()
        let task = TaskEditorViewModel()
        folder.title = " \n "
        #expect(!folder.canSave && !list.canSave && !note.canSave && !task.canSave)
        #expect(folder.buildFolder().id == folder.buildFolder().id)
        #expect(list.buildTaskList().id == list.buildTaskList().id)
        #expect(note.buildNote().id == note.buildNote().id)
        #expect(task.buildTask().id == task.buildTask().id)
        note.content = "Content only"
        #expect(note.canSave)
        #expect(!note.buildNote().title.isEmpty)
    }

    @Test func folderCreateUpdateDeleteKeepsContents() throws {
        let store = try container(); let context = store.mainContext
        let vm = FoldersViewModel(); let editor = FolderEditorViewModel()
        editor.title = "  Folder  "
        #expect(vm.saveFolder(editor.buildFolder(), context: context))
        #expect(vm.saveFolder(editor.buildFolder(), context: context))
        #expect(vm.folders.count == 1)
        let folder = try #require(vm.folders.first)
        let note = Note(title: "Note", content: "Content")
        let list = TaskList(title: "List")
        let task = TaskItem(title: "Task")
        for model in [note as any PersistentModel, list, task] { context.insert(model) }
        note.folder = folder; list.folder = folder; task.list = list
        try context.save()
        for index in 1...10 {
            let rename = FolderEditorViewModel(folder: folder)
            rename.title = "Renamed \(index)"
            #expect(vm.saveFolder(rename.buildFolder(), context: context))
            #expect(note.folder === folder && list.folder === folder)
            #expect(folder.notes.count == 1 && folder.taskLists.count == 1)
            #expect(try context.fetchCount(FetchDescriptor<Folder>()) == 1)
        }
        vm.deleteFolder(folder, context: context)
        #expect(vm.folders.isEmpty)
        #expect(note.folder == nil && list.folder == nil)
        #expect(try context.fetchCount(FetchDescriptor<Note>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<TaskItem>()) == 1)
    }

    @Test func listEditingPreservesTasksAndMovesFolder() throws {
        let store = try container(); let context = store.mainContext
        let first = Folder(title: "First"); let second = Folder(title: "Second")
        context.insert(first); context.insert(second)
        let editor = TaskListEditorViewModel(); editor.title = "List"; editor.selectedFolder = first
        let vm = TaskListsViewModel()
        #expect(vm.saveTaskList(editor.buildTaskList(), context: context))
        let list = try #require(vm.taskLists.first)
        let task = TaskItem(title: "Task"); context.insert(task); task.list = list
        try context.save()
        let update = TaskListEditorViewModel(taskList: list)
        update.selectedFolder = second; update.title = "Updated"
        let draft = update.buildTaskList()
        #expect(list.folder === first && task.list === list)
        #expect(vm.saveTaskList(draft, context: context))
        #expect(first.taskLists.isEmpty && second.taskLists.count == 1)
        #expect(list.tasks.count == 1 && task.list === list)
        #expect(try context.fetchCount(FetchDescriptor<TaskList>()) == 1)
    }

    @Test func noteEditPreservesStyleImagesAndRelations() throws {
        let store = try container(); let context = store.mainContext
        let folder = Folder(title: "Folder"); let tag = NoteTag(name: "Tag")
        context.insert(folder); context.insert(tag)
        let editor = NoteEditorViewModel()
        editor.title = "Note"; editor.content = "Content"
        editor.selectedFolder = folder; editor.selectedTags = [tag]
        editor.selectedTextStyle = .serif; editor.isAutoSaveEnabled = false
        editor.imageFileNames = ["existing-image.jpg"]
        let vm = NotesViewModel()
        #expect(vm.saveNote(editor.buildNote(), context: context))
        let note = try #require(vm.notes.first)
        let update = NoteEditorViewModel(note: note); update.title = "Updated"
        let draft = update.buildNote()
        #expect(tag.notes.count == 1 && folder.notes.count == 1)
        #expect(vm.saveNote(draft, context: context))
        #expect(note.title == "Updated" && note.content == "Content")
        #expect(note.textStyle == .serif && !note.isAutoSaveEnabled)
        #expect(note.imageFileNames == ["existing-image.jpg"])
        #expect(note.folder === folder && note.tags.first === tag)
        #expect(try context.fetchCount(FetchDescriptor<Note>()) == 1)
    }

    @Test func taskCRUDAndReminderLifecycle() throws {
        let store = try container(); let context = store.mainContext
        let notifications = ReminderSpy()
        let list = TaskList(title: "List"); context.insert(list)
        let vm = TaskListDetailViewModel(notifications: notifications)
        let editor = TaskEditorViewModel(); editor.title = "Task"; editor.hasReminder = true
        editor.reminderDate = Date().addingTimeInterval(3600)
        #expect(vm.saveTask(editor.buildTask(), in: list, context: context))
        let task = try #require(vm.tasks.first)
        #expect(notifications.scheduled == [task.id])
        vm.toggleCompleted(task, in: list, context: context)
        #expect(task.isCompleted && notifications.cancelled.last == task.id)
        vm.toggleCompleted(task, in: list, context: context)
        #expect(!task.isCompleted && notifications.scheduled.count == 2)
        let id = task.id
        vm.deleteTask(task, in: list, context: context)
        #expect(vm.tasks.isEmpty && notifications.cancelled.last == id)
    }

    @Test func listDeletionCancelsAllRemindersAndCascadesTasks() throws {
        let store = try container(); let context = store.mainContext
        let list = TaskList(title: "List"); context.insert(list)
        let tasks = [TaskItem(title: "A"), TaskItem(title: "B")]
        for task in tasks { context.insert(task); task.list = list }
        try context.save()
        let ids = Set(tasks.map(\.id))
        let spy = ReminderSpy(); let vm = TaskListsViewModel(notifications: spy)
        vm.deleteTaskList(list, context: context)
        #expect(Set(spy.cancelled) == ids)
        #expect(try context.fetchCount(FetchDescriptor<TaskItem>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<TaskList>()) == 0)
    }

    @Test func expiredOrDisabledRemindersAreNotScheduled() throws {
        let store = try container(); let context = store.mainContext
        let list = TaskList(title: "List"); context.insert(list)
        let spy = ReminderSpy(); let vm = TaskListDetailViewModel(notifications: spy)
        let task = TaskItem(title: "Old", hasReminder: true, reminderDate: .distantPast)
        #expect(vm.saveTask(task, in: list, context: context))
        #expect(spy.scheduled.isEmpty)
        let edit = TaskEditorViewModel(task: task)
        edit.hasReminder = false; edit.reminderDate = .distantFuture
        #expect(vm.saveTask(edit.buildTask(), in: list, context: context))
        #expect(!task.hasReminder && task.reminderDate == nil)
        #expect(spy.scheduled.isEmpty)
    }

    @Test func searchMoveDoesNotReorderHiddenTasksAndNewTaskAppends() throws {
        let store = try container(); let context = store.mainContext
        let list = TaskList(title: "List"); context.insert(list)
        let vm = TaskListDetailViewModel(notifications: ReminderSpy())
        for title in ["A", "B", "C"] {
            #expect(vm.saveTask(TaskItem(title: title), in: list, context: context))
        }
        #expect(vm.filteredTasks.map(\.title) == ["A", "B", "C"])
        vm.searchText = "B"
        vm.moveTasks(from: IndexSet(integer: 0), to: 1, in: list, context: context)
        vm.searchText = ""
        #expect(vm.filteredTasks.map(\.title) == ["A", "B", "C"])
    }

    @Test func imageDeletionOccursOnCommitAndOnNoteDeletion() throws {
        let store = try container(); let context = store.mainContext
        let first = try NoteImageStorage.saveImage(data: Data([1]))
        let second = try NoteImageStorage.saveImage(data: Data([2]))
        defer { [first,second].forEach { NoteImageStorage.deleteImage(fileName: $0) } }
        let note = Note(title: "Photos", content: "", imageFileNames: [first,second])
        context.insert(note); try context.save()
        let vm = NoteDetailViewModel(note: note)
        vm.removeImage(first)
        #expect(vm.save(context: context))
        #expect(!FileManager.default.fileExists(atPath: NoteImageStorage.imageURL(fileName: first).path))
        #expect(note.imageFileNames == [second])
        NotesViewModel().deleteNote(note, context: context)
        #expect(!FileManager.default.fileExists(atPath: NoteImageStorage.imageURL(fileName: second).path))
    }

    @Test func discardedNoteEditsPreserveOriginal() {
        let note = Note(title: "Note", content: "Original", isAutoSaveEnabled: false)
        let vm = NoteDetailViewModel(note: note)
        vm.content = "Changed"; vm.selectedTextStyle = .serif; vm.markAsChanged()
        vm.discardChanges()
        #expect(note.content == "Original" && vm.content == "Original")
        #expect(vm.selectedTextStyle == .regular && !vm.hasUnsavedChanges)
    }

    @Test func tagsRejectDuplicatesAndDeleteWithoutDeletingNote() throws {
        let store = try container(); let context = store.mainContext
        let vm = TagPickerViewModel(); vm.searchText = " Work "
        let tag = try #require(vm.createTag(context: context))
        vm.searchText = "work"
        #expect(!vm.canCreateTag)
        #expect(vm.createTag(context: context) === tag)
        let note = Note(title: "Note", content: ""); context.insert(note); note.tags = [tag]
        try context.save()
        vm.deleteTag(tag, context: context)
        #expect(note.tags.isEmpty)
        #expect(try context.fetchCount(FetchDescriptor<Note>()) == 1)
    }

    @Test func dashboardCalendarAndGlobalSearchUseSavedData() throws {
        let store = try container(); let context = store.mainContext
        let list = TaskList(title: "Work", dueDate: Date()); context.insert(list)
        let overdue = TaskItem(title: "Overdue", dueDate: Calendar.current.date(byAdding: .day, value: -1, to: Date()))
        let today = TaskItem(title: "Today", dueDate: Date(), isCompleted: true)
        for task in [overdue,today] { context.insert(task); task.list = list }
        let note = Note(title: "Unique title", content: "Text"); context.insert(note)
        try context.save()
        let home = HomeViewModel(); home.loadDashboardData(context: context)
        #expect(home.totalTasksCount == 2 && home.completedTasksCount == 1)
        #expect(home.completionProgress == 0.5 && home.overdueTasks.map(\.id) == [overdue.id])
        let calendar = CalendarViewModel(); calendar.loadCalendarItems(context: context)
        #expect(calendar.items.count == 3)
        calendar.selectedFilter = .overdue
        #expect(calendar.filteredItems.map(\.id) == [overdue.id])
        let search = GlobalSearchViewModel(); search.loadData(context: context); search.query = "Unique title"
        #expect(search.results.map(\.id) == [note.id])
        search.query = "does-not-exist"; #expect(search.results.isEmpty)
    }

    @Test func calendarWeekdayHeaderMatchesGridAndMonthNavigation() {
        let vm = CalendarViewModel()
        let expected = Calendar.current.shortWeekdaySymbols[Calendar.current.firstWeekday - 1]
        #expect(vm.weekDaySymbols.first == expected)
        let original = vm.displayedMonth
        vm.goToNextMonth(); vm.goToPreviousMonth()
        #expect(Calendar.current.isDate(original, equalTo: vm.displayedMonth, toGranularity: .month))
        vm.goToToday()
        #expect(Calendar.current.isDateInToday(vm.selectedDate))
    }
}

private final class ReminderSpy: TaskReminderScheduling {
    var scheduled: [UUID] = []
    var cancelled: [UUID] = []
    func scheduleTaskReminder(id: UUID, title: String, body: String, date: Date) { scheduled.append(id) }
    func cancelTaskReminder(id: UUID) { cancelled.append(id) }
}

@MainActor
struct DiskPersistenceTests {
    @Test func relatedDataSurvivesStoreReopen() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("regression.store")
        func open() throws -> ModelContainer {
            try ModelContainer(for: Folder.self, Note.self, NoteTag.self, TaskList.self, TaskItem.self,
                               configurations: ModelConfiguration(url: url))
        }
        try autoreleasepool {
            let store = try open(); let context = store.mainContext
            let folderEditor = FolderEditorViewModel(); folderEditor.title = "Persisted folder"
            let folders = FoldersViewModel()
            #expect(folders.saveFolder(folderEditor.buildFolder(), context: context))
            let folder = try #require(folders.folders.first)
            let noteEditor = NoteEditorViewModel(); noteEditor.title = "Persisted note"; noteEditor.selectedFolder = folder
            #expect(NotesViewModel().saveNote(noteEditor.buildNote(), context: context))
            let listEditor = TaskListEditorViewModel(); listEditor.title = "Persisted list"; listEditor.selectedFolder = folder
            let lists = TaskListsViewModel()
            #expect(lists.saveTaskList(listEditor.buildTaskList(), context: context))
            let list = try #require(lists.taskLists.first)
            #expect(TaskListDetailViewModel(notifications: ReminderSpy()).saveTask(TaskItem(title: "Persisted task"), in: list, context: context))
        }
        let reopened = try open(); let context = reopened.mainContext
        let folder = try #require(context.fetch(FetchDescriptor<Folder>()).first)
        #expect(folder.title == "Persisted folder")
        #expect(folder.notes.map(\.title) == ["Persisted note"])
        #expect(folder.taskLists.map(\.title) == ["Persisted list"])
        #expect(folder.taskLists.first?.tasks.map(\.title) == ["Persisted task"])
    }
}

@MainActor
struct NoteFolderMoveTests {
    @Test func repeatedNoteMovesAndCancelledDraftPreserveRelationships() throws {
        let store = try ModelContainer(for: Folder.self, Note.self, NoteTag.self, TaskList.self, TaskItem.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = store.mainContext
        let first = Folder(title: "First"); let second = Folder(title: "Second")
        let note = Note(title: "Moving note", content: "Preserved content")
        context.insert(first); context.insert(second); context.insert(note)
        note.folder = first
        try context.save()
        for index in 0..<20 {
            let previous = note.folder
            let target = index.isMultiple(of: 2) ? second : first
            let editor = NoteEditorViewModel(note: note)
            editor.selectedFolder = target
            let draft = editor.buildNote()
            #expect(note.folder === previous)
            #expect(NotesViewModel().saveNote(draft, context: context))
            #expect(note.folder === target)
            #expect(first.notes.count + second.notes.count == 1)
            #expect(note.content == "Preserved content")
            #expect(try context.fetchCount(FetchDescriptor<Note>()) == 1)
        }
        let cancelled = NoteEditorViewModel(note: note)
        cancelled.selectedFolder = second
        _ = cancelled.buildNote()
        #expect(note.folder === first)
        let unfiled = NoteEditorViewModel(note: note)
        unfiled.selectedFolder = nil
        #expect(NotesViewModel().saveNote(unfiled.buildNote(), context: context))
        #expect(note.folder == nil && first.notes.isEmpty && second.notes.isEmpty)
    }
}
