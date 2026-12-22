import SwiftUI

struct DressUpView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    @State private var wiggle = 0
    private let catalogue = Catalogue.shared
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    private var recipe: Recipe? { store.activeRecipe }

    var body: some View {
        if store.discoveredRecipes.isEmpty {
            NoCreaturesYetView(title: "Dress Up")
        } else {
            content
        }
    }

    private var content: some View {
        ZStack {
            ScreenBackground(name: "ingredients", tint: Color(hex: 0x4A1D6B))
            VStack(spacing: 6) {
                HStack {
                    BackButton { nav.pop() }
                    Spacer()
                    Button {
                        guard let r = recipe else { return }
                        Haptics.tap()
                        withAnimation(.snappy) { store.clearOutfit(r.id) }
                    } label: {
                        Text("Clear Outfit").font(WackyFont.game(16, relativeTo: .headline)).foregroundStyle(.white)
                            .padding(.horizontal, 16).frame(minHeight: 44)
                            .background(Capsule().fill(Color.wkMagenta))
                            .overlay(Capsule().stroke(Color.wkOutline, lineWidth: 3))
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityIdentifier("clear-outfit")
                }
                .padding(.horizontal, 12)
                WoodenSign(title: "Dress Up", width: 170, size: 22)
                CreatureStrip()
                stage
                wardrobe
            }
            .frame(maxWidth: 600)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var stage: some View {
        ZStack {
            if let r = recipe {
                CreatureView(recipe: r, outfit: store.outfit(for: r.id), size: 230)
                    .scaleEffect(wiggle % 2 == 0 ? 1 : 1.04)
                    .animation(.spring(response: 0.3, dampingFraction: 0.5), value: wiggle)
                    .offset(y: 10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("bg_dress-up").resizable().scaledToFill().accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Color.wkSun, lineWidth: 4))
        .padding(.horizontal, 14)
    }

    private var wardrobe: some View {
        let worn = recipe.map { store.outfit(for: $0.id) } ?? [:]
        return VStack {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Accessory.all) { acc in
                    let isWorn = worn[acc.slot] == acc.id
                    Button {
                        guard let r = recipe else { return }
                        Haptics.pop()
                        SoundPlayer.shared.play(.wardrobe, enabled: store.soundOn)
                        withAnimation(.snappy) { store.toggle(acc, on: r.id) }
                        wiggle += 1
                    } label: {
                        VStack(spacing: 0) {
                            Image(acc.imageName).resizable().scaledToFit().frame(height: 40)
                            Text(acc.name).font(WackyFont.game(11, relativeTo: .caption2))
                                .foregroundStyle(Color.wkOutline).lineLimit(1).minimumScaleFactor(0.6)
                        }
                        .padding(.horizontal, 4).padding(.vertical, 6).frame(maxWidth: .infinity, minHeight: 66)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(isWorn ? Color.wkSun : Color.wkCream))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isWorn ? Color.white : Color.wkGrape, lineWidth: 3))
                        .overlay(alignment: .topTrailing) {
                            if isWorn {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.wkLime, Color.wkOutline)
                                    .padding(4)
                            }
                        }
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityLabel(acc.name + (isWorn ? ", wearing. Tap to take off." : ""))
                    .accessibilityIdentifier("wear-" + acc.id)
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 4)
        }
    }
}
