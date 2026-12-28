import SwiftUI

@main
struct SuryaSiddhantaApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(appState)
                .preferredColorScheme(appState.theme == .observatory ? .dark : .light)
        }
    }
}
