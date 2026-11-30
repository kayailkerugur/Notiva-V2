//
//  Int.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 28.04.2026.
//

import Foundation

extension Int: @retroactive Identifiable {
    public var id: Int { self }
}
