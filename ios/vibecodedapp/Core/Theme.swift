import SwiftUI
import CoreText
import Observation

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }

    static let wkOutline = Color(hex: 0x301452)
    static let wkViolet = Color(hex: 0x4B2490)
    static let wkGrape = Color(hex: 0x7A3BD0)
    static let wkMagenta = Color(hex: 0xE23DAE)
    static let wkSun = Color(hex: 0xFFD534)
    static let wkLime = Color(hex: 0x7BDC2E)
    static let wkSky = Color(hex: 0x38B8FF)
    static let wkOrange = Color(hex: 0xFF8A1F)
    static let wkCream = Color(hex: 0xFFF3D4)
    static let wkNight = Color(hex: 0x1D0E3D)
}

enum WackyFont {
    static func register() {
        for name in ["LilitaOne-Regular", "Nunito_700Bold"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf")
                    ?? Bundle.main.url(forResource: name, withExtension: "ttf", subdirectory: "Resources")
            else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    /// Chunky display lettering used for every title, button and caption.
    static func game(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("LilitaOne", size: size, relativeTo: style)
    }
}

/// Chunky lettering: fill colour with a thick dark outline, drawn natively so it stays accessible.
struct OutlinedText: View {
    let text: String
    var size: CGFloat = 28
    var fill: Color = .white
    var stroke: Color = .wkOutline
    var width: CGFloat = 3
    var lines = 2

    private static let offsets: [CGSize] = (0..<12).map { i in
        let a = Double(i) / 12 * 2 * .pi
        return CGSize(width: cos(a), height: sin(a))
    }

    var body: some View {
        ZStack {
            ForEach(0..<Self.offsets.count, id: \.self) { i in
                label.foregroundStyle(stroke)
                    .offset(x: Self.offsets[i].width * width, y: Self.offsets[i].height * width)
            }
            label.foregroundStyle(fill)
        }
        .padding(width)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }

    private var label: some View {
        Text(text)
            .font(WackyFont.game(size, relativeTo: .title))
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.6)
            .lineLimit(lines)
    }
}

enum Haptics {
    @MainActor static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    @MainActor static func pop() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    @MainActor static func celebrate() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .brightness(configuration.isPressed ? -0.06 : 0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Glossy plate button from the kit's artwork with a real, accessible text label.
struct WackyButton: View {
    @Environment(GameStore.self) private var store
    let title: String
    var plate: String = "yellow"
    var icon: String?
    var height: CGFloat = 64
    var textSize: CGFloat = 24
    var enabled = true
    let action: () -> Void

    private var darkText: Bool { ["yellow", "cream", "lime", "orange"].contains(plate) }

    var body: some View {
        Button {
            guard enabled else { return }
            Haptics.tap()
            SoundPlayer.shared.play(.tap, enabled: store.soundOn)
            action()
        } label: {
            ZStack {
                PlateBackground(name: enabled ? "btn_" + plate : "btn_disabled", height: height)
                HStack(spacing: 5) {
                    if let icon {
                        Image("icon_" + icon).resizable().scaledToFit().frame(height: height * 0.55)
                    }
                    if darkText && enabled {
                        Text(title).font(WackyFont.game(textSize, relativeTo: .title2))
                            .foregroundStyle(Color.wkOutline)
                            .minimumScaleFactor(0.6).lineLimit(1)
                    } else {
                        OutlinedText(text: title, size: textSize, width: 2, lines: 1)
                    }
                }
                .padding(.horizontal, 16)
            }
            .frame(height: height)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(enabled ? "" : "Not available yet")
    }
}

struct BackButton: View {
    @Environment(GameStore.self) private var store
    let action: () -> Void
    var icon = "back"

    var body: some View {
        Button {
            Haptics.tap()
            SoundPlayer.shared.play(.tap, enabled: store.soundOn)
            action()
        } label: {
            Image("icon_" + icon).resizable().scaledToFit().frame(width: 54, height: 54)
                .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
        }
        .buttonStyle(PressableStyle())
        .frame(minWidth: 56, minHeight: 56)
        .accessibilityLabel(icon == "back" ? "Back" : icon.capitalized)
    }
}

struct ScreenBackground: View {
    let name: String
    var tint: Color = .wkNight

    var body: some View {
        GeometryReader { geo in
            ZStack {
                tint
                Image("bg_" + name).resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// Wooden heading sign with an outlined title.
struct WoodenSign: View {
    let title: String
    var width: CGFloat = 270
    var size: CGFloat = 30

    var body: some View {
        ZStack {
            Image("frame_wooden-sign").resizable().scaledToFit().frame(width: width)
            OutlinedText(text: title, size: size, fill: .wkSun, width: 3)
                .frame(width: width * 0.66)
                .offset(y: 2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isHeader)
    }
}

enum Route: Hashable {
    case lab(prefill: String?)
    case reveal(id: String, isNew: Bool)
    case collection
    case detail(id: String)
    case playground
    case dressUp
    case settings
    case howToPlay
    case legendaryLab
    case legendaryReveal(isFirst: Bool)
}

@MainActor
@Observable
final class Navigator {
    var path: [Route] = []
    func push(_ r: Route) { path.append(r) }
    func pop() { if !path.isEmpty { path.removeLast() } }
    func home() { path.removeAll() }
    func replaceTop(_ r: Route) { if !path.isEmpty { path.removeLast() }; path.append(r) }
}

/// Stretches a glossy plate to any width while keeping its rounded ends undistorted.
struct PlateBackground: View {
    let name: String
    let height: CGFloat

    var body: some View {
        let size = UIImage(named: name)?.size ?? CGSize(width: 518, height: 203)
        let scale = height / size.height
        let cap = min(size.height * 0.5, size.width * 0.3)
        let capW = cap * scale
        GeometryReader { geo in
            let w = geo.size.width
            let midW = max(w - 2 * capW, 1)
            let srcMid = size.width - 2 * cap
            let f = midW / (srcMid * scale)
            ZStack(alignment: .leading) {
                Image(name).resizable()
                    .frame(width: size.width * scale * f, height: height)
                    .offset(x: -cap * scale * f)
                    .frame(width: midW, height: height, alignment: .leading)
                    .clipped()
                    .offset(x: capW)
                Image(name).resizable().frame(width: size.width * scale, height: height)
                    .frame(width: capW, height: height, alignment: .leading).clipped()
                Image(name).resizable().frame(width: size.width * scale, height: height)
                    .frame(width: capW, height: height, alignment: .trailing).clipped()
                    .offset(x: w - capW)
            }
            .frame(width: w, height: height, alignment: .leading)
        }
        .frame(height: height)
    }
}
