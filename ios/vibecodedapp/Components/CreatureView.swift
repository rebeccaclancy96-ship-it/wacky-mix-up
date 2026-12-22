import SwiftUI

/// One finished, painted creature sprite per recipe, drawn aspect-fit in a 320x320 space so the whole
/// animal always shows. Wearables are placed from per-creature anchors. Recipes without finished art
/// show a neutral placeholder, never a collage.
struct CreatureView: View {
    let recipe: Recipe
    var outfit: [Slot: String] = [:]
    var size: CGFloat = 220
    var sparkles = false

    /// Head anchors in the 320-space for creatures whose art was hand-checked.
    private static let headAnchors: [String: (CGFloat, CGFloat)] = [
        "banana__t-rex": (118, 61), "bee__cow": (156, 66), "donut__penguin": (160, 85),
        "frog__pizza": (160, 78), "butterfly__elephant": (151, 90), "chicken__shark": (123, 102),
        "fries__giraffe": (150, 65), "cat__octopus": (172, 77), "taco__unicorn": (118, 81),
        "crocodile__sock": (116, 91), "panda__watermelon": (160, 86), "cupcake__lion": (161, 96),
        "chicken__horse": (211, 64), "fairy__monkey": (206, 59), "brachiosaurus__dog": (92, 58)
    ]

    private var hasArt: Bool { Catalogue.shared.isPlayable(recipe.id) || Legendary.isLegendary(recipe.id) }

    var body: some View {
        let worn = Set(outfit.values)
        let anchor = Legendary.find(recipe.id)?.headAnchor ?? Self.headAnchors[recipe.id] ?? (160, 95)
        let dx = anchor.0 - 160
        let dy = anchor.1 - 95

        ZStack(alignment: .topLeading) {
            if hasArt {
                Ellipse().fill(Color.black.opacity(0.22)).frame(width: 164, height: 28)
                    .position(x: 160, y: 282)
                if worn.contains("wings") { img("acc_wings", -5, 5, 330, 330) }
                img("cr_special-" + recipe.id, 25, 8, 270, 270)
                if worn.contains("donut-ring") { img("acc_donut-ring", 49, 152, 222, 112) }
                if worn.contains("swim-ring") { img("acc_swim-ring", 49, 154, 222, 112) }
                if worn.contains("scarf") { img("acc_scarf", 95, 134, 130, 96) }
                if worn.contains("bow-tie") { img("acc_bow-tie", 119, 154, 82, 48) }
                if worn.contains("medal") { img("acc_medal", 127, 155, 66, 86) }
                if worn.contains("cap") { img("acc_cap", 81 + dx, -7 + dy, 158, 86) }
                if worn.contains("crown") { img("acc_crown", 99 + dx, -3 + dy, 122, 79) }
                if worn.contains("wizard-hat") { img("acc_wizard-hat", 75 + dx, -8 + dy, 170, 101) }
                if worn.contains("pink-bow") { img("acc_pink-bow", 188 + dx, 18 + dy, 85, 73) }
                if worn.contains("sunglasses") { img("acc_sunglasses", 90 + dx, 77 + dy, 140, 76) }
                if worn.contains("wand") { img("acc_wand", 234, 99, 78, 148, rot: 0.17) }
                if sparkles {
                    star(42, 67, 12); star(270, 79, 16); star(263, 240, 10)
                }
            } else {
                legacyPlaceholder
            }
        }
        .frame(width: 320, height: 320, alignment: .topLeading)
        .scaleEffect(size / 320, anchor: .topLeading)
        .frame(width: size, height: size, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(hasArt ? recipe.name : recipe.name + ", waiting for its new picture")
    }

    private var legacyPlaceholder: some View {
        ZStack {
            Image("frame_mystery-card").resizable().scaledToFit().frame(width: 230, height: 260)
            Image(systemName: "paintbrush.pointed.fill").font(.system(size: 54, weight: .bold))
                .foregroundStyle(Color.wkSun).offset(y: 6)
        }
        .position(x: 160, y: 160)
    }

    private func img(_ name: String, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ hgt: CGFloat, rot: Double = 0) -> some View {
        Image(name).resizable().interpolation(.high).scaledToFit()
            .frame(width: w, height: hgt)
            .rotationEffect(.radians(rot))
            .position(x: x + w / 2, y: y + hgt / 2)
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
