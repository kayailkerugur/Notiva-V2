//
//  GlobalSearchResult.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 30.04.2026.
//

import Foundation

struct GlobalSearchResult: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let type: GlobalSearchResultType
    let date: Date
    let note: Note?
    let task: TaskItem?
    let taskList: TaskList?
    let folder: Folder?
    let score: Int
}
