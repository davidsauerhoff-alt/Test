import Foundation
import AppKit
import SwiftUI

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var brief = DesignBrief()
    @Published var isStreaming = false
    @Published var errorMessage: String?

    private var streamingTask: Task<Void, Never>?

    func sendInitialBrief(apiKey: String, stylePreference: String) {
        let text = brief.compose()
        let images = brief.images
        send(text: text, images: images, apiKey: apiKey, stylePreference: stylePreference)
    }

    func sendFollowUp(_ text: String, images: [NSImage] = [], apiKey: String, stylePreference: String) {
        send(text: text, images: images, apiKey: apiKey, stylePreference: stylePreference)
    }

    func reset() {
        streamingTask?.cancel()
        streamingTask = nil
        messages.removeAll()
        brief = DesignBrief()
        errorMessage = nil
        isStreaming = false
    }

    private func send(text: String, images: [NSImage], apiKey: String, stylePreference: String) {
        guard !isStreaming else { return }
        errorMessage = nil

        let userMessage = ChatMessage(role: .user, text: text, images: images, timestamp: Date())
        messages.append(userMessage)

        var assistant = ChatMessage(role: .assistant, text: "", images: [], timestamp: Date())
        messages.append(assistant)
        let assistantID = assistant.id

        let history = Array(messages.dropLast(2))
        isStreaming = true

        streamingTask = Task { [weak self] in
            guard let self else { return }
            do {
                try await ClaudeService.shared.streamReply(
                    history: history,
                    newUserText: text,
                    newImages: images,
                    stylePreference: stylePreference,
                    apiKey: apiKey
                ) { delta in
                    Task { @MainActor in
                        if let idx = self.messages.firstIndex(where: { $0.id == assistantID }) {
                            self.messages[idx].text += delta
                        }
                    }
                }
            } catch {
                self.errorMessage = error.localizedDescription
                if let idx = self.messages.firstIndex(where: { $0.id == assistantID }),
                   self.messages[idx].text.isEmpty {
                    self.messages.remove(at: idx)
                }
            }
            self.isStreaming = false
        }
    }
}
