//
//  ScrapCardExporter.swift
//  scrapcard
//

import Photos
import SwiftUI

enum ScrapCardExporter {
    enum ExportError: Error {
        case renderFailed
        case photosAccessDenied
    }

    /// Draws the card as a PNG at three times its size
    @MainActor
    static func pngData(for card: ScrapCard, date: Date) throws -> Data {
        let renderer = ImageRenderer(
            content: ScrapCardView(
                date: date,
                card: .constant(card),
                selectedStickerID: .constant(nil),
                isSnapshot: true
            )
        )
        renderer.scale = 3

        guard let data = renderer.uiImage?.pngData() else {
            throw ExportError.renderFailed
        }
        return data
    }

    static func saveToPhotos(_ data: Data) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw ExportError.photosAccessDenied
        }

        try await PHPhotoLibrary.shared().performChanges {
            PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
        }
    }
}
