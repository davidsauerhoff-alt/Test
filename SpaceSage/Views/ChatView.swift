import SwiftUI
import AppKit

struct ChatView: View {
    @EnvironmentObject var settings: AppSettings
    @ObservedObject var chat: ChatViewModel
    @State private var draft: String = ""
    @State private var attachedImages: [NSImage] = []
    @State private var showingImporter = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 18) {
                        ForEach(chat.messages) { message in
                            MessageBubbleView(message: message)
                                .id(message.id)
                        }
                        if chat.isStreaming, let last = chat.messages.last, last.role == .assistant, last.text.isEmpty {
                            TypingIndicator()
                        }
                    }
                    .padding(.horizontal, 28)
                    .padding(.vertical, 24)
                    .frame(maxWidth: 880)
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: chat.messages.last?.text) { _, _ in
                    if let last = chat.messages.last {
                        withAnimation(.easeOut(duration: 0.15)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            if let err = chat.errorMessage {
                Label(err, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.callout)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.08))
            }

            composer
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.image],
            allowsMultipleSelection: true
        ) { result in
            if case .success(let urls) = result {
                for url in urls {
                    if let img = NSImage(contentsOf: url) {
                        attachedImages.append(img)
                    }
                }
            }
        }
    }

    private var composer: some View {
        VStack(spacing: 8) {
            if !attachedImages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(attachedImages.enumerated()), id: \.offset) { idx, img in
                            ZStack(alignment: .topTrailing) {
                                Image(nsImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                Button {
                                    attachedImages.remove(at: idx)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .symbolRenderingMode(.palette)
                                        .foregroundStyle(.white, .black.opacity(0.6))
                                }
                                .buttonStyle(.plain)
                                .padding(2)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
            }

            HStack(alignment: .bottom, spacing: 8) {
                Button { showingImporter = true } label: {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 18))
                }
                .buttonStyle(.plain)
                .padding(.bottom, 6)
                .help("Attach more photos")

                ZStack(alignment: .topLeading) {
                    if draft.isEmpty {
                        Text("Ask a follow-up — refine the layout, ask for shelf specs, request alternative styles…")
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft)
                        .frame(minHeight: 36, maxHeight: 140)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .scrollContentBackground(.hidden)
                }
                .background(Color(NSColor.textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.secondary.opacity(0.25))
                )

                Button {
                    let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !text.isEmpty else { return }
                    chat.sendFollowUp(text, images: attachedImages, apiKey: settings.apiKey, stylePreference: settings.stylePreference)
                    draft = ""
                    attachedImages = []
                } label: {
                    Image(systemName: chat.isStreaming ? "ellipsis" : "arrow.up.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(.tint)
                }
                .buttonStyle(.plain)
                .disabled(chat.isStreaming || draft.trimmingCharacters(in: .whitespaces).isEmpty)
                .padding(.bottom, 2)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
            .padding(.top, 4)
        }
        .background(.thinMaterial)
        .overlay(
            Rectangle().frame(height: 0.5).foregroundStyle(Color.secondary.opacity(0.3)),
            alignment: .top
        )
    }
}

private struct TypingIndicator: View {
    @State private var pulse = false
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { i in
                Circle()
                    .fill(Color.secondary)
                    .frame(width: 6, height: 6)
                    .scaleEffect(pulse ? 1 : 0.6)
                    .animation(.easeInOut(duration: 0.6).repeatForever().delay(Double(i) * 0.15),
                               value: pulse)
            }
        }
        .padding(.leading, 4)
        .onAppear { pulse = true }
    }
}
