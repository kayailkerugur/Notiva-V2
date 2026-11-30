//
//  TaskCardView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct TaskCardView: View {
    let task: TaskItem
    let onToggleCompleted: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Button {
                onToggleCompleted()
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(task.isCompleted ? ColorConstants.success : ColorConstants.tertiaryText)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 10) {
                Text(task.title)
                    .font(FontConstants.headline)
                    .foregroundStyle(ColorConstants.primaryText)
                    .strikethrough(task.isCompleted)
                    .lineLimit(2)

                if !task.details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(task.details)
                        .font(FontConstants.subheadline)
                        .foregroundStyle(ColorConstants.secondaryText)
                        .lineLimit(2)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        priorityChip

                        if let dueDate = task.dueDate {
                            dueDateChip(dueDate)
                        }

                        if shouldShowReminderChip {
                            reminderChip
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer()
        }
        .padding(18)
        .notivaCard()
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private func dueDateChip(_ date: Date) -> some View {
        Label(
            date.formatted(date: .abbreviated, time: .omitted),
            systemImage: "calendar"
        )
        .font(FontConstants.caption)
        .foregroundStyle(ColorConstants.tertiaryText)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(ColorConstants.secondaryBackground)
        .clipShape(Capsule())
    }
    
    private var shouldShowReminderChip: Bool {
        guard
            task.hasReminder,
            let reminderDate = task.reminderDate,
            !task.isCompleted
        else {
            return false
        }

        return reminderDate > Date()
    }

    private var reminderChip: some View {
        Label(
            task.reminderDate?.formatted(date: .omitted, time: .shortened) ?? "",
            systemImage: "bell.fill"
        )
        .font(FontConstants.caption)
        .foregroundStyle(ColorConstants.accent)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(ColorConstants.softAccent)
        .clipShape(Capsule())
    }

    private var priorityChip: some View {
        Label(task.priority.title, systemImage: task.priority.icon)
            .font(FontConstants.caption)
            .foregroundStyle(priorityColor)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(priorityColor.opacity(0.12))
            .clipShape(Capsule())
    }

    private var priorityColor: Color {
        switch task.priority {
        case .low:
            ColorConstants.success
        case .medium:
            ColorConstants.warning
        case .high:
            ColorConstants.danger
        }
    }
}
