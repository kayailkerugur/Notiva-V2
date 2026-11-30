//
//  QuickAddMenuView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct QuickAddMenuView: View {
    let onSelect: (QuickAddAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

            ForEach(QuickAddAction.allCases) { action in
                Button {
                    onSelect(action)
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(iconColor(for: action).opacity(0.14))
                                .frame(width: 42, height: 42)

                            Image(systemName: action.icon)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(iconColor(for: action))
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(action.title)
                                .font(FontConstants.bodyMedium)
                                .foregroundStyle(ColorConstants.primaryText)

                            Text(action.subtitle)
                                .font(FontConstants.caption)
                                .foregroundStyle(ColorConstants.secondaryText)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(ColorConstants.tertiaryText)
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
        }
        .padding(20)
        .background(.clear)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("quickAdd.title")
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)

            Text("quickAdd.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .padding(.bottom, 4)
    }

    private func iconColor(for action: QuickAddAction) -> Color {
        switch action {
        case .note:
            ColorConstants.note
        case .taskList:
            ColorConstants.accent
        case .folder:
            ColorConstants.accent
        }
    }
}
