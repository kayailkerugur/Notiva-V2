# Notiva

Notiva is a native iOS app for notes, task lists and reminders, built with SwiftUI and SwiftData. Everything is stored on the device.

## Features

- **Notes**: text styles and colors, tags, image attachments, filters
- **Task lists**: tasks with due dates and reminders, list deadlines
- **Folders**: group notes and task lists with custom colors and icons
- **Calendar**: see notes, tasks and reminders by day
- **Global search**: across notes, tasks, lists and folders
- **Quick add** from anywhere in the app
- **Local notifications** for reminders
- **Localization**: English and Turkish

## Requirements

- Xcode 26 or later
- iOS 26 or later

## Getting started

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd Notiva-OpenSource
   ```
2. Open `Notiva.xcodeproj` in Xcode.
3. Select the `Notiva` target, open **Signing & Capabilities**, choose your own team and, if needed, change the bundle identifier.
4. Build and run on a simulator or device.

There are no third-party dependencies.

## Project structure

```
Notiva/
├── Core/            # Feature modules (views, view models, models)
│   ├── Calendar/
│   ├── Components/  # Shared UI components
│   ├── Folders/
│   ├── GlobalSearch/
│   ├── Home/
│   ├── MainTabView/
│   ├── Notes/
│   ├── QuickAdd/
│   ├── Settings/
│   └── Tasks/
├── Services/        # Notification manager
├── Extensions/
├── Utilites/
└── Localizable.xcstrings
NotivaTests/         # Unit tests
NotivaUITests/       # UI tests
```

Features follow an MVVM layout: each module has its views, a `ViewModel` folder and, where needed, `Models` and SwiftData types.

## Running tests

In Xcode, press **⌘U**, or from the command line:

```bash
xcodebuild test -project Notiva.xcodeproj -scheme Notiva -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Contributing

Issues and pull requests are welcome. For larger changes, please open an issue first to discuss what you would like to change.

## License

Notiva is released under the [MIT License](LICENSE).
