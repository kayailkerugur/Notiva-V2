//
//  GlobalSearchResultRowView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct GlobalSearchResultRowView: View {
    let result: GlobalSearchResult

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(resultColor.opacity(0.14))
                    .frame(width: 40, height: 40)

                Image(systemName: resultIcon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(resultColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(result.title)
                    .font(FontConstants.bodyMedium)
                    .foregroundStyle(ColorConstants.primaryText)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(result.type.title)
                        .font(FontConstants.caption)
                        .foregroundStyle(resultColor)

                    Text("•")
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.tertiaryText)

                    Text(result.subtitle)
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.secondaryText)
                        .lineLimit(1)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ColorConstants.tertiaryText)
        }
        .padding(16)
        .notivaCard()
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var resultIcon: String {
        switch result.type {
        case .folder:
            if let folder = result.folder {
                return FolderIcon.systemName(for: folder.iconName)
            }
            return result.type.icon
        case .taskList:
            if let taskList = result.taskList {
                return TaskListIcon.systemName(for: taskList.iconName)
            }
            return result.type.icon
        default:
            return result.type.icon
        }
    }

    private var resultColor: Color {
        switch result.type {
        case .folder:
            if let folder = result.folder {
                return FolderColor.color(for: folder.colorName)
            }
            return ColorConstants.accent
        case .note:
            return ColorConstants.note
        case .task:
            return result.task?.isCompleted == true ? ColorConstants.success : ColorConstants.warning
        case .taskList:
            return ColorConstants.accent
        }
    }
}
