//
//  NotivaApp.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 28.04.2026.
//

import SwiftUI
import SwiftData

@main
struct NotivaApp: App {
    @State private var isShowingSplash = true

    private var isUITesting: Bool {
#if DEBUG
        ProcessInfo.processInfo.arguments.contains("--ui-testing")
#else
        false
#endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
#if DEBUG
                if isUITesting {
                    UITestBootstrapView()
                } else {
                    appContent
                }
#else
                appContent
#endif
            }
        }
        .modelContainer(for: [Folder.self, Note.self, NoteTag.self, TaskList.self, TaskItem.self], inMemory: isUITesting)
    }

    private var appContent: some View {
        ZStack {
            if isShowingSplash {
                SplashView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        isShowingSplash = false
                    }
                }
                .transition(.opacity)
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .task {
            _ = await NotificationManager.shared.requestPermission()
        }
    }
}
