import SwiftUI

@main
struct SpaceSageApp: App {
    @StateObject private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .frame(minWidth: 900, minHeight: 700)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Settings…") { settings.showingSettings = true }
                    .keyboardShortcut(",", modifiers: .command)
            }
        }
    }
}
