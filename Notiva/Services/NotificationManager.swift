//
//  NotificationManager.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation
import UserNotifications

protocol TaskReminderScheduling {
    func scheduleTaskReminder(id: UUID, title: String, body: String, date: Date)
    func cancelTaskReminder(id: UUID)
}

final class NotificationManager: TaskReminderScheduling {
    static let shared = NotificationManager()

    static let notificationsEnabledKey = "notificationsEnabled"

    private init() {}

    var isNotificationsEnabled: Bool {
        UserDefaults.standard.object(forKey: Self.notificationsEnabledKey) as? Bool ?? true
    }

    func setNotificationsEnabled(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: Self.notificationsEnabledKey)
    }

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
        } catch {
            return false
        }
    }

    func scheduleTaskReminder(
        id: UUID,
        title: String,
        body: String,
        date: Date
    ) {
        guard isNotificationsEnabled else {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: date
        )

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: notificationIdentifier(for: id),
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func cancelTaskReminder(id: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [
                notificationIdentifier(for: id)
            ]
        )
    }

    func cancelAllTaskReminders() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let identifiers = requests
                .map(\.identifier)
                .filter { $0.hasPrefix("task-reminder-") }

            UNUserNotificationCenter.current().removePendingNotificationRequests(
                withIdentifiers: identifiers
            )
        }
    }

    private func notificationIdentifier(for id: UUID) -> String {
        "task-reminder-\(id.uuidString)"
    }
}
