//
//  FolderColor.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import SwiftUI

enum FolderColor: String, CaseIterable, Identifiable {
    case blue
    case purple
    case green
    case orange
    case red
    case pink
    case teal
    case indigo

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .blue:
            .blue
        case .purple:
            .purple
        case .green:
            .green
        case .orange:
            .orange
        case .red:
            .red
        case .pink:
            .pink
        case .teal:
            .teal
        case .indigo:
            .indigo
        }
    }

    static func color(for rawValue: String) -> Color {
        FolderColor(rawValue: rawValue)?.color ?? ColorConstants.accent
    }
}
