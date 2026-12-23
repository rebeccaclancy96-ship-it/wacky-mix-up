import SwiftUI

/// One finished, painted creature sprite per recipe, dressed with the wardrobe fit kit's per-creature
/// landmarks. The sprite and its wearables form one group, fitted inside a square stage, so they always
/// move and scale together. Recipes without finished art show a neutral placeholder, never a collage.
struct CreatureView: View {
    let recipe: Recipe
    var outfit: [Slot: String] = [:]
    var size: CGFloat = 220
    var sparkles = false

    private var hasArt: Bool { Catalogue.shared.isPlayable(recipe.id) || Legendary.isLegendary(recipe.id) }

    var body: some View {
        Group {
            if hasArt { dressed } else { legacyPlaceholder }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(hasArt ? recipe.name : recipe.name + ", waiting for its new picture")
    }

    private var dressed: some View {
        let fit = WardrobeFit.shared
        let ids = outfit.values.sorted()
        let stage = fit.stage(creatureID: recipe.id, outfitIDs: ids, width: Double(size), height: Double(size))
        assert(stage != nil, "Missing wardrobe fit profile for \(recipe.id)")
        let st = stage ?? fit.stage(creatureID: recipe.id, outfitIDs: [], width: Double(size), height: Double(size))
        return ZStack(alignment: .topLeading) {
            if let st {
                Ellipse().fill(Color.black.opacity(0.2))
                    .frame(width: st.creatureWidth * 0.5, height: st.creatureHeight * 0.07)
                    .position(x: st.creatureX + st.creatureWidth / 2, y: st.creatureY + st.creatureHeight * 0.97)
                ForEach(st.back, id: \.key) { item($0) }
                Image("cr_special-" + recipe.id).resizable().interpolation(.high)
                    .frame(width: st.creatureWidth, height: st.creatureHeight)
                    .position(x: st.creatureX + st.creatureWidth / 2, y: st.creatureY + st.creatureHeight / 2)
                ForEach(st.front, id: \.key) { item($0) }
            }
            if sparkles {
                star(size * 0.13, size * 0.2, size * 0.04)
                star(size * 0.85, size * 0.24, size * 0.05)
                star(size * 0.82, size * 0.75, size * 0.03)
            }
        }
        .frame(width: size, height: size, alignment: .topLeading)
    }

    private func item(_ p: WardrobeFit.Placed) -> some View {
        Image("acc_" + p.id).resizable().interpolation(.high)
            .frame(width: p.width, height: p.height)
            .mask(alignment: p.clip == .bottom ? .bottom : .top) {
                switch p.clip {
                case .none: Rectangle()
                case .top: Rectangle().frame(height: p.height * (p.splitY ?? 0.5))
                case .bottom: Rectangle().frame(height: p.height * (1 - (p.splitY ?? 0.5)))
                }
            }
            .rotationEffect(.degrees(p.angle))
            .position(x: p.centerX, y: p.centerY)
    }

    private var legacyPlaceholder: some View {
        ZStack {
            Image("frame_mystery-card").resizable().scaledToFit().frame(width: size * 0.72, height: size * 0.82)
            Image(systemName: "paintbrush.pointed.fill").font(.system(size: size * 0.17, weight: .bold))
                .foregroundStyle(Color.wkSun).offset(y: size * 0.02)
        }
    }

    private func star(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> some View {
        Image(systemName: "sparkle").font(.system(size: r * 2, weight: .black))
            .foregroundStyle(Color(hex: 0xFFE746))
            .shadow(color: Color(hex: 0x8B4D12), radius: 1)
            .position(x: x, y: y)
    }
}

/// Dark mystery silhouette for creatures that haven't been discovered yet.
struct MysteryTile: View {
    var body: some View {
        ZStack {
            Image("frame_mystery-card").resizable().scaledToFit()
            OutlinedText(text: "?", size: 44, fill: .wkSun, width: 3)
        }
        .accessibilityLabel("Undiscovered creature")
    }
}
