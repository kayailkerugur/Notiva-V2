//
//  NoteTextStyle.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 1.05.2026.
//

import Foundation
import SwiftUI

enum NoteTextStyle: String, CaseIterable, Identifiable, Codable {
    case regular
    case serif
    case rounded
    case mono

    var id: String { rawValue }

    var title: String {
        switch self {
        case .regular:
            String(localized: "notes.style.regular")
        case .serif:
            String(localized: "notes.style.serif")
        case .rounded:
            String(localized: "notes.style.rounded")
        case .mono:
            String(localized: "notes.style.mono")
        }
    }

    var fontName: Font {
        switch self {
        case .regular:
            FontConstants.body
        case .serif:
            .system(size: 17, design: .serif)
        case .rounded:
            .system(size: 17, design: .rounded)
        case .mono:
            .system(size: 16, design: .monospaced)
        }
    }
}
