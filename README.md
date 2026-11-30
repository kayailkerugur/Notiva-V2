<div align="center">

# Notiva

**A native iOS app for notes, task lists and reminders, built by one developer.**

Write notes, plan tasks with deadlines and reminders, group everything into folders, and see your week on a calendar. Everything stays on your device.

[![App Store](https://img.shields.io/badge/App_Store-Available-0D96F6?logo=apple&logoColor=white)](https://apps.apple.com/tr/app/notiva-notes-tasks-focus/id6450840399)
![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-26-000000?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-1575F9)
![SwiftData](https://img.shields.io/badge/Persistence-SwiftData-5856D6)
![Languages](https://img.shields.io/badge/Localized-EN_·_TR-34C759)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<img src="screenshots/01-home.png" width="200" alt="Home dashboard">
<img src="screenshots/02-notes.png" width="200" alt="Notes">
<img src="screenshots/03-tasks.png" width="200" alt="Task lists">
<img src="screenshots/04-calendar.png" width="200" alt="Calendar">

</div>

> [!NOTE]
> Notiva is fully open source under the [MIT License](LICENSE). Unlike a case study, this repository is the **complete, buildable app**: clone it, open it in Xcode and run it. It has no third-party dependencies, no backend and no API keys.

---

## At a glance

| | |
| --- | --- |
| **Role** | Solo developer: product, design and iOS development |
| **Timeline** | April 2026 to today; first commit → **v2.0.1** |
| **Codebase** | ~80 Swift files, ~10k lines, an app target, a unit test target and a UI test target |
| **Localization** | 2 languages (EN · TR), ~320 String Catalog keys |
| **Apple frameworks** | SwiftUI, SwiftData, UserNotifications, PhotosUI, Combine, Swift Testing, XCTest |
| **Dependencies** | None |

## What the app does

- **Home dashboard.** Counts for notes, lists and tasks, overall progress, and what is due today or overdue.
- **Notes.** Pin and favorite notes, add tags, attach photos, and choose a font style (regular, serif, rounded, mono) and a text color. Filter by pinned, favorites or tag.
- **Task lists.** Lists with their own deadline; tasks with a priority, a due date and an optional reminder. A task can't be due after its list's deadline.
- **Folders.** Group notes and task lists by topic, with a custom icon and color for each folder.
- **Calendar.** A month view with markers on days that have tasks or deadlines, plus Today and Upcoming filters.
- **Global search.** One search across notes, tasks, lists and folders, ranked by relevance.
- **Quick add.** Create a note, task list or folder from anywhere in the app.
- **Reminders.** Local notifications for tasks, which can be turned off in Settings.

<p>
  <img src="screenshots/05-folders.png" width="200" alt="Folders">
</p>

## How it evolved

| Milestone | Highlights |
| --- | --- |
| **Foundation** | App structure, notes with create and update |
| **Notes** | Tags, a note detail view and advanced filters |
| **Tasks and calendar** | List-level deadlines that constrain their tasks; a calendar with Today navigation and overdue markers |
| **Folders** | A folder system across notes and task lists, folder chips on cards |
| **Search** | Global search across notes, tasks, lists and folders |
| **2.0** | Redesigned note experience, App Store release |
| **2.0.1** | Stability work: value-type editor drafts, safe date ranges for overdue tasks, image cleanup on save, a larger test suite |

## Architecture

The app is organized by feature with MVVM: views handle presentation, while `@MainActor` view models own state and business logic. SwiftData stores the data, and a small notification service schedules reminders.

```mermaid
flowchart LR
    subgraph App["Notiva app"]
        V["SwiftUI views<br/>(feature folders)"] --> VM["@MainActor<br/>view models"]
        VM --> D["Value drafts<br/>(editors)"]
        D -- "save()" --> SD[("SwiftData<br/>Folder · Note · NoteTag<br/>TaskList · TaskItem")]
        VM --> SD
        VM --> N["NotificationManager<br/>(TaskReminderScheduling)"]
        VM --> IMG[("Documents folder<br/>note images")]
    end
    N --> UN["UserNotifications"]
```

```
Notiva/
├── Core/              Feature modules (Home, Folders, Notes, Tasks, Calendar,
│   │                  GlobalSearch, QuickAdd, Settings, MainTabView, Components)
│   └── <Feature>/     View.swift · Components/ · Models/ · SwiftData/ · ViewModel/
├── Services/          Notification manager
├── Extensions/        String, date and styling helpers
├── Utilites/          Shared constants and helpers
└── Localizable.xcstrings
NotivaTests/           Swift Testing suite
NotivaUITests/         XCUITest suite
```

## Engineering highlights

Each item links to the real code in this repository.

### 1. Editors that don't touch SwiftData until you save
[`Notiva/Core/Components/EditorDrafts.swift`](Notiva/Core/Components/EditorDrafts.swift)

Editing a SwiftData object in place changes its inverse relationships right away. If the user then cancels, a note could already have moved to another folder. The folder, note and list editors work on plain value drafts instead. A draft keeps the same ID for the whole editing session, so saving twice updates the same record instead of creating a duplicate.

```swift
// Value drafts never change SwiftData inverse relationships before the user saves.
struct NoteDraft {
    var id: UUID
    var title: String
    var tags: [NoteTag]
    var folder: Folder?
    // …
}
```

### 2. Note images that are deleted only after a successful save
[`Notiva/Core/Notes/ViewModel/NoteDetailViewModel.swift`](Notiva/Core/Notes/ViewModel/NoteDetailViewModel.swift)

Photos are stored as files in the app's Documents folder. A photo removed while editing is deleted from disk only after `context.save()` succeeds. Photos added during an edit that is then discarded are deleted, so no orphaned files are left behind.

```swift
let removedImages = Set(note.imageFileNames).subtracting(imageFileNames)
note.imageFileNames = imageFileNames
do {
    try context.save()
    removedImages.forEach { NoteImageStorage.deleteImage(fileName: $0) }
} catch {
    context.rollback()
}
```

### 3. Date pickers that can't crash on overdue tasks
[`Notiva/Core/Tasks/ViewModel/TaskEditorViewModel.swift`](Notiva/Core/Tasks/ViewModel/TaskEditorViewModel.swift)

A task's due date is limited by its list's deadline. When that deadline is already in the past, a naive `today...deadline` range has a lower bound above its upper bound, and Swift traps. The range now takes the existing date and the deadline into account, so overdue tasks can still be opened and edited.

```swift
var dueDateRange: ClosedRange<Date> {
    let today = Calendar.current.startOfDay(for: Date())
    let upper = maximumDueDate ?? .distantFuture
    let lower = min(today, dueDate, upper)
    return lower...upper
}
```

### 4. Search that ignores case and accents
[`GlobalSearchViewModel.swift`](Notiva/Core/GlobalSearch/ViewModels/GlobalSearchViewModel.swift) · [`String.swift`](Notiva/Extensions/String.swift)

Notes, tasks, lists and folders are searched together. Each result gets a relevance score, and ties are sorted by date. Text is normalized before matching, so "urgup" finds "Ürgüp", which matters for Turkish text.

```swift
var normalizedForSearch: String {
    folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        .trimmingCharacters(in: .whitespacesAndNewlines)
        .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
}
```

### 5. Reminders behind a protocol
[`Notiva/Services/NotificationManager.swift`](Notiva/Services/NotificationManager.swift)

View models schedule reminders through the `TaskReminderScheduling` protocol. Each reminder has a fixed identifier per task, so rescheduling replaces the old reminder instead of adding a second one. Tests swap in a fake scheduler to check that deleting a list cancels all of its reminders, and that expired or disabled reminders are never scheduled.

```swift
protocol TaskReminderScheduling {
    func scheduleTaskReminder(id: UUID, title: String, body: String, date: Date)
    func cancelTaskReminder(id: UUID)
}
```

### 6. Tested at two levels
[`NotivaTests.swift`](NotivaTests/NotivaTests.swift) · [`NotivaUITests.swift`](NotivaUITests/NotivaUITests.swift)

- **23 Swift Testing tests** run against in-memory SwiftData containers. They cover create, update and delete for every model, delete rules, cancelled drafts, image cleanup, the reminder lifecycle, search and the calendar grid, and data surviving a store reopen.
- **13 XCUITests** launch the app with `--ui-testing`, which swaps in an in-memory store with seed data, so real data is never touched. They cover editing overdue tasks, repeated folder creation, moving notes between folders, autosave and the Turkish localization.

## Quality and privacy

- **On-device only:** no accounts, no backend and no analytics. Notes, tasks and photos stay on the device.
- **Safe relationships:** folders use a nullify delete rule, so deleting a folder keeps its notes and lists. Deleting a list removes its tasks and cancels their reminders.
- **Permissions:** the app asks for notification access to send task reminders. Photos are chosen with `PhotosPicker`, so the app never needs access to the whole photo library.
- **Localization:** every string goes through a String Catalog, in English and Turkish.

## Getting started

**Requirements:** Xcode 26 or later, iOS 26 or later.

1. Clone the repository and open `Notiva.xcodeproj` in Xcode.
2. Select the `Notiva` target, open **Signing & Capabilities** and choose your own team. If needed, change the bundle identifier.
3. Build and run on a simulator or device.

Run the tests with **⌘U**, or from the command line:

```bash
xcodebuild test -project Notiva.xcodeproj -scheme Notiva -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Contributing

Issues and pull requests are welcome. For larger changes, please open an issue first to discuss what you would like to change.

## Developer

**İlker Kaya**, iOS developer

[App Store](https://apps.apple.com/tr/app/notiva-notes-tasks-focus/id6450840399) · [Portfolio](https://www.ilkerkaya.me/) · [LinkedIn](https://www.linkedin.com/in/ilker-ugur-kaya/)

---

<sub>Notiva is released under the [MIT License](LICENSE). © 2026 İlker Kaya.</sub>
