import SwiftUI

struct CollectionView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    private let catalogue = Catalogue.shared
    private let columns = [GridItem(.adaptive(minimum: 100, maximum: 150), spacing: 10)]

    private var found: Int { store.featuredFound }
    private var total: Int { catalogue.playable.count }

    var body: some View {
        ZStack {
            ScreenBackground(name: "collection")
            VStack(spacing: 8) {
                HStack { BackButton { nav.pop() }; Spacer() }
                WoodenSign(title: "My Creatures", width: 230, size: 24)
                progress
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(catalogue.playable) { r in
                            if store.isDiscovered(r.id) {
                                Button { nav.push(.detail(id: r.id)) } label: { card(r) }
                                    .buttonStyle(PressableStyle())
                                    .accessibilityLabel(r.name)
                                    .accessibilityIdentifier("creature-" + r.id)
                            } else {
                                MysteryTile()
                                    .accessibilityLabel("Mystery creature \(r.featuredNumber ?? 0), not discovered yet")
                            }
                        }
                    }
                    .padding(.horizontal, 38).padding(.vertical, 8)
                    if !store.legacyRecipes.isEmpty { legacySection(store.legacyRecipes) }
                }
            }
            .frame(maxWidth: 600)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var progress: some View {
        VStack(spacing: 6) {
            Text("\(found) of \(total) creatures discovered!")
                .font(WackyFont.game(19, relativeTo: .headline)).foregroundStyle(.white)
                .shadow(color: .wkOutline, radius: 2, y: 1)
                .accessibilityIdentifier("discovered-count")
            Capsule().fill(Color.wkNight.opacity(0.7)).frame(height: 12)
                .overlay(alignment: .leading) {
                    GeometryReader { geo in
                        Capsule().fill(LinearGradient(colors: [.wkLime, .wkSun], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * CGFloat(found) / CGFloat(max(total, 1)))
                            .animation(.spring, value: found)
                    }
                }
                .overlay(Capsule().stroke(Color.wkOutline, lineWidth: 2))
                .padding(.horizontal, 70)
                .accessibilityHidden(true)
        }
    }

    private func card(_ r: Recipe) -> some View {
        ZStack {
            Image("frame_creature-card").resizable().scaledToFit()
            VStack(spacing: 0) {
                CreatureView(recipe: r, outfit: store.outfit(for: r.id), size: 78)
                Text(r.name).font(WackyFont.game(13, relativeTo: .caption)).foregroundStyle(Color.wkOutline)
                    .lineLimit(1).minimumScaleFactor(0.6).padding(.horizontal, 10)
            }
            .padding(.top, 8).padding(.bottom, 12)
        }
    }

    private func legacySection(_ list: [Recipe]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Waiting for a new picture")
                .font(WackyFont.game(17, relativeTo: .headline)).foregroundStyle(.white)
                .shadow(color: .wkOutline, radius: 2, y: 1)
            ForEach(list) { r in
                HStack(spacing: 8) {
                    Text(r.name).font(WackyFont.game(15, relativeTo: .subheadline)).foregroundStyle(Color.wkOutline)
                    Spacer()
                    Image(systemName: "paintbrush.pointed.fill").foregroundStyle(Color.wkGrape)
                }
                .padding(.horizontal, 12).frame(minHeight: 48)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.wkCream.opacity(0.92)))
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.horizontal, 38).padding(.bottom, 20)
    }
}

struct CreatureDetailView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    let recipeID: String
    private let catalogue = Catalogue.shared

    var body: some View {
        ZStack {
            ScreenBackground(name: "collection")
            if let r = catalogue.recipes[recipeID] {
                ScrollView {
                    VStack(spacing: 12) {
                        WoodenSign(title: r.name, width: 300, size: 26)
                        CreatureView(recipe: r, outfit: store.outfit(for: r.id), size: 260)
                        VStack(alignment: .leading, spacing: 10) {
                            row("heart.fill", .wkMagenta, "Personality", Flavour.personality(r))
                            row("fork.knife", .wkOrange, "Favourite snack", Flavour.snack(r))
                            row("star.fill", .wkSun, "Fun fact", r.fun)
                            if let (x, y) = catalogue.parts(of: r.id) {
                                row("testtube.2", .wkGrape, "Recipe", "\(x.name) + \(y.name)")
                            }
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.wkCream))
                        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.wkSun, lineWidth: 4))
                        HStack(spacing: 10) {
                            WackyButton(title: "Play", plate: "blue", icon: "playground", height: 58, textSize: 20) {
                                store.selected = r.id; nav.push(.playground)
                            }
                            WackyButton(title: "Dress Up", plate: "lime", icon: "dress-up", height: 58, textSize: 20) {
                                store.selected = r.id; nav.push(.dressUp)
                            }
                        }
                    }
                    .padding(.horizontal, 18).padding(.top, 60).padding(.bottom, 24)
                    .frame(maxWidth: 560)
                }
            }
            VStack { HStack { BackButton { nav.pop() }; Spacer() }; Spacer() }.padding(.horizontal, 12)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func row(_ symbol: String, _ color: Color, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).font(.title2).foregroundStyle(color).frame(width: 34)
            VStack(alignment: .leading, spacing: 1) {
                Text(title.uppercased()).font(WackyFont.game(12, relativeTo: .caption)).foregroundStyle(Color.wkGrape)
                Text(text).font(WackyFont.game(17, relativeTo: .body)).foregroundStyle(Color.wkOutline)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}
