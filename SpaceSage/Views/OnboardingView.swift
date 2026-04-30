import SwiftUI
import AppKit

struct OnboardingView: View {
    @EnvironmentObject var settings: AppSettings
    @State private var step: Int = 0
    @State private var draftKey: String = ""
    @State private var draftStyle: String = ""

    private let totalSteps = 4

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch step {
                case 0: welcomeStep
                case 1: getKeyStep
                case 2: pasteKeyStep
                default: stylePreferenceStep
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 48)

            footer
        }
        .background(
            LinearGradient(
                colors: [
                    Color.accentColor.opacity(0.10),
                    Color(NSColor.windowBackgroundColor)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .onAppear {
            draftKey = settings.apiKey
            draftStyle = settings.stylePreference
        }
    }

    // MARK: - Steps

    private var welcomeStep: some View {
        VStack(spacing: 18) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.18))
                    .frame(width: 96, height: 96)
                Image(systemName: "house.lodge.fill")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(.tint)
            }
            Text("Welcome to SpaceSage")
                .font(.system(size: 32, weight: .bold))
            Text("Share photos of any room, closet, or layout. SpaceSage analyzes the space and returns concrete design strategies — including carpenter-ready measurements for shelves and drawers.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 540)
            Spacer()
        }
    }

    private var getKeyStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer(minLength: 0)
            stepHeader(
                icon: "key.horizontal.fill",
                title: "Get an Anthropic API key",
                subtitle: "SpaceSage uses Claude — Anthropic's AI — to do the analysis. You'll need a free account and a tiny amount of credit (typical analyses cost a few cents)."
            )

            instructionRow(number: "1", text: "Open the Anthropic console and sign up or log in.")
            instructionRow(number: "2", text: "Go to **Plans & Billing** and add $5 in credits — that's enough for dozens of design sessions.")
            instructionRow(number: "3", text: "Open **API Keys** in the sidebar, click **Create Key**, give it a name like \"SpaceSage\", and copy the key. It starts with `sk-ant-`.")

            Button {
                if let url = URL(string: "https://console.anthropic.com/") {
                    NSWorkspace.shared.open(url)
                }
            } label: {
                Label("Open console.anthropic.com", systemImage: "arrow.up.right.square")
                    .font(.headline)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 6)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.top, 4)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: 620)
    }

    private var pasteKeyStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer(minLength: 0)
            stepHeader(
                icon: "lock.shield.fill",
                title: "Paste your API key",
                subtitle: "The key is stored in the macOS Keychain on this Mac only. It's never written to disk or sent anywhere except directly to Anthropic when you ask SpaceSage a question."
            )

            VStack(alignment: .leading, spacing: 6) {
                Text("API key").font(.subheadline.weight(.medium))
                SecureField("sk-ant-…", text: $draftKey)
                    .textFieldStyle(.roundedBorder)
                    .controlSize(.large)
            }

            if !draftKey.isEmpty && !draftKey.hasPrefix("sk-ant-") {
                Label("Anthropic keys start with \"sk-ant-\". Double-check you copied the whole thing.",
                      systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.callout)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: 540)
    }

    private var stylePreferenceStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer(minLength: 0)
            stepHeader(
                icon: "paintpalette.fill",
                title: "Your aesthetic (optional)",
                subtitle: "Tell SpaceSage what style you gravitate toward. It will weave this into every recommendation. You can change it any time in Settings."
            )

            VStack(alignment: .leading, spacing: 6) {
                Text("Style preference").font(.subheadline.weight(.medium))
                TextField("e.g. Warm woods, matte black hardware, calm and uncluttered",
                          text: $draftStyle)
                    .textFieldStyle(.roundedBorder)
                    .controlSize(.large)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: 540)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            // Progress dots
            HStack(spacing: 6) {
                ForEach(0..<totalSteps, id: \.self) { i in
                    Circle()
                        .fill(i == step ? Color.accentColor : Color.secondary.opacity(0.3))
                        .frame(width: 7, height: 7)
                }
            }

            Spacer()

            if step > 0 {
                Button("Back") { step -= 1 }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
            }

            Button(primaryButtonLabel) { advance() }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
                .disabled(primaryButtonDisabled)
        }
        .padding(24)
        .background(.ultraThinMaterial)
    }

    private var primaryButtonLabel: String {
        switch step {
        case 0: return "Get started"
        case 1: return "I have my key"
        case 2: return "Continue"
        default: return "Start designing"
        }
    }

    private var primaryButtonDisabled: Bool {
        step == 2 && draftKey.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func advance() {
        if step == 2 {
            settings.saveAPIKey(draftKey)
        }
        if step == totalSteps - 1 {
            settings.stylePreference = draftStyle.trimmingCharacters(in: .whitespacesAndNewlines)
            settings.hasCompletedOnboarding = true
        } else {
            step += 1
        }
    }

    // MARK: - Helpers

    private func stepHeader(icon: String, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.tint)
            Text(title)
                .font(.system(size: 26, weight: .bold))
            Text(subtitle)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func instructionRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color.accentColor))

            // Render simple **bold** spans inline.
            (try? Text(AttributedString(markdown: text)))
                .map { $0 }
                ?? Text(text)
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppSettings())
        .frame(width: 900, height: 700)
}
