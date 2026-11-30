//
//  CalendarItemRowView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

struct CalendarItemRowView: View {
    let item: CalendarDayItem
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 38, height: 38)
                
                Image(systemName: item.type.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(iconColor)
            }
            
            HStack(spacing: 6) {
                Text(item.type.title)
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.secondaryText)

                Text("•")
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)

                Text(item.date.formatted(date: .abbreviated, time: .omitted))
                    .font(FontConstants.caption)
                    .foregroundStyle(ColorConstants.tertiaryText)

                if item.isOverdue {
                    Text("•")
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.tertiaryText)

                    Text("calendar.item.overdue")
                        .font(FontConstants.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(ColorConstants.danger.opacity(0.15))
                        .foregroundStyle(ColorConstants.danger)
                        .clipShape(Capsule())
                }
            }
            
            Spacer()
            
            if item.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(ColorConstants.success)
            }
        }
        .padding(16)
        .notivaCard()
    }
    
    private var iconColor: Color {
        if item.isOverdue {
            return ColorConstants.danger
        }
        
        switch item.type {
        case .task:
            return item.isCompleted ? ColorConstants.success : ColorConstants.warning
        case .taskList:
            return ColorConstants.accent
        }
    }
}
