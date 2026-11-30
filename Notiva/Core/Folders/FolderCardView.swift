//
//  FolderCardView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct FolderCardView: View {
    let folder: Folder

    private var folderColor: Color {
        FolderColor.color(for: folder.colorName)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

            Text(folder.title)
                .font(FontConstants.headline)
                .foregroundStyle(ColorConstants.primaryText)
                .lineLimit(2)

            HStack(spacing: 10) {
                infoChip(
                    title: String(localized: "home.stats.notes"),
                    value: folder.notes.count,
                    icon: "note.text",
                    color: ColorConstants.note
                )

                infoChip(
                    title: String(localized: "home.stats.taskLists"),
                    value: folder.taskLists.count,
                    icon: "checklist",
                    color: ColorConstants.accent
                )

                Spacer()
            }

            footer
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
                    .fill(folderColor.opacity(0.14))
                    .frame(width: 38, height: 38)

                Image(systemName: FolderIcon.systemName(for: folder.iconName))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(folderColor)
            }

            Spacer()

            Text(folder.updatedAt.formatted(date: .abbreviated, time: .omitted))
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.tertiaryText)
        }
    }

    private func infoChip(title: String, value: Int, icon: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))

            Text("\(value)")
                .font(FontConstants.caption)

            Text(title)
                .font(FontConstants.caption)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
    }

    private var footer: some View {
        HStack {
            Text("folders.card.content")
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.tertiaryText)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(ColorConstants.tertiaryText)
        }
    }
}
