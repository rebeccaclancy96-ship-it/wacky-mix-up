import SwiftUI

struct CollectionView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav

    private enum Tab: String, CaseIterable { case found = "Discovered", special = "Special 70", book = "Recipe Book" }
    @State private var tab: Tab = .found
    @State private var search = ""
    @State private var bookLimit = 60
    private let catalogue = Catalogue.shared
    private let columns = [GridItem(.adaptive(minimum: 100, maximum: 150), spacing: 10)]

    var body: some View {
        ZStack {
            ScreenBackground(name: "collection")
            VStack(spacing: 8) {
                HStack { BackButton { nav.pop() }; Spacer() }
                WoodenSign(title: "My Creatures", width: 230, size: 24)
                Text(summary).font(WackyFont.game(16, relativeTo: .subheadline)).foregroundStyle(.white)
                    .shadow(color: .wkOutline, radius: 2, y: 1)
                    .accessibilityIdentifier("discovered-count")
                tabs
                content
            }
            .frame(maxWidth: 600)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var summary: String {
        "\(store.featuredFound) / \(catalogue.playable.count) creatures found"
    }

    @ViewBuilder private var content: some View {
        switch tab {
        case .found: creatureGrid(Array(store.discoveredRecipes.reversed()), mystery: false, legacy: store.legacyRecipes)
        case .special: creatureGrid(catalogue.playable, mystery: true, legacy: [])
        case .book: recipeBook
        }
    }

    private func creatureGrid(_ list: [Recipe], mystery: Bool, legacy: [Recipe]) -> some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(list) { r in
                    if store.isDiscovered(r.id) {
                        Button { nav.push(.detail(id: r.id)) } label: { card(r) }
                            .buttonStyle(PressableStyle())
                            .accessibilityLabel(r.name)
                    } else if mystery {
                        MysteryTile().accessibilityLabel("Special creature number \(r.featuredNumber ?? 0), not found yet")
                    }
                }
            }
            .padding(.horizontal, 38).padding(.vertical, 8)
            if !legacy.isEmpty {
                legacySection(legacy)
            }
        }
    }

    private func legacySection(_ list: [Recipe]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Waiting for a new picture")
                .font(WackyFont.game(17, relativeTo: .headline)).foregroundStyle(.white)
                .shadow(color: .wkOutline, radius: 2, y: 1)
            ForEach(list) { r in
                HStack(spacing: 8) {
                    if let (x, y) = catalogue.parts(of: r.id) {
                        Image(x.imageName).resizable().scaledToFit().frame(width: 34, height: 34)
                        Image(y.imageName).resizable().scaledToFit().frame(width: 34, height: 34)
                    }
                    Text(r.name).font(WackyFont.game(15, relativeTo: .subheadline)).foregroundStyle(Color.wkOutline)
                    Spacer()
                    Image(systemName: "paintbrush.pointed.fill").foregroundStyle(Color.wkGrape)
                }
                .padding(.horizontal, 12).frame(minHeight: 48)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.wkCream.opacity(0.92)))
                .accessibilityElement(children: .combine)
                .accessibilityLabel(r.name + ", saved from before and waiting for a new picture")
            }
        }
        .padding(.horizontal, 38).padding(.bottom, 20)
    }

    private var tabs: some View {
        HStack(spacing: 6) {
            ForEach(Tab.allCases, id: \.self) { t in
                Button {
                    Haptics.tap()
                    withAnimation(.snappy) { tab = t }
                } label: {
                    Text(t.rawValue).font(WackyFont.game(14, relativeTo: .subheadline))
                        .foregroundStyle(tab == t ? Color.wkOutline : .white)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(Capsule().fill(tab == t ? Color.wkSun : Color.wkViolet.opacity(0.85)))
                        .overlay(Capsule().stroke(tab == t ? Color.white : Color.wkGrape, lineWidth: 2.5))
                }
                .buttonStyle(PressableStyle())
                .accessibilityAddTraits(tab == t ? [.isSelected] : [])
            }
        }
        .padding(.horizontal, 40)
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
        .overlay(alignment: .topTrailing) {
            if store.selected == r.id {
                Image(systemName: "star.circle.fill").font(.title3).foregroundStyle(Color.wkSun, Color.wkOutline).padding(8)
            }
        }
    }

    // MARK: Recipe book

    private var results: [Recipe] {
        let q = search.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return catalogue.playable }
        return catalogue.playable.filter { r in
            r.name.lowercased().contains(q)
                || (catalogue.byId[r.a]?.name.lowercased().contains(q) ?? false)
                || (catalogue.byId[r.b]?.name.lowercased().contains(q) ?? false)
        }
    }

    private var recipeBook: some View {
        let list = results
        return VStack(spacing: 6) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.wkGrape)
                TextField("Search ingredients or names", text: $search)
                    .font(WackyFont.game(17, relativeTo: .body)).foregroundStyle(Color.wkOutline)
                    .submitLabel(.search).autocorrectionDisabled()
                    .onChange(of: search) { bookLimit = 60 }
            }
            .padding(12).background(Capsule().fill(Color.wkCream))
            .overlay(Capsule().stroke(Color.wkSun, lineWidth: 3))
            .padding(.horizontal, 40)
            Text("\(list.count) recipes — tap one to load it into the lab")
                .font(.caption).foregroundStyle(.white.opacity(0.85))
            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(list.prefix(bookLimit)) { r in
                        bookRow(r).onAppear {
                            if r.id == list.prefix(bookLimit).last?.id, bookLimit < list.count { bookLimit += 60 }
                        }
                    }
                }
                .padding(.horizontal, 40).padding(.bottom, 20)
            }
        }
    }

    private func bookRow(_ r: Recipe) -> some View {
        Button { nav.push(.lab(prefill: r.id)) } label: {
            HStack(spacing: 8) {
                if let (x, y) = catalogue.parts(of: r.id) {
                    Image(x.imageName).resizable().scaledToFit().frame(width: 42, height: 42)
                    Text("+").font(WackyFont.game(18)).foregroundStyle(Color.wkGrape)
                    Image(y.imageName).resizable().scaledToFit().frame(width: 42, height: 42)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(store.isDiscovered(r.id) ? r.name : "???")
                        .font(WackyFont.game(16, relativeTo: .headline)).foregroundStyle(Color.wkOutline)
                    if let (x, y) = catalogue.parts(of: r.id) {
                        Text("\(x.name) + \(y.name)").font(.caption).foregroundStyle(Color.wkViolet)
                    }
                }
                Spacer()
                if store.isDiscovered(r.id) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.wkLime, Color.wkOutline)
                }
            }
            .padding(.horizontal, 12).frame(minHeight: 56)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.wkCream))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.wkGrape.opacity(0.6), lineWidth: 2))
        }
        .buttonStyle(PressableStyle())
        .accessibilityElement(children: .combine)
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
