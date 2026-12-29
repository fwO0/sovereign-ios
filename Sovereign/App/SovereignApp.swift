import SwiftUI

@main
struct SovereignApp: App {
    @StateObject private var app = AppModel()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(app)
                .environmentObject(app.catalogStore)
                .environmentObject(app.wallet)
                .preferredColorScheme(.light)
        }
    }
}
