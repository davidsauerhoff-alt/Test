import SwiftUI

struct ContentView: View {
    @EnvironmentObject var settings: AppSettings
    @StateObject private var chat = ChatViewModel()

    var body: some View {
        ZStack {
            if !settings.hasCompletedOnboarding {
                OnboardingView()
            } else if chat.messages.isEmpty {
                BriefView(chat: chat)
            } else {
                ChatView(chat: chat)
            }
        }
        .background(Color(NSColor.windowBackgroundColor))
        .sheet(isPresented: $settings.showingSettings) {
            SettingsView()
        }
        .toolbar {
            if settings.hasCompletedOnboarding {
                ToolbarItem(placement: .navigation) {
                    HStack(spacing: 8) {
                        Image(systemName: "house.lodge.fill")
                            .foregroundStyle(.tint)
                        Text("SpaceSage").font(.headline)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        settings.showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .help("Settings")
                }
                if !chat.messages.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            chat.reset()
                        } label: {
                            Image(systemName: "plus.circle")
                        }
                        .help("New design session")
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView().environmentObject(AppSettings())
}
