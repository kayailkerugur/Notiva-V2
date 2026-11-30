//
//  QuickAddAction.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

enum QuickAddAction: CaseIterable, Identifiable {
    case note
    case taskList
    case folder

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .note:
            String(localized: "quickAdd.note")
        case .taskList:
            String(localized: "quickAdd.taskList")
        case .folder:
            String(localized: "quickAdd.folder")
        }
    }

    var subtitle: String {
        switch self {
        case .note:
            String(localized: "quickAdd.note.subtitle")
        case .taskList:
            String(localized: "quickAdd.taskList.subtitle")
        case .folder:
            String(localized: "quickAdd.folder.subtitle")
        }
    }

    var icon: String {
        switch self {
        case .note:
            "note.text"
        case .taskList:
            "checklist"
        case .folder:
            "folder.fill"
        }
    }
}
