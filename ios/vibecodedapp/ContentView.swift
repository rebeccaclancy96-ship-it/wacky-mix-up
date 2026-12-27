import SwiftUI

struct RootView: View {
    @Environment(Navigator.self) private var nav
    @Environment(GameStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.path) {
            HomeView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .lab(let prefill): LabView(prefill: prefill)
                    case .reveal(let id, let isNew): RevealView(recipeID: id, isNew: isNew)
                    case .collection: CollectionView()
                    case .detail(let id): CreatureDetailView(recipeID: id)
                    case .playground: PlaygroundView()
                    case .dressUp: DressUpView()
                    case .settings: SettingsView()
                    case .howToPlay: HowToPlayView()
                    case .legendaryLab: LegendaryLabView()
                    case .legendaryReveal(let isFirst): LegendaryRevealView(isFirst: isFirst)
                    }
                }
        }
        .tint(.wkSun)
        .onChange(of: store.musicOn && scenePhase == .active, initial: true) { _, playing in
            SoundPlayer.shared.setMusic(playing: playing)
        }
    }
}
