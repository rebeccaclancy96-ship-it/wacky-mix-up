import SwiftUI

@main
struct WackyMixUpApp: App {
    @State private var store = GameStore()
    @State private var nav = Navigator()

    init() { WackyFont.register() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(nav)
                .preferredColorScheme(.dark)
        }
    }
}
