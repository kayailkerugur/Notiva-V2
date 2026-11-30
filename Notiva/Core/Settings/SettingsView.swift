//
//  SettingsView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI
import SwiftData
import UserNotifications

struct SettingsView: View {
    @AppStorage(NotificationManager.notificationsEnabledKey)
    private var notificationsEnabled: Bool = true
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined
    
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            ZStack {
                ColorConstants.appBackground
                    .ignoresSafeArea()

                content
            }
            .navigationTitle(String(localized: "settings.title"))
            .navigationBarTitleDisplayMode(.large)
            .toolbar(.hidden, for: .tabBar)
            .task {
                await loadNotificationStatus()
            }
        }
    }

    private var content: some View {
        List {
            Section {
                notificationSection
            }

            Section {
                aboutSection
            }
            
            Section {
                NavigationLink {
                    PrivacyView()
                } label: {
                    HStack {
                        Label {
                            Text("settings.privacy")
                                .font(FontConstants.body)
                        } icon: {
                            Image(systemName: "lock.shield")
                                .foregroundStyle(ColorConstants.accent)
                        }

                        Spacer()
                    }
                    .padding(.vertical, 14)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(ColorConstants.appBackground)
    }
    
    private var notificationSection: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $notificationsEnabled) {
                Label {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("settings.notifications.toggle")
                            .font(FontConstants.body)
                            .foregroundStyle(ColorConstants.primaryText)

                        Text(notificationToggleDescription)
                            .font(FontConstants.caption)
                            .foregroundStyle(ColorConstants.secondaryText)
                    }
                } icon: {
                    Image(systemName: "bell")
                        .foregroundStyle(ColorConstants.accent)
                }
            }
            .padding(.vertical, 14)
            .disabled(notificationStatus == .denied)
            .onChange(of: notificationsEnabled) { _, newValue in
                handleNotificationToggle(newValue)
            }

            Divider()
                .background(ColorConstants.divider)

            HStack {
                Text("settings.notifications.status")
                    .font(FontConstants.body)
                    .foregroundStyle(ColorConstants.secondaryText)

                Spacer()

                Text(notificationStatusText)
                    .font(FontConstants.caption)
                    .foregroundStyle(statusColor)
            }
            .padding(.vertical, 14)

            if notificationStatus == .denied {
                Divider()
                    .background(ColorConstants.divider)

                Button {
                    openAppSettings()
                } label: {
                    HStack {
                        Label {
                            Text("settings.notifications.openSettings")
                                .font(FontConstants.bodyMedium)
                        } icon: {
                            Image(systemName: "gearshape")
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(ColorConstants.tertiaryText)
                    }
                    .foregroundStyle(ColorConstants.accent)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    private var notificationToggleDescription: String {
        switch notificationStatus {
        case .authorized:
            return notificationsEnabled
            ? String(localized: "settings.notifications.toggle.enabledDescription")
            : String(localized: "settings.notifications.toggle.disabledDescription")
        case .denied:
            return String(localized: "settings.notifications.toggle.deniedDescription")
        case .notDetermined:
            return String(localized: "settings.notifications.toggle.notDeterminedDescription")
        default:
            return String(localized: "settings.notifications.toggle.disabledDescription")
        }
    }

    private func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else {
            return
        }

        UIApplication.shared.open(url)
    }
    
    private var aboutSection: some View {
        VStack(spacing: 0) {
            row(
                title: String(localized: "settings.about.version"),
                value: appVersion
            )

            Divider().background(ColorConstants.divider)

            row(
                title: String(localized: "settings.about.app"),
                value: "Notiva"
            )
        }
        .padding(.horizontal, 16)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    private func row(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(FontConstants.body)
                .foregroundStyle(ColorConstants.primaryText)

            Spacer()

            Text(value)
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .padding(.vertical, 14)
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var notificationStatusText: String {
        switch notificationStatus {
        case .authorized:
            return String(localized: "settings.notifications.enabled")
        case .denied:
            return String(localized: "settings.notifications.disabled")
        case .notDetermined:
            return String(localized: "settings.notifications.notDetermined")
        default:
            return "-"
        }
    }

    private var statusColor: Color {
        switch notificationStatus {
        case .authorized:
            return ColorConstants.success
        case .denied:
            return ColorConstants.danger
        default:
            return ColorConstants.warning
        }
    }
    
    private func loadNotificationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationStatus = settings.authorizationStatus
    }
    
    private func handleNotificationToggle(_ isEnabled: Bool) {
        NotificationManager.shared.setNotificationsEnabled(isEnabled)

        if isEnabled {
            Task {
                let granted = await NotificationManager.shared.requestPermission()
                await loadNotificationStatus()

                if granted {
                    rescheduleAllTaskReminders()
                } else {
                    notificationsEnabled = false
                }
            }
        } else {
            NotificationManager.shared.cancelAllTaskReminders()
        }
    }

    private func rescheduleAllTaskReminders() {
        do {
            let tasks = try modelContext.fetch(FetchDescriptor<TaskItem>())

            for task in tasks {
                guard
                    task.hasReminder,
                    let reminderDate = task.reminderDate,
                    reminderDate > Date(),
                    !task.isCompleted
                else {
                    continue
                }

                NotificationManager.shared.scheduleTaskReminder(
                    id: task.id,
                    title: task.title,
                    body: String(localized: "tasks.notification.body"),
                    date: reminderDate
                )
            }
        } catch {
            print(error.localizedDescription)
        }
    }
}
