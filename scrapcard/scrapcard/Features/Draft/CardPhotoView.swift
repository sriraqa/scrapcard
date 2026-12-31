//
//  CardPhotoView.swift
//  scrapcard
//

import PhotosUI
import SwiftUI

struct CardPhotoView: View {
    @Binding var photo: UIImage?
    let onTap: () -> Void

    @State private var isPickerPresented = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var failed = false

    private var label: String {
        if failed { return "Can't open that file. Try another" }
        return photo == nil ? "Upload Photo" : "Change Photo"
    }

    var body: some View {
        // A tap gesture rather than a button, so dragging the photo still tilts the card
        content
            .contentShape(Rectangle())
            .onTapGesture {
                onTap()
                isPickerPresented = true
            }
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
            .photosPicker(isPresented: $isPickerPresented, selection: $pickerItem, matching: .images)
            .task(id: pickerItem) {
                await loadPhoto()
            }
    }

    @ViewBuilder
    private var content: some View {
        if let photo {
            Color.clear
                .overlay {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                }
                .overlay(alignment: .bottomTrailing) {
                    Text(label)
                        .font(.senRegular(size: 14))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.background, in: Capsule())
                        .padding(8)
                }
        } else {
            VStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 44, weight: .bold))
                Text(label)
                    .font(.senRegular(size: 16))
            }
            .foregroundStyle(Color("Primary"))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color("Primary"), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            }
        }
    }

    private func loadPhoto() async {
        guard let pickerItem else { return }

        // Only replace the current photo once the new one has loaded
        let data = try? await pickerItem.loadTransferable(type: Data.self)
        let image = await data.flatMap(UIImage.init(data:))?.resizedForCard()
        guard !Task.isCancelled else { return }

        if let image {
            photo = image
        }
        failed = image == nil
        self.pickerItem = nil // lets the same photo be picked again
    }
}

private extension UIImage {
    /// Shrinks large photos to what a saved card can show
    func resizedForCard() async -> UIImage? {
        let scale = min(1, 2400 / max(size.width, size.height))
        return await byPreparingThumbnail(
            ofSize: CGSize(width: size.width * scale, height: size.height * scale)
        )
    }
}
