//
//  NoteStyleSheetView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 1.05.2026.
//

import SwiftUI

struct NoteStyleSheetView: View {
    @Binding var selectedTextStyle: NoteTextStyle
    @Binding var selectedTextColor: NoteTextColor
    @Binding var isAutoSaveEnabled: Bool

    let onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            fontSection
            colorSection
            autoSaveRow
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 16)
        .background(.clear)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("notes.style.title")
                .font(FontConstants.title3)
                .foregroundStyle(ColorConstants.primaryText)

            Text("notes.style.description")
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.secondaryText)
        }
    }

    private var fontSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("notes.style.font")
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.secondaryText)

            HStack(spacing: 8) {
                ForEach(NoteTextStyle.allCases) { style in
                    Button {
                        selectedTextStyle = style
                        onChange()
                    } label: {
                        Text(style.title)
                            .font(FontConstants.caption)
                            .foregroundStyle(selectedTextStyle == style ? .white : ColorConstants.primaryText)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                selectedTextStyle == style
                                ? ColorConstants.accent
                                : ColorConstants.cardBackground
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var autoSaveRow: some View {
        Button {
            isAutoSaveEnabled.toggle()
            onChange()
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(ColorConstants.softAccent)
                        .frame(width: 34, height: 34)

                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ColorConstants.accent)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("notes.style.autosave")
                        .font(FontConstants.bodyMedium)
                        .foregroundStyle(ColorConstants.primaryText)

                    Text(isAutoSaveEnabled ? "notes.style.autosave.enabled" : "notes.style.autosave.disabled")
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.secondaryText)
                }

                Spacer()

                Image(systemName: isAutoSaveEnabled ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(isAutoSaveEnabled ? ColorConstants.success : ColorConstants.tertiaryText)
            }
            .padding(14)
            .background(ColorConstants.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(ColorConstants.border, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("notes.style.color")
                .font(FontConstants.caption)
                .foregroundStyle(ColorConstants.secondaryText)

            HStack(spacing: 10) {
                ForEach(NoteTextColor.allCases) { item in
                    Button {
                        selectedTextColor = item
                        onChange()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(item.color)
                                .frame(width: 30, height: 30)

                            if selectedTextColor == item {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }
                        .overlay {
                            Circle()
                                .stroke(
                                    selectedTextColor == item
                                    ? ColorConstants.accent
                                    : ColorConstants.border,
                                    lineWidth: 1.5
                                )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var autoSaveCompactCard: some View {
        Button {
            isAutoSaveEnabled.toggle()
            onChange()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ColorConstants.accent)

                    Spacer()

                    Image(systemName: isAutoSaveEnabled ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isAutoSaveEnabled ? ColorConstants.success : ColorConstants.tertiaryText)
                }

                Text("notes.style.autosave")
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.primaryText)

                Text(isAutoSaveEnabled ? "notes.style.autosave.enabled" : "notes.style.autosave.disabled")
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.secondaryText)
                    .lineLimit(2)
            }
            .padding(12)
            .frame(width: 132, height: 104)
            .background(ColorConstants.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(ColorConstants.border, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
