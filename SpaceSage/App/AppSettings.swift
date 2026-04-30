import Foundation
import SwiftUI

final class AppSettings: ObservableObject {
    @AppStorage("design_style_preference") var stylePreference: String = "Modern, functional, calming"
    @AppStorage("has_completed_onboarding") var hasCompletedOnboarding: Bool = false

    @Published var apiKey: String = ""
    @Published var showingSettings: Bool = false

    init() {
        // API key lives in the macOS Keychain, not UserDefaults.
        apiKey = KeychainService.load() ?? ""
    }

    func saveAPIKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        apiKey = trimmed
        KeychainService.save(trimmed)
    }

    var hasAPIKey: Bool { !apiKey.trimmingCharacters(in: .whitespaces).isEmpty }
}
