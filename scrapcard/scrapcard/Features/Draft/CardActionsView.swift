//
//  CardActionsView.swift
//  scrapcard
//

import SwiftUI

struct CardActionsView: View {
    @Binding var card: ScrapCard
    let onSave: () -> Void

    @State private var isStickerPickerPresented = false
    @State private var isStampPickerPresented = false

    private let columns = Array(repeating: GridItem(.fixed(56), spacing: 8), count: 3)

    var body: some View {
        HStack(spacing: 16) {
            ActionButton(label: "Save", action: onSave) {
                Image(systemName: "arrow.down.to.line")
                    .font(.system(size: 24, weight: .bold))
            }

            ActionButton(label: "Stickers") {
                isStickerPickerPresented = true
            } icon: {
                Image(ScrapcardAssets.stickerBoxImage)
                    .resizable()
                    .scaledToFit()
            }
            .popover(isPresented: $isStickerPickerPresented) {
                picker { stickerOptions }
            }

            ActionButton(label: "Stamps") {
                isStampPickerPresented = true
            } icon: {
                Image(ScrapcardAssets.stampImage)
                    .resizable()
                    .scaledToFit()
            }
            .popover(isPresented: $isStampPickerPresented) {
                picker { stampOptions }
            }
        }
    }

    private func picker(@ViewBuilder options: () -> some View) -> some View {
        LazyVGrid(columns: columns, spacing: 8, content: options)
            .fixedSize()
            .padding(12)
            .presentationCompactAdaptation(.popover)
            .presentationBackground(.white)
    }

    private var stickerOptions: some View {
        ForEach(ScrapcardAssets.stickerImages, id: \.self) { name in
            PickerOption(label: ScrapcardAssets.displayName(for: name)) {
                card.stickers.append(PlacedSticker(name: name))
            } icon: {
                Image(name)
                    .resizable()
                    .scaledToFit()
            }
        }
    }

    @ViewBuilder
    private var stampOptions: some View {
        PickerOption(label: "No character", isSelected: card.character == nil) {
            card.character = nil
        } icon: {
            Image(systemName: "nosign")
                .font(.system(size: 28))
        }

        ForEach(ScrapcardAssets.characterImages, id: \.self) { name in
            PickerOption(
                label: ScrapcardAssets.displayName(for: name),
                isSelected: card.character == name
            ) {
                card.character = name
            } icon: {
                Image(name)
                    .resizable()
                    .scaledToFit()
            }
        }
    }
}

private struct ActionButton<Icon: View>: View {
    let label: String
    let action: () -> Void
    @ViewBuilder let icon: () -> Icon

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                icon()
                    .padding(8)
                    .frame(width: 64, height: 64)
                    .background(Color("DarkestBackground"), in: RoundedRectangle(cornerRadius: 8))
                Text(label)
                    .font(.senRegular(size: 14))
            }
            .foregroundStyle(Color.textPrimary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

private struct PickerOption<Icon: View>: View {
    let label: String
    var isSelected = false
    let action: () -> Void
    @ViewBuilder let icon: () -> Icon

    var body: some View {
        Button(action: action) {
            icon()
                .padding(8)
                .frame(width: 56, height: 56)
                .background(
                    isSelected ? Color("DarkestBackground") : .clear,
                    in: RoundedRectangle(cornerRadius: 8)
                )
                .overlay {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(Color("Primary"), lineWidth: 2)
                    }
                }
                .contentShape(Rectangle())
                .foregroundStyle(Color.textPrimary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
