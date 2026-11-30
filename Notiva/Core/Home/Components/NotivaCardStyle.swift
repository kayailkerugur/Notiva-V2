//
//  NotivaCardStyle.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI

struct NotivaCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(ColorConstants.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(ColorConstants.border, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 6)
    }
}

extension View {
    func notivaCard() -> some View {
        modifier(NotivaCardStyle())
    }
}
