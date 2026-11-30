import Foundation

// Value drafts never change SwiftData inverse relationships before the user saves.
struct FolderDraft {
    var id: UUID
    var title: String
    var iconName: String
    var colorName: String
    var createdAt: Date
    var updatedAt: Date
}

struct TaskListDraft {
    var id: UUID
    var title: String
    var iconName: String
    var dueDate: Date?
    var createdAt: Date
    var updatedAt: Date
    var folder: Folder?
}

struct NoteDraft {
    var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    var isFavorite: Bool
    var tags: [NoteTag]
    var folder: Folder?
    var textStyle: NoteTextStyle
    var textColor: NoteTextColor
    var isAutoSaveEnabled: Bool
    var imageFileNames: [String]
}
