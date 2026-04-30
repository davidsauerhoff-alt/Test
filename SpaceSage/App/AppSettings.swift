import Foundation
import SwiftUI

final class AppSettings: ObservableObject {
    @AppStorage("anthropic_api_key") var apiKey: String = ""
    @AppStorage("design_style_preference") var stylePreference: String = "Modern, functional, calming"
    @Published var showingSettings: Bool = false

    var hasAPIKey: Bool { !apiKey.trimmingCharacters(in: .whitespaces).isEmpty }
}
