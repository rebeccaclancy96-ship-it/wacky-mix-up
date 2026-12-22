import SwiftUI

struct HomeView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    @State private var appeared = false
    @State private var bob = false

    var body: some View {
        GeometryReader { geo in
            let w = min(geo.size.width, 560)
            let h = geo.size.height
            ZStack(alignment: .top) {
                // Characters and machine, large and overlapping like the reference artwork.
                stage(w: w, h: h)

                VStack(spacing: 0) {
                    companyBadge(w: w)
                    Image("home_logo").resizable().scaledToFit()
                        .frame(width: w * 0.88)
                        .padding(.top, -6)
                        .scaleEffect(appeared ? 1 : 0.6)
                        .opacity(appeared ? 1 : 0)
                        .accessibilityLabel("Wacky Mix-Up! Kids Edition")
                    tagline(w: w)
                    Spacer(minLength: 0)
                    controls(w: w, h: h)
                }
                .frame(maxWidth: w)

                HStack {
                    cornerButton("questionmark", "How to Play") { nav.push(.howToPlay) }
                    Spacer()
                    cornerButton("gearshape.fill", "Settings") { nav.push(.settings) }
                }
                .padding(.horizontal, 12)
                .frame(maxWidth: w)
            }
            .frame(maxWidth: .infinity)
        }
        .background {
            GeometryReader { bg in
                Image("home_background").resizable().scaledToFill()
                    .frame(width: bg.size.width, height: bg.size.height)
                    .clipped()
            }
            .background(Color.wkNight)
            .ignoresSafeArea()
            .accessibilityHidden(true)
        }
        .toolbar(.hidden, for: .navigationBar)
        .trophyCelebration(after: 0.8)
        .onAppear {
            if store.trophyAwarded, store.pendingLegendaryReveal { nav.push(.legendaryReveal(isFirst: true)) }
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) { appeared = true }
            if !store.reduceMotion {
                withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) { bob = true }
            }
        }
    }

    // MARK: Pieces

    private func companyBadge(w: CGFloat) -> some View {
        Text("OFFTHEGRID GAMES\u{2122}")
            .font(WackyFont.game(w * 0.047, relativeTo: .headline))
            .foregroundStyle(.white)
            .tracking(0.5)
            .padding(.horizontal, 22).padding(.vertical, 5)
            .background(Capsule().fill(Color.wkNight))
            .overlay(Capsule().stroke(Color.wkGrape, lineWidth: 3))
            .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
            .accessibilityLabel("OffTheGrid Games")
            .accessibilityAddTraits(.isStaticText)
    }

    private func tagline(w: CGFloat) -> some View {
        ZStack {
            Image("frame_wooden-sign").resizable().scaledToFit().frame(width: w * 0.66)
            VStack(spacing: -4) {
                OutlinedText(text: "Mix it! Make it!", size: w * 0.052, fill: .white, width: 2.5, lines: 1)
                OutlinedText(text: "Get Wacky!", size: w * 0.06, fill: .wkSun, width: 2.5, lines: 1)
            }
            .offset(y: 2)
        }
        .padding(.top, -w * 0.05)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mix it! Make it! Get Wacky!")
    }

    private func stage(w: CGFloat, h: CGFloat) -> some View {
        let centerY = h * 0.52
        return ZStack {
            Image("home_machine").resizable().scaledToFit()
                .frame(width: w * 0.74)
                .position(x: w / 2, y: centerY - 5)
                .accessibilityHidden(true)
            Image("home_explorer").resizable().scaledToFit()
                .frame(width: w * 0.6)
                .position(x: w * 0.2, y: centerY + 48 + (bob ? 4 : -2))
                .accessibilityLabel("The explorer")
            Image("home_dinosaur").resizable().scaledToFit()
                .frame(width: w * 0.5)
                .position(x: w * 0.82, y: centerY + 66 + (bob ? -3 : 3))
                .accessibilityLabel("The purple dinosaur")
        }
        .frame(width: w, height: h)
    }

    private func controls(w: CGFloat, h: CGFloat) -> some View {
        VStack(spacing: 14) {
            WackyButton(title: "LET'S PLAY!", plate: "yellow", icon: "play", height: min(92, h * 0.105), textSize: 42) {
                nav.push(.lab(prefill: nil))
            }
            .accessibilityIdentifier("lets-play-button")
            .padding(.horizontal, 20)

            HStack(spacing: 8) {
                HomeTile(title: "MY\nCREATURES", icon: "collection", top: 0xC25BFF, bottom: 0x7A2BC0) { nav.push(.collection) }
                    .accessibilityIdentifier("tile-my-creatures")
                HomeTile(title: "MIX-UP\nLAB", icon: "lab", top: 0x8CEB3C, bottom: 0x3DAA1A) { nav.push(.lab(prefill: nil)) }
                HomeTile(title: "DRESS\nUP", icon: "dress-up", top: 0xFF6FCB, bottom: 0xD01C8E) { nav.push(.dressUp) }
                HomeTile(title: "PLAY-\nGROUND", icon: "playground", top: 0x55B8FF, bottom: 0x1C6FD6) { nav.push(.playground) }
            }
            .padding(.horizontal, 14)
        }
        .padding(.bottom, 12)
    }

    private func cornerButton(_ symbol: String, _ label: String, _ act: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            SoundPlayer.shared.play(.tap, enabled: store.soundOn)
            act()
        } label: {
            Image(systemName: symbol).font(.system(size: 20, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(Circle().fill(Color.wkViolet.opacity(0.92)))
                .overlay(Circle().stroke(Color.wkSun, lineWidth: 3))
                .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
        }
        .buttonStyle(PressableStyle())
        .frame(minWidth: 52, minHeight: 52)
        .accessibilityLabel(label)
        .accessibilityIdentifier("corner-" + label.lowercased().replacingOccurrences(of: " ", with: "-"))
    }
}

/// Tall glossy tile with an icon and a two-line outlined label, as in the key art.
struct HomeTile: View {
    @Environment(GameStore.self) private var store
    let title: String
    let icon: String
    let top: UInt32
    let bottom: UInt32
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            SoundPlayer.shared.play(.tap, enabled: store.soundOn)
            action()
        } label: {
            VStack(spacing: 0) {
                Image("icon_" + icon).resizable().scaledToFit().frame(height: 52)
                    .shadow(color: .black.opacity(0.3), radius: 2, y: 2)
                OutlinedText(text: title, size: 15, width: 2, lines: 2)
                    .frame(maxWidth: .infinity)
            }
            .padding(.top, 8).padding(.bottom, 4)
            .frame(maxWidth: .infinity, minHeight: 104)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(LinearGradient(colors: [Color(hex: top), Color(hex: bottom)], startPoint: .top, endPoint: .bottom))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.wkOutline, lineWidth: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 2).padding(4)
            )
            .shadow(color: .black.opacity(0.35), radius: 3, y: 3)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(title.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "-", with: "").capitalized)
    }
}
