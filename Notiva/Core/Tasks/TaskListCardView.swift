//
//  TaskListCardView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct TaskListCardView: View {
    let taskList: TaskList

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

            Text(taskList.title)
                .font(FontConstants.headline)
                .foregroundStyle(ColorConstants.primaryText)
                .lineLimit(2)

            progressSection
            
            if let folder = taskList.folder {
                folderChip(folder)
            }

            footer
            
            if let dueDate = taskList.dueDate {
                Label(
                    dueDate.formatted(date: .abbreviated, time: .omitted),
                    systemImage: "calendar"
                )
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.tertiaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .notivaCard()
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var header: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(ColorConstants.softAccent)
                    .frame(width: 36, height: 36)

                Image(systemName: TaskListIcon.systemName(for: taskList.iconName))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ColorConstants.accent)
            }

            Spacer()

            Text(taskList.updatedAt.formatted(date: .abbreviated, time: .omitted))
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.tertiaryText)
        }
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(progressText)
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.secondaryText)

                Spacer()

                Text(progressPercentText)
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)
            }

            ProgressView(value: progressValue)
                .tint(ColorConstants.accent)
        }
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Label(String(localized: "tasks.lists.card.tasks"), systemImage: "checkmark.circle")
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.tertiaryText)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(ColorConstants.tertiaryText)
        }
    }

    private var totalTasks: Int {
        taskList.tasks.count
    }

    private var completedTasks: Int {
        taskList.tasks.filter { $0.isCompleted }.count
    }

    private var progressValue: Double {
        guard totalTasks > 0 else {
            return 0
        }

        return Double(completedTasks) / Double(totalTasks)
    }

    private var progressPercentText: String {
        "\(Int(progressValue * 100))%"
    }

    private var progressText: String {
        if totalTasks == 0 {
            return String(localized: "tasks.lists.card.empty")
        }

        return String(
            format: String(localized: "tasks.lists.card.progress"),
            completedTasks,
            totalTasks
        )
    }
    
    private func folderChip(_ folder: Folder) -> some View {
        HStack(spacing: 6) {
            Image(systemName: FolderIcon.systemName(for: folder.iconName))
                .font(.system(size: 11, weight: .semibold))

            Text(folder.title)
                .font(FontConstants.caption)
                .lineLimit(1)
        }
        .foregroundStyle(FolderColor.color(for: folder.colorName))
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(FolderColor.color(for: folder.colorName).opacity(0.12))
        .clipShape(Capsule())
    }
}

#Preview {
    ZStack {
        ColorConstants.appBackground
            .ignoresSafeArea()

        TaskListCardView(
            taskList: TaskList(
                title: "Market Listem",
                tasks: [
                    TaskItem(title: "Süt al", isCompleted: true),
                    TaskItem(title: "Kahve al"),
                    TaskItem(title: "Ekmek al")
                ]
            )
        )
        .padding()
    }
}
