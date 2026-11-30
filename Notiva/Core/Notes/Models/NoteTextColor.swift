//
//  NoteTextColor.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 1.05.2026.
//

import SwiftUI

enum NoteTextColor: String, CaseIterable, Identifiable, Codable {
    case primary
    case blue
    case purple
    case green
    case orange
    case red

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .primary:
            ColorConstants.primaryText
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
        }
    }
}
