//
//  StickerView.swift
//  scrapcard
//

import SwiftUI

/// Drag to move, tap to select, then use the x to delete
struct StickerView: View {
    static let size: CGFloat = 48

    @Binding var sticker: PlacedSticker
    let isSelected: Bool
    let cardSize: CGSize
    let coordinateSpace: String
    let dragThreshold: CGFloat
    let onSelect: () -> Void
    let onDelete: () -> Void

    @State private var dragStart: CGPoint?

    private var name: String {
        ScrapcardAssets.displayName(for: sticker.name)
    }

    var body: some View {
        Image(sticker.name)
            .resizable()
            .scaledToFit()
            .frame(width: Self.size, height: Self.size)
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color("Primary"), lineWidth: 2)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onSelect)
            .gesture(moveGesture)
            .accessibilityElement()
            .accessibilityLabel("\(name) sticker")
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    deleteButton
                }
            }
    }

    private var deleteButton: some View {
        Button(action: onDelete) {
            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.background)
                .frame(width: 24, height: 24)
                .background(Color("Primary"), in: Circle())
                .padding(6)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .offset(x: 18, y: -18)
        .accessibilityLabel("Delete \(name) sticker")
    }

    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: dragThreshold, coordinateSpace: .named(coordinateSpace))
            .onChanged { value in
                let start = dragStart ?? CGPoint(x: sticker.x, y: sticker.y)
                dragStart = start

                // Keep the whole sticker on the card
                let marginX = Self.size / cardSize.width / 2
                let marginY = Self.size / cardSize.height / 2
                sticker.x = min(max(start.x + value.translation.width / cardSize.width, marginX), 1 - marginX)
                sticker.y = min(max(start.y + value.translation.height / cardSize.height, marginY), 1 - marginY)
            }
            .onEnded { _ in
                dragStart = nil
            }
    }
}
