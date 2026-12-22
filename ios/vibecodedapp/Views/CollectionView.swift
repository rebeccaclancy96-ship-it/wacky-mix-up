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
                rewardBar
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
                    if store.trophyAwarded { legendarySection }
                    if !store.legacyRecipes.isEmpty { legacySection(store.legacyRecipes) }
                }
            }
            .frame(maxWidth: 600)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    /// Neutral mystery reward until 70/70, then the golden trophy linked to the secret laboratory.
    private var rewardBar: some View {
        Group {
            if store.trophyAwarded {
                Button { nav.push(.legendaryLab) } label: {
                    HStack(spacing: 10) {
                        Image("reward_golden_laboratory_trophy").resizable().scaledToFit().frame(height: 46)
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Golden Laboratory Trophy").font(WackyFont.game(15, relativeTo: .subheadline))
                            Text("Enter the Legendary Laboratory").font(WackyFont.game(12, relativeTo: .caption))
                        }
                        Spacer()
                        Image(systemName: "chevron.right.circle.fill").font(.title3)
                    }
                    .foregroundStyle(Color.wkOutline)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(Color.wkSun))
                    .overlay(Capsule().stroke(Color.white, lineWidth: 3))
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Golden Laboratory Trophy. Enter the Legendary Laboratory.")
                .accessibilityIdentifier("trophy-button")
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "questionmark.circle.fill").font(.title2).foregroundStyle(Color.wkSun)
                    Text("Find all 70 to unlock a secret reward!").font(WackyFont.game(14, relativeTo: .caption))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(Capsule().fill(Color.wkNight.opacity(0.7)))
                .accessibilityIdentifier("mystery-reward")
            }
        }
        .padding(.horizontal, 40)
    }

    private var legendarySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Legendary bonus: \(store.legendary == nil ? 0 : 1) of 1")
                .font(WackyFont.game(17, relativeTo: .headline)).foregroundStyle(.white)
                .shadow(color: .wkOutline, radius: 2, y: 1)
                .accessibilityIdentifier("legendary-bonus")
            if let l = store.legendary {
                Button { nav.push(.detail(id: l.id)) } label: {
                    HStack(spacing: 12) {
                        CreatureView(recipe: l.recipe, outfit: store.outfit(for: l.id), size: 84)
                        VStack(alignment: .leading, spacing: 2) {
                            LegendaryBadge()
                            Text(l.name).font(WackyFont.game(20, relativeTo: .title3)).foregroundStyle(Color.wkOutline)
                        }
                        Spacer()
                    }
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.wkCream))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.wkSun, lineWidth: 3))
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Legendary \(l.name)")
                .accessibilityIdentifier("legendary-card")
            }
        }
        .padding(.horizontal, 38).padding(.bottom, 12)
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
            if store.isUnlocked(recipeID), let r = catalogue.anyRecipe(recipeID) {
                ScrollView {
                    VStack(spacing: 12) {
                        WoodenSign(title: r.name, width: 300, size: 26)
                        CreatureView(recipe: r, outfit: store.outfit(for: r.id), size: 260)
                        if Legendary.isLegendary(r.id) { LegendaryBadge() }
                        VStack(alignment: .leading, spacing: 10) {
                            if let l = Legendary.find(r.id) {
                                row("heart.fill", .wkMagenta, "Personality", l.personality)
                                row("fork.knife", .wkOrange, "Favourite snack", l.snack)
                                row("wand.and.stars", .wkGrape, "Special ability", l.abilityName)
                            } else {
                                row("heart.fill", .wkMagenta, "Personality", Flavour.personality(r))
                                row("fork.knife", .wkOrange, "Favourite snack", Flavour.snack(r))
                                row("star.fill", .wkSun, "Fun fact", r.fun)
                                if let (x, y) = catalogue.parts(of: r.id) {
                                    row("testtube.2", .wkGrape, "Recipe", "\(x.name) + \(y.name)")
                                }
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

struct LegendaryBadge: View {
    var body: some View {
        Label("LEGENDARY", systemImage: "crown.fill")
            .font(WackyFont.game(13, relativeTo: .caption)).foregroundStyle(Color.wkOutline)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(Capsule().fill(LinearGradient(colors: [.wkSun, .wkOrange], startPoint: .top, endPoint: .bottom)))
            .overlay(Capsule().stroke(Color.white, lineWidth: 2))
            .accessibilityLabel("Legendary")
    }
}
