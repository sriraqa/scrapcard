//
//  DraftView.swift
//  scrapcard
//
//  Created by Sarah Qiao on 2026-08-06.
//

import SwiftUI

struct DraftView: View {
    @State private var card = ScrapCard()
    @State private var date = Date()
    @State private var selectedStickerID: PlacedSticker.ID?
    @State private var isLoading = false
    @State private var isSavingImage = false
    @State private var statusMessage: String?

    @State private var cardFrame = CGRect.zero
    @State private var keyboardOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 16) {
            header
            scaledCard
            CardActionsView(card: $card, onSave: saveImage)
        }
        .padding(.bottom, 72) // clears the tab bar
        .background {
            Color.background
                .onTapGesture {
                    selectedStickerID = nil
                    dismissKeyboard()
                }
        }
        .offset(y: -keyboardOffset)
        .ignoresSafeArea(.keyboard)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) {
            moveMessageAboveKeyboard($0)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeOut(duration: 0.25)) {
                keyboardOffset = 0
            }
        }
    }

    private var header: some View {
        HStack {
            IconButtonView(systemName: "arrow.left") {
                print("back")
            }

            Spacer()

            VStack(spacing: 2) {
                Text("Draft")
                    .font(.senRegular(size: 24))

                if let statusMessage {
                    Text(statusMessage)
                        .font(.senRegular(size: 14))
                        .foregroundStyle(Color.textPrimary)
                }
            }

            Spacer()

            IconButtonView(systemName: "checkmark", variant: .blue, isDisabled: isLoading) {
                saveDraft()
            }
        }
    }

    // The card keeps one layout and is scaled to the space available, so it matches the saved image
    private var scaledCard: some View {
        GeometryReader { geometry in
            let scale = min(
                1,
                geometry.size.width / ScrapCardView.size.width,
                geometry.size.height / ScrapCardView.size.height
            )

            ScrapCardView(date: date, card: $card, selectedStickerID: $selectedStickerID)
                .scaleEffect(scale)
                .frame(
                    width: ScrapCardView.size.width * scale,
                    height: ScrapCardView.size.height * scale
                )
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                    cardFrame = frame
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func moveMessageAboveKeyboard(_ notification: Notification) {
        guard let keyboard = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }

        // The message ends 500pt down the 575pt card
        let messageBottom = cardFrame.minY + keyboardOffset + cardFrame.height * 500 / ScrapCardView.size.height
        withAnimation(.easeOut(duration: 0.25)) {
            keyboardOffset = max(0, messageBottom + 12 - keyboard.minY)
        }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func saveImage() {
        guard !isSavingImage else { return }
        isSavingImage = true
        statusMessage = nil
        selectedStickerID = nil
        dismissKeyboard()

        Task {
            do {
                let data = try ScrapCardExporter.pngData(for: card, date: date)
                try await ScrapCardExporter.saveToPhotos(data)
                statusMessage = "Saved to Photos"
            } catch ScrapCardExporter.ExportError.photosAccessDenied {
                statusMessage = "Allow Photos access in Settings"
            } catch {
                statusMessage = "Failed to save"
                print(error)
            }

            isSavingImage = false
        }
    }

    private func saveDraft() {
        isLoading = true
        statusMessage = nil

        Task {
            do {
                let payload = ShareRequest(card: card, date: date)
                let response: ShareResponse = try await APIService.shared.request(
                    endpoint: "/share",
                    method: .POST,
                    body: payload
                )

                statusMessage = response.message
                print(response)
            } catch {
                statusMessage = "Failed to share"
                print(error)
            }

            isLoading = false
        }
    }
}

#Preview {
    DraftView()
}
