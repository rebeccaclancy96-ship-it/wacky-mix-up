import SwiftUI

struct RevealView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    let recipeID: String
    let isNew: Bool

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var shown = false
    @State private var rays = false
    private let catalogue = Catalogue.shared

    var body: some View {
        ZStack {
            ScreenBackground(name: "collection")
            if store.isUnlocked(recipeID), let r = catalogue.recipes[recipeID] {
                let big = sizeClass == .regular
                VStack(spacing: big ? 22 : 10) {
                    OutlinedText(text: isNew ? "New Creature Discovered!" : "Look who's back!",
                                 size: big ? 40 : 28, fill: .wkSun, width: 3)
                        .padding(.top, big ? 24 : 8)
                    ZStack {
                        Circle().fill(RadialGradient(colors: [Color.white.opacity(0.85), Color.wkMagenta.opacity(0.0)],
                                                     center: .center, startRadius: 10, endRadius: big ? 350 : 190))
                            .frame(width: big ? 700 : 380, height: big ? 700 : 380)
                            .scaleEffect(rays ? 1.06 : 0.94)
                        CreatureView(recipe: r, outfit: store.outfit(for: r.id), size: big ? 520 : 280, sparkles: true)
                            .scaleEffect(shown ? 1 : 0.2)
                            .rotationEffect(.degrees(shown ? 0 : -18))
                    }
                    .frame(height: big ? 540 : 290)

                    card(r)
                    Spacer(minLength: 0)
                    actions(r)
                }
                .padding(.horizontal, 18)
                .frame(maxWidth: big ? 680 : 560)
            }
        }
        .overlay { if isNew { ConfettiView(calm: store.reduceMotion).ignoresSafeArea() } }
        .toolbar(.hidden, for: .navigationBar)
        .trophyCelebration(after: 2.8)
        .onAppear {
            withAnimation(store.reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.6, dampingFraction: 0.55)) {
                shown = true
            }
            if !store.reduceMotion {
                withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) { rays = true }
            }
        }
    }

    private func card(_ r: Recipe) -> some View {
        VStack(spacing: 8) {
            Text(r.name)
                .font(WackyFont.game(34, relativeTo: .largeTitle)).foregroundStyle(.white)
                .shadow(color: .wkOutline, radius: 0, x: 2, y: 2)
                .minimumScaleFactor(0.6).lineLimit(1)
                .padding(.horizontal, 20).padding(.vertical, 6)
                .background(Capsule().fill(Color.wkGrape))
                .overlay(Capsule().stroke(Color.wkOutline, lineWidth: 3))
                .accessibilityAddTraits(.isHeader)
            if let (x, y) = catalogue.parts(of: r.id) {
                HStack(spacing: 8) {
                    Image(x.imageName).resizable().scaledToFit().frame(width: 40, height: 40)
                    Text("\(x.name) + \(y.name)").font(WackyFont.game(17, relativeTo: .headline))
                    Image(y.imageName).resizable().scaledToFit().frame(width: 40, height: 40)
                }
                .foregroundStyle(Color.wkOutline)
                .accessibilityElement(children: .combine)
            }
            Text(r.fun).font(WackyFont.game(18, relativeTo: .body)).foregroundStyle(Color.wkViolet)
                .multilineTextAlignment(.center)
        }
        .padding(16).frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.wkCream))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.wkSun, lineWidth: 4))
    }

    private func actions(_ r: Recipe) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                WackyButton(title: "Mix Again", plate: "lime", icon: "again", height: 62, textSize: 19) { nav.pop() }
                    .accessibilityIdentifier("mix-another-button")
                WackyButton(title: "Play with Me", plate: "blue", icon: "playground", height: 62, textSize: 19) {
                    store.selected = r.id
                    nav.replaceTop(.playground)
                }
            }
            HStack(spacing: 10) {
                WackyButton(title: "Dress Me Up", plate: "pink", icon: "dress-up", height: 56, textSize: 19) {
                    store.selected = r.id
                    nav.replaceTop(.dressUp)
                }
                WackyButton(title: "Home", plate: "purple", height: 56, textSize: 19) { nav.home() }
            }
        }
        .padding(.bottom, 8)
    }
}
