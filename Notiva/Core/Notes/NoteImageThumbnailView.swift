//
//  NoteImageThumbnailView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 1.05.2026.
//

import SwiftUI

struct NoteImageThumbnailView: View {
    let fileName: String

    var body: some View {
        if let image = UIImage(contentsOfFile: imageURL.path) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 110, height: 110)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(ColorConstants.cardBackground)
                .frame(width: 110, height: 110)
                .overlay {
                    Image(systemName: "photo")
                        .foregroundStyle(ColorConstants.tertiaryText)
                }
        }
    }

    private var imageURL: URL {
        NoteImageStorage.imageURL(fileName: fileName)
    }
}
