//
//  ScrapCardView.swift
//  scrapcard
//
//  Created by Sarah Qiao on 2025-08-31.
//

import SwiftUI

struct ScrapCardView: View {
    static let size = CGSize(width: 363, height: 575)
    static let padding: CGFloat = 24
    static let contentWidth = size.width - padding * 2

    private static let coordinateSpace = "scrapCard"
    private static let dragThreshold: CGFloat = 4

    @State private var vertical = 0.0
    @State private var horizontal = 0.0

    let date: Date

    @Binding var card: ScrapCard
    @Binding var selectedStickerID: PlacedSticker.ID?

    /// Draws a flat, non-interactive card for saving as an image
    var isSnapshot = false

    @FocusState private var textFieldFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if isSnapshot {
            cardFace
        } else {
            cardFace
                .shadow(color: .black.opacity(0.1), radius: 3, x: -2, y: 4)
                .coordinateSpace(.named(Self.coordinateSpace))
                .rotation3DEffect(.degrees(-vertical), axis: (x: 1, y: 0, z: 0))
                .rotation3DEffect(.degrees(-horizontal), axis: (x: 0, y: 1, z: 0))
                .gesture(cardTiltGesture)
                .onChange(of: card.text) { oldText, newText in
                    limitText(from: oldText, to: newText)
                }
                .onChange(of: textFieldFocused) { _, isFocused in
                    if isFocused {
                        selectedStickerID = nil
                    } else {
                        trimText()
                    }
                }
        }
    }

    private var cardFace: some View {
        VStack(spacing: 16) {
            cardImage
            metadataRow
            message
            Spacer(minLength: 0)
            watermark
        }
        .padding(Self.padding)
        .frame(width: Self.size.width, height: Self.size.height)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .overlay { stickerLayer }
        .foregroundStyle(Color.textPrimary)
    }

    @ViewBuilder
    private var cardImage: some View {
        Group {
            if isSnapshot {
                Color("DarkerBackground")
                    .overlay {
                        if let photo = card.photo {
                            Image(uiImage: photo)
                                .resizable()
                                .scaledToFill()
                        }
                    }
            } else {
                CardPhotoView(photo: $card.photo) {
                    selectedStickerID = nil
                    textFieldFocused = false
                }
            }
        }
        .frame(width: Self.contentWidth, height: Self.contentWidth * 3 / 4)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var metadataRow: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(date.formattedMMddyyyy())
                    .font(.senRegular(size: 20))
                Line()
            }

            stamp
                .frame(width: 64, height: 64)
        }
    }

    @ViewBuilder
    private var stamp: some View {
        if let character = card.character {
            Image(ScrapcardAssets.stampImage)
                .resizable()
                .scaledToFit()
                .overlay {
                    Image(character)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                }
                .accessibilityElement()
                .accessibilityLabel("\(ScrapcardAssets.displayName(for: character)) stamp")
        } else {
            Rectangle()
                .stroke(Color.textPrimary, lineWidth: 1)
        }
    }

    private var message: some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: 23) {
                ForEach(0..<ScrapCardMessage.maxLines, id: \.self) { _ in
                    Line()
                        .padding([.top, .bottom], 4)
                }
            }
            .padding(.top, 28)

            if isSnapshot {
                savedMessage
            } else {
                textEditor
            }
        }
        .frame(height: 144, alignment: .top)
    }

    // Text editors can't be drawn into an image, so place each line by hand
    private var savedMessage: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(ScrapCardMessage.lines(in: card.text).enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(.senRegular(size: 20))
                    .fixedSize()
                    .frame(height: ScrapCardMessage.lineHeight)
            }
        }
        .padding(.top, 4)
        .padding(.leading, ScrapCardMessage.inset)
    }

    private var textEditor: some View {
        TextEditor(text: $card.text)
            .transparentScrolling()
            .scrollDisabled(true)
            .lineSpacing(8)
            .font(.senRegular(size: 20))
            .focused($textFieldFocused)
            .textInputAutocapitalization(.never)
            .disableAutocorrection(true)
            .accessibilityLabel("Scrap card message")
            .background(alignment: .topLeading) {
                if card.text.isEmpty {
                    Text("Write your scrapcard entry...")
                        .font(.senRegular(size: 20))
                        .opacity(0.6)
                        .padding(.top, 8)
                        .padding(.leading, ScrapCardMessage.inset)
                        .accessibilityHidden(true)
                }
            }
    }

    private var watermark: some View {
        Text("SCRAPCARD")
            .font(.senRegular(size: 14))
    }

    private var stickerLayer: some View {
        ForEach($card.stickers) { $sticker in
            let isSelected = !isSnapshot && sticker.id == selectedStickerID

            StickerView(
                sticker: $sticker,
                isSelected: isSelected,
                cardSize: Self.size,
                coordinateSpace: Self.coordinateSpace,
                dragThreshold: Self.dragThreshold,
                onSelect: {
                    textFieldFocused = false
                    selectedStickerID = sticker.id
                },
                onDelete: {
                    let id = sticker.id
                    selectedStickerID = nil
                    card.stickers.removeAll { $0.id == id }
                }
            )
            .position(x: sticker.x * Self.size.width, y: sticker.y * Self.size.height)
            .zIndex(isSelected ? 1 : 0)
        }
    }

    private var cardTiltGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { value in
                if hypot(value.translation.width, value.translation.height) >= Self.dragThreshold {
                    textFieldFocused = false
                }

                withAnimation(reduceMotion ? nil : .default) {
                    vertical = min(max(Double(value.translation.height / 20), -20), 20)
                    horizontal = min(max(Double(value.translation.width / 20), -15), 15)
                }
            }
            .onEnded { value in
                if hypot(value.translation.width, value.translation.height) < Self.dragThreshold {
                    textFieldFocused = false
                    selectedStickerID = nil
                }

                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.5)) {
                    vertical = 0
                    horizontal = 0
                }
            }
    }

    private func limitText(from oldText: String, to newText: String) {
        let isBlank = newText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let limitedText = isBlank ? "" : ScrapCardMessage.trimToFit(newText, replacing: oldText)
        if limitedText != newText {
            card.text = limitedText
        }
    }

    private func trimText() {
        card.text = card.text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension View {
    @ViewBuilder
    func transparentScrolling() -> some View {
        if #available(iOS 16.0, *) {
            scrollContentBackground(.hidden)
        } else {
            onAppear {
                UITextView.appearance().backgroundColor = .clear
            }
        }
    }
}

#Preview {
    @Previewable @State var card = ScrapCard(
        character: ScrapcardAssets.characterImages[0],
        stickers: [PlacedSticker(name: ScrapcardAssets.stickerImages[0])]
    )
    @Previewable @State var selectedStickerID: PlacedSticker.ID?

    ScrapCardView(date: Date(), card: $card, selectedStickerID: $selectedStickerID)
}
