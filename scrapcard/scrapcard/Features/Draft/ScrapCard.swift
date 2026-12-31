//
//  ScrapCard.swift
//  scrapcard
//

import UIKit

struct ScrapCard {
    var text = ""
    var photo: UIImage?
    var character: String?
    var stickers: [PlacedSticker] = []
}

struct PlacedSticker: Identifiable {
    let id = UUID()
    let name: String

    /// Center of the sticker as a fraction of the card's width and height
    var x = 0.5
    var y = 0.5
}

/// Lays out the message the way the card's text editor does, so wrapped lines count towards the limit
enum ScrapCardMessage {
    static let maxLines = 4
    static let lineHeight: CGFloat = 32
    static let inset: CGFloat = 5

    static func lines(in text: String) -> [String] {
        let font = UIFont(name: "Sen-Regular", size: 20) ?? .systemFont(ofSize: 20)
        let storage = NSTextStorage(string: text, attributes: [.font: font])
        let layoutManager = NSLayoutManager()
        let container = NSTextContainer(
            size: CGSize(width: ScrapCardView.contentWidth, height: .greatestFiniteMagnitude)
        )
        container.lineFragmentPadding = inset
        layoutManager.addTextContainer(container)
        storage.addLayoutManager(layoutManager)

        var lines: [String] = []
        let glyphs = layoutManager.glyphRange(for: container)
        layoutManager.enumerateLineFragments(forGlyphRange: glyphs) { _, _, _, glyphRange, _ in
            let range = layoutManager.characterRange(forGlyphRange: glyphRange, actualGlyphRange: nil)
            lines.append((text as NSString).substring(with: range).trimmingCharacters(in: .newlines))
        }

        // A trailing line break starts a new, empty line
        if layoutManager.extraLineFragmentTextContainer != nil {
            lines.append("")
        }
        return lines
    }

    static func fits(_ text: String) -> Bool {
        lines(in: text).count <= maxLines
    }

    /// Shortens the text that was just added until everything fits on the ruled lines
    static func trimToFit(_ newText: String, replacing oldText: String) -> String {
        guard !fits(newText) else { return newText }

        let new = Array(newText)
        let old = Array(oldText)
        let shortest = min(new.count, old.count)
        var prefix = 0
        while prefix < shortest, new[prefix] == old[prefix] { prefix += 1 }
        var suffix = 0
        while suffix < shortest - prefix, new[new.count - 1 - suffix] == old[old.count - 1 - suffix] {
            suffix += 1
        }

        let after = String(new[(new.count - suffix)...])
        let keeping = { (length: Int) in String(new[..<length]) + after }

        // Binary search for the most added text that fits, so long pastes stay fast
        var low = prefix
        var high = new.count - suffix
        while low < high {
            let middle = (low + high + 1) / 2
            if fits(keeping(middle)) {
                low = middle
            } else {
                high = middle - 1
            }
        }

        let trimmed = keeping(low)
        return fits(trimmed) ? trimmed : oldText
    }
}
