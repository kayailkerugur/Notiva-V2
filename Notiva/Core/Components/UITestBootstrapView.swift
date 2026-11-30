#if DEBUG
import SwiftUI
import SwiftData

// UI tests use only an in-memory store; the normal app's saved data is never touched.
struct UITestBootstrapView: View {
    @Environment(\.modelContext) private var context
    @State private var isReady = false
    @State private var error: String?

    var body: some View {
        Group {
            if isReady {
                MainTabView()
            } else if let error {
                Text(error).accessibilityIdentifier("test.bootstrap.error")
            } else {
                ProgressView().task { seed() }
            }
        }
    }

    private func seed() {
        let folder = Folder(title: "QA Folder")
        let note = Note(title: "QA Note", content: "Searchable sample content")
        let yesterday = Calendar.current.date(byAdding: .day, value: -2, to: Date())!
        let list = TaskList(title: "QA Overdue List", dueDate: yesterday)
        let task = TaskItem(title: "QA Overdue Task", dueDate: yesterday, hasReminder: true, reminderDate: yesterday)
        context.insert(folder)
        context.insert(note)
        context.insert(list)
        context.insert(task)
        note.folder = folder
        list.folder = folder
        task.list = list
        do {
            try context.save()
            isReady = true
        } catch {
            self.error = error.localizedDescription
        }
    }
}
#endif
