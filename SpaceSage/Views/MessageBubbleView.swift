import SwiftUI
import AppKit

struct MessageBubbleView: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            avatar
            VStack(alignment: .leading, spacing: 8) {
                Text(message.role == .user ? "You" : "SpaceSage")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                if !message.images.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(message.images.enumerated()), id: \.offset) { _, img in
                                Image(nsImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 140, height: 140)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                        }
                    }
                }

                if !message.text.isEmpty {
                    formattedText
                }

                if message.role == .assistant && !message.text.isEmpty {
                    HStack(spacing: 12) {
                        Button {
                            copyToPasteboard(message.text)
                        } label: {
                            Label("Copy", systemImage: "doc.on.doc")
                                .font(.caption)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.top, 2)
                }
            }
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var formattedText: some View {
        if let attributed = try? AttributedString(
            markdown: message.text,
            options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        ) {
            Text(attributed)
                .textSelection(.enabled)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Text(message.text)
                .textSelection(.enabled)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var avatar: some View {
        ZStack {
            Circle()
                .fill(message.role == .user
                      ? Color.gray.opacity(0.25)
                      : Color.accentColor.opacity(0.18))
                .frame(width: 30, height: 30)
            Image(systemName: message.role == .user ? "person.fill" : "sparkles")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(message.role == .user ? Color.primary : Color.accentColor)
        }
    }

    private func copyToPasteboard(_ text: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
    }
}
