//
//  NoteCardView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI

struct NoteCardView: View {
    let note: Note
    let onPinTapped: () -> Void
    let onFavoriteTapped: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            
            Text(note.title)
                .font(FontConstants.headline)
                .foregroundStyle(ColorConstants.primaryText)
                .lineLimit(2)
            
            Text(cardContentText)
                .font(FontConstants.subheadline)
                .foregroundStyle(contentTextColor)
                .lineLimit(3)
            
            if !note.tags.isEmpty {
                tagSection
            }
            
            if note.tags.isEmpty {
                Text("notes.card.noTags")
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)
            }
            
            if let folder = note.folder {
                folderChip(folder)
            }
            
            footer
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .notivaCard()
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private var cardContentText: String {
        let trimmedContent = note.content.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedContent.isEmpty {
            return String(localized: "notes.card.noContent")
        }

        return trimmedContent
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

    private var contentTextColor: Color {
        note.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        ? ColorConstants.tertiaryText
        : ColorConstants.secondaryText
    }
    
    private var header: some View {
        HStack(spacing: 8) {
            iconButton(
                systemImage: note.isPinned ? "pin.fill" : "pin",
                isActive: note.isPinned,
                activeColor: ColorConstants.accent,
                inactiveColor: ColorConstants.tertiaryText,
                accessibilityLabel: note.isPinned
                ? String(localized: "notes.action.unpin")
                : String(localized: "notes.action.pin"),
                action: onPinTapped
            )
            
            iconButton(
                systemImage: note.isFavorite ? "star.fill" : "star",
                isActive: note.isFavorite,
                activeColor: ColorConstants.note,
                inactiveColor: ColorConstants.tertiaryText,
                accessibilityLabel: note.isFavorite
                ? String(localized: "notes.action.unfavorite")
                : String(localized: "notes.action.favorite"),
                action: onFavoriteTapped
            )
            
            Spacer()
            
            Text(note.updatedAt.formatted(date: .abbreviated, time: .omitted))
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.tertiaryText)
        }
    }
    
    private func iconButton(
        systemImage: String,
        isActive: Bool,
        activeColor: Color,
        inactiveColor: Color,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
        } label: {
            ZStack {
                Circle()
                    .fill(isActive ? activeColor.opacity(0.12) : ColorConstants.secondaryBackground)
                    .frame(width: 32, height: 32)
                
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .semibold))
                    .symbolRenderingMode(.monochrome)
                    .foregroundStyle(isActive ? activeColor : inactiveColor)
                    .frame(width: 18, height: 18, alignment: .center)
            }
            .frame(width: 32, height: 32, alignment: .center)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
    
    private var footer: some View {
        HStack(spacing: 8) {
            Label(String(localized: "notes.card.updated"), systemImage: "clock")
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.tertiaryText)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(ColorConstants.tertiaryText)
        }
    }
    
    private var tagSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            FlowLayout(spacing: 6) {
                ForEach(displayedTags) { tag in
                    tagChip(tag)
                }

                if hiddenTagCount > 0 {
                    moreTagChip
                }
            }
        }
    }
    
    private var moreTagChip: some View {
        Text("+\(hiddenTagCount)")
            .font(FontConstants.caption)
            .foregroundStyle(ColorConstants.tertiaryText)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(ColorConstants.secondaryBackground)
            )
    }
    
    private func tagChip(_ tag: NoteTag) -> some View {
        Text("#\(tag.name)")
            .font(FontConstants.caption)
            .foregroundStyle(ColorConstants.accent)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(ColorConstants.softAccent)
            )
            .overlay {
                Capsule()
                    .stroke(ColorConstants.accent.opacity(0.2), lineWidth: 1)
            }
    }
    
    private var displayedTags: [NoteTag] {
        Array(note.tags.prefix(3))
    }

    private var hiddenTagCount: Int {
        max(0, note.tags.count - 3)
    }
}

#Preview {
    ZStack {
        ColorConstants.appBackground
            .ignoresSafeArea()
        
        NoteCardView(
            note: Note(
                title: "Notiva Ideas",
                content: "Plan note, task, reminder and journal features for the first version.",
                isPinned: true,
                isFavorite: true
            ),
            onPinTapped: {},
            onFavoriteTapped: {}
        )
        .padding()
    }
}
