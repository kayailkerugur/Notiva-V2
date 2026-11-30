//
//  GlobalSearchResultType.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

enum GlobalSearchResultType {
    case note
    case task
    case taskList
    case folder

    var title: String {
        switch self {
        case .note:
            String(localized: "globalSearch.type.note")
        case .task:
            String(localized: "globalSearch.type.task")
        case .taskList:
            String(localized: "globalSearch.type.taskList")
        case .folder:
            String(localized: "globalSearch.type.folder")
        }
    }

    var icon: String {
        switch self {
        case .note:
            "note.text"
        case .task:
            "checkmark.circle"
        case .taskList:
            "checklist"
        case .folder:
            "folder.fill"
        }
    }
}
