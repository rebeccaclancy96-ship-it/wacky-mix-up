import SwiftUI

struct RootView: View {
    @Environment(Navigator.self) private var nav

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
    }
}
