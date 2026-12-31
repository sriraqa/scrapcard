//
//  ShareModels.swift
//  scrapcard
//
//  Created by Sarah Qiao on 2026-08-23.
//

import Foundation

struct ShareRequest: Encodable {
    let text: String
    let date: Date
    let stamp: String?
    let stickers: [ShareSticker]

    init(card: ScrapCard, date: Date) {
        text = card.text
        self.date = date
        stamp = card.character
        stickers = card.stickers.map { ShareSticker(name: $0.name, x: $0.x, y: $0.y) }
    }
}

struct ShareSticker: Encodable {
    let name: String

    /// Center of the sticker as a fraction of the card's width and height
    let x: Double
    let y: Double
}

struct ShareResponse: Decodable {
    let success: Bool
    let message: String
}
