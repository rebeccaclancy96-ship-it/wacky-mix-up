import SwiftUI

/// Draws any of the 4,656 creatures from its two ingredients (same layering as the kit's engine),
/// using the bespoke hero art for the first twelve featured recipes. Works in a 320x320 space.
struct CreatureView: View {
    let recipe: Recipe
    var outfit: [Slot: String] = [:]
    var size: CGFloat = 220
    var sparkles = false

    private static let palette: [UInt32] = [0xFFAB36, 0xC18AFF, 0x5BE7A0, 0x4EBEF9, 0xFF7AC7, 0xFFDD52, 0x8CDD42, 0xFC8264]
    private static let heroAnchors: [(CGFloat, CGFloat)] = [
        (118, 61), (156, 66), (160, 85), (160, 78), (151, 90), (123, 102),
        (150, 65), (172, 77), (118, 81), (116, 91), (160, 86), (161, 96)
    ]

    /// Every featured recipe has its own painted creature; the first twelve have tuned hat anchors.
    private var heroIndex: Int? {
        guard let n = recipe.featuredNumber, n >= 1 else { return nil }
        return n - 1
    }

    var body: some View {
        let cat = Catalogue.shared
        let first = cat.byId[recipe.a]
        let second = cat.byId[recipe.b]
        let head: Ingredient? = (first?.isBuddy == true) ? first : (second?.isBuddy == true) ? second : first
        let body: Ingredient? = (head?.id == first?.id) ? second : first
        let h = Int(Flavour.hash(recipe.id))
        let col = Color(hex: Self.palette[h % Self.palette.count])
        let dark = Color(hex: Self.palette[(h + 3) % Self.palette.count])
        let worn = Set(outfit.values)
        let hero = heroIndex
        let ids = [head?.id, body?.id]
        let showWings = worn.contains("wings") || ids.contains("butterfly") || ids.contains("fairy")
        let anchor = hero.flatMap { $0 < Self.heroAnchors.count ? Self.heroAnchors[$0] : nil } ?? (160, 95)
        let dx = anchor.0 - 160
        let dy = anchor.1 - 95

        ZStack(alignment: .topLeading) {
            Group {
                oval(160, 280, 82, 14, fill: .black.opacity(0.22), stroke: nil)
                ZStack(alignment: .topLeading) {
                    if showWings {
                        img("acc_wings", -5, 5, 330, 330)
                    } else if hero == nil {
                        oval(75, 184, 29, 38, grad: ("FFF5CE", col), r: 40)
                        oval(245, 184, 29, 38, grad: ("FFF5CE", col), r: 40)
                    }
                    if hero != nil {
                        img("cr_special-" + recipe.id, 25, 8, 270, 270)
                    } else {
                        oval(160, 201, 89, 76, grad: ("FFF7D0", col), r: 115, lw: 5)
                        oval(160, 207, 70, 56, grad: ("FFF8DC", dark), r: 70, stroke: Color(hex: 0x4B2766), lw: 3)
                        if let body {
                            img(body.imageName, 74, 120, 172, 141, rot: Double((h % 7) - 3) * 0.035)
                        }
                        img("acc_feet", 82, 232, 156, 58)
                        if let head {
                            if head.isBuddy {
                                img(head.imageName, 63, 20, 194, 169)
                            } else {
                                img(head.imageName, 54, 25, 212, 155)
                                face(160, 137)
                            }
                        }
                    }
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
                }
                .rotationEffect(.radians(Double(h % 3 - 1) * 0.035))
            }
            if sparkles {
                star(42, 67, 12); star(270, 79, 16); star(263, 240, 10)
            }
        }
        .frame(width: 320, height: 320, alignment: .topLeading)
        .scaleEffect(size / 320, anchor: .topLeading)
        .frame(width: size, height: size, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(recipe.name)
    }

    // MARK: Drawing helpers (320x320 space)

    private func img(_ name: String, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ hgt: CGFloat, rot: Double = 0) -> some View {
        Image(name).resizable().scaledToFit()
            .frame(width: w, height: hgt)
            .rotationEffect(.radians(rot))
            .position(x: x + w / 2, y: y + hgt / 2)
    }

    private func oval(_ cx: CGFloat, _ cy: CGFloat, _ rx: CGFloat, _ ry: CGFloat,
                      fill: Color, stroke: Color?, lw: CGFloat = 4) -> some View {
        Ellipse().fill(fill)
            .overlay { if let stroke { Ellipse().stroke(stroke, lineWidth: lw) } }
            .frame(width: rx * 2, height: ry * 2)
            .position(x: cx, y: cy)
    }

    private func oval(_ cx: CGFloat, _ cy: CGFloat, _ rx: CGFloat, _ ry: CGFloat,
                      grad: (String, Color), r: CGFloat, stroke: Color = .wkOutline, lw: CGFloat = 4) -> some View {
        let light = Color(hex: UInt32(grad.0, radix: 16) ?? 0xFFFFFF)
        let gx = (rx - r * 0.3) / (rx * 2)
        let gy = (ry - r * 0.42) / (ry * 2)
        return Ellipse()
            .fill(RadialGradient(colors: [light, grad.1], center: UnitPoint(x: gx, y: gy),
                                 startRadius: r * 0.05, endRadius: r))
            .overlay { Ellipse().stroke(stroke, lineWidth: lw) }
            .frame(width: rx * 2, height: ry * 2)
            .position(x: cx, y: cy)
    }

    private func face(_ x: CGFloat, _ y: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach([-23, 23], id: \.self) { d in
                oval(x + CGFloat(d), y, 17, 23, fill: .white, stroke: .wkOutline)
                oval(x + CGFloat(d) + 1, y + 3, 10, 15, fill: Color(hex: 0x221744), stroke: nil)
                oval(x + CGFloat(d) - 3, y - 4, 5, 6, fill: .white, stroke: nil)
            }
            Path { p in
                p.addArc(center: CGPoint(x: x, y: y + 24), radius: 16, startAngle: .zero, endAngle: .degrees(180), clockwise: false)
                p.closeSubpath()
            }.fill(Color(hex: 0x64244C))
            oval(x, y + 33, 8, 4, fill: Color(hex: 0xFF79AA), stroke: nil)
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
