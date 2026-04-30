import SwiftUI
import AppKit

struct BriefView: View {
    @EnvironmentObject var settings: AppSettings
    @ObservedObject var chat: ChatViewModel
    @State private var showingImporter = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header

                section("What kind of space is this?") {
                    SpaceTypeGrid(selection: $chat.brief.spaceType)
                }

                section("What do you want help with?") {
                    GoalsGrid(selection: $chat.brief.goals)
                }

                section("Photos of the space") {
                    PhotoTray(images: $chat.brief.images, onAdd: { showingImporter = true })
                }

                section("Dimensions or measurements (optional)") {
                    TextField(
                        "e.g. 8 ft wide × 6 ft deep × 9 ft tall, ceiling slopes on left",
                        text: $chat.brief.dimensions
                    )
                    .textFieldStyle(.roundedBorder)
                }

                section("Anything else SpaceSage should know?") {
                    TextEditor(text: $chat.brief.notes)
                        .frame(minHeight: 90)
                        .padding(8)
                        .background(Color(NSColor.textBackgroundColor))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.secondary.opacity(0.25))
                        )
                        .overlay(alignment: .topLeading) {
                            if chat.brief.notes.isEmpty {
                                Text("Budget, items you need to store, vibe you're going for, anything in the photos that's misleading…")
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 14)
                                    .allowsHitTesting(false)
                            }
                        }
                }

                Button {
                    chat.sendInitialBrief(apiKey: settings.apiKey, stylePreference: settings.stylePreference)
                } label: {
                    Label("Get design strategies", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!settings.hasAPIKey)

                if !settings.hasAPIKey {
                    Label("Add your Anthropic API key in Settings (⌘,) to begin.",
                          systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                        .font(.callout)
                }

                Spacer(minLength: 12)
            }
            .padding(28)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.image],
            allowsMultipleSelection: true
        ) { result in
            if case .success(let urls) = result {
                for url in urls {
                    if let img = NSImage(contentsOf: url) {
                        chat.brief.images.append(img)
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Design my space")
                .font(.system(size: 32, weight: .bold))
            Text("Share photos and a few details about your room, closet, or layout. SpaceSage analyzes the space and returns concrete strategies — including carpenter-ready specifications.")
                .foregroundStyle(.secondary)
                .font(.body)
        }
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline)
            content()
        }
    }
}

private struct SpaceTypeGrid: View {
    @Binding var selection: SpaceType
    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(SpaceType.allCases) { type in
                Button {
                    selection = type
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: type.icon)
                        Text(type.rawValue).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(selection == type ? Color.accentColor.opacity(0.18) : Color(NSColor.controlBackgroundColor))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(selection == type ? Color.accentColor : Color.secondary.opacity(0.25),
                                    lineWidth: selection == type ? 1.5 : 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct GoalsGrid: View {
    @Binding var selection: Set<DesignGoal>
    private let columns = [GridItem(.adaptive(minimum: 240), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(DesignGoal.allCases) { goal in
                let on = selection.contains(goal)
                Button {
                    if on { selection.remove(goal) } else { selection.insert(goal) }
                } label: {
                    HStack {
                        Image(systemName: on ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(on ? Color.accentColor : .secondary)
                        Text(goal.rawValue)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(on ? Color.accentColor.opacity(0.12) : Color(NSColor.controlBackgroundColor))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(on ? Color.accentColor : Color.secondary.opacity(0.25),
                                    lineWidth: on ? 1.5 : 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct PhotoTray: View {
    @Binding var images: [NSImage]
    let onAdd: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button(action: onAdd) {
                    VStack(spacing: 6) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 22))
                        Text("Add photos")
                            .font(.caption)
                    }
                    .frame(width: 110, height: 110)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color(NSColor.controlBackgroundColor))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(style: StrokeStyle(lineWidth: 1.2, dash: [4]))
                            .foregroundStyle(.secondary)
                    )
                }
                .buttonStyle(.plain)

                ForEach(Array(images.enumerated()), id: \.offset) { idx, img in
                    ZStack(alignment: .topTrailing) {
                        Image(nsImage: img)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 110, height: 110)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        Button {
                            images.remove(at: idx)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 18))
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.white, .black.opacity(0.6))
                        }
                        .buttonStyle(.plain)
                        .padding(4)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
}
