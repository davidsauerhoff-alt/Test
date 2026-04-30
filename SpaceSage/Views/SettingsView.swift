import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) var dismiss
    @State private var draftKey: String = ""
    @State private var draftStyle: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Settings").font(.title2.bold())
                Spacer()
                Button("Done") { save() }
                    .keyboardShortcut(.defaultAction)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Anthropic API key").font(.headline)
                Text("Get one at console.anthropic.com → API Keys. The key is stored securely in the macOS Keychain — never written to disk or sent anywhere except the Anthropic API.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                SecureField("sk-ant-…", text: $draftKey)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Default style preference").font(.headline)
                Text("This is sent with every request so SpaceSage tailors aesthetic recommendations.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("Modern, functional, calming, warm woods, matte black hardware…",
                          text: $draftStyle)
                    .textFieldStyle(.roundedBorder)
            }

            Spacer()

            Text("Powered by claude-opus-4-7 with vision.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(width: 480, height: 360)
        .onAppear {
            draftKey = settings.apiKey
            draftStyle = settings.stylePreference
        }
    }

    private func save() {
        settings.saveAPIKey(draftKey)
        settings.stylePreference = draftStyle.trimmingCharacters(in: .whitespacesAndNewlines)
        dismiss()
    }
}
