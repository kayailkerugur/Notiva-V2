//
//  NoteImageStorage.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 1.05.2026.
//

import Foundation
import UIKit
import PhotosUI

enum NoteImageStorage {
    static func imageURL(fileName: String) -> URL {
        documentsDirectory.appendingPathComponent(fileName)
    }

    static func saveImage(data: Data) throws -> String {
        let fileName = "\(UUID().uuidString).jpg"
        let url = imageURL(fileName: fileName)
        try data.write(to: url)
        return fileName
    }

    static func deleteImage(fileName: String) {
        let url = imageURL(fileName: fileName)
        try? FileManager.default.removeItem(at: url)
    }

    private static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
