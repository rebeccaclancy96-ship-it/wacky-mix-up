import SwiftUI

/// Joyful one-time trophy reveal, shown the moment the 70th creature is discovered.
struct TrophyRevealView: View {
    @Environment(GameStore.self) private var store
    let onVisit: () -> Void
    let onClose: () -> Void
    @State private var shown = false
    @State private var bob = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x3A1A78), Color(hex: 0x1D0E3D)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            RadialGradient(colors: [Color.wkSun.opacity(0.45), .clear], center: .center, startRadius: 10, endRadius: 280)
                .ignoresSafeArea()
            ConfettiView(calm: store.reduceMotion).ignoresSafeArea()
            VStack(spacing: 14) {
                Spacer()
                OutlinedText(text: "You did it!", size: 44, fill: .wkSun, width: 4)
                Image("reward_golden_laboratory_trophy").resizable().interpolation(.high).scaledToFit()
                    .frame(maxHeight: 300)
                    .scaleEffect(shown ? 1 : 0.2)
                    .rotationEffect(.degrees(bob ? 3 : -3))
                    .shadow(color: .wkSun.opacity(0.8), radius: 28)
                    .accessibilityLabel("Golden Laboratory Trophy")
                Text("All 70 Wacky creatures discovered! You've unlocked the Legendary Laboratory!")
                    .font(WackyFont.game(22, relativeTo: .title3)).foregroundStyle(.white)
                    .multilineTextAlignment(.center).padding(.horizontal, 28)
                    .shadow(color: .wkOutline, radius: 2, y: 2)
                Spacer()
                WackyButton(title: "Visit the Legendary Lab", plate: "yellow", icon: "lab", height: 70, textSize: 24) { onVisit() }
                    .accessibilityIdentifier("trophy-visit-button")
                    .padding(.horizontal, 24)
                WackyButton(title: "Keep Playing", plate: "purple", height: 54, textSize: 20) { onClose() }
                    .accessibilityIdentifier("trophy-close-button")
                    .padding(.horizontal, 60).padding(.bottom, 18)
            }
        }
        .onAppear {
            SoundPlayer.shared.play(.reward, enabled: store.soundOn)
            Haptics.celebrate()
            withAnimation(store.reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.8, dampingFraction: 0.5)) { shown = true }
            if !store.reduceMotion {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { bob = true }
            }
        }
    }
}

/// Presents the trophy reveal when one is pending. The trophy was already saved when it was earned.
struct TrophyCelebration: ViewModifier {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    let delay: Double
    @State private var show = false

    func body(content: Content) -> some View {
        content
            .task {
                try? await Task.sleep(for: .seconds(delay))
                if store.pendingTrophyReveal { show = true }
            }
            .fullScreenCover(isPresented: $show) {
                TrophyRevealView(
                    onVisit: { store.finishTrophyReveal(); show = false; nav.push(.legendaryLab) },
                    onClose: { store.finishTrophyReveal(); show = false })
            }
    }
}

extension View {
    func trophyCelebration(after delay: Double) -> some View { modifier(TrophyCelebration(delay: delay)) }
}
