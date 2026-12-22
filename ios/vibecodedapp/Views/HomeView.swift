import SwiftUI

struct HomeView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    @State private var appeared = false
    @State private var bob = false

    var body: some View {
        GeometryReader { geo in
            let w = min(geo.size.width, 560)
            ZStack {
                Color.wkNight.ignoresSafeArea()
                Image("home_background").resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped().ignoresSafeArea()
                    .accessibilityHidden(true)
                LinearGradient(colors: [.clear, .wkNight.opacity(0.55)], startPoint: .center, endPoint: .bottom)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Image("home_logo").resizable().scaledToFit()
                        .frame(width: w * 0.78)
                        .scaleEffect(appeared ? 1 : 0.6)
                        .opacity(appeared ? 1 : 0)
                        .accessibilityLabel("Wacky Mix-Up! Kids Edition")
                    OutlinedText(text: "Mix it! Make it! Get Wacky!", size: 21, fill: .wkSun, width: 2.5)
                        .padding(.top, -4)
                    stage(width: w)
                    Spacer(minLength: 6)
                    controls(width: w)
                }
                .frame(maxWidth: w)
                .padding(.bottom, 8)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) { appeared = true }
            if !store.reduceMotion {
                withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { bob = true }
            }
        }
    }

    private func stage(width w: CGFloat) -> some View {
        ZStack {
            Image("home_machine").resizable().scaledToFit()
                .frame(width: w * 0.5)
                .offset(y: w * 0.1)
                .accessibilityHidden(true)
            Image("home_explorer").resizable().scaledToFit()
                .frame(width: w * 0.46)
                .offset(x: -w * 0.27, y: bob ? w * 0.05 : w * 0.07)
                .accessibilityLabel("The explorer")
            Image("home_dinosaur").resizable().scaledToFit()
                .frame(width: w * 0.4)
                .offset(x: w * 0.29, y: bob ? w * 0.07 : w * 0.05)
                .accessibilityLabel("The purple dinosaur")
        }
        .frame(height: w * 0.62)
        .frame(maxWidth: .infinity)
    }

    private func controls(width w: CGFloat) -> some View {
        VStack(spacing: 10) {
            WackyButton(title: "Let's Play!", plate: "yellow", icon: "play", height: 74, textSize: 30) {
                nav.push(.lab(prefill: nil))
            }
            .accessibilityIdentifier("lets-play-button")
            .padding(.horizontal, 28)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 8) {
                WackyButton(title: "My Creatures", plate: "purple", icon: "collection", height: 58, textSize: 18) {
                    nav.push(.collection)
                }
                WackyButton(title: "Mix-Up Lab", plate: "lime", icon: "lab", height: 58, textSize: 18) {
                    nav.push(.lab(prefill: nil))
                }
                WackyButton(title: "Dress Up", plate: "pink", icon: "dress-up", height: 58, textSize: 18) {
                    nav.push(.dressUp)
                }
                WackyButton(title: "Playground", plate: "blue", icon: "playground", height: 58, textSize: 18) {
                    nav.push(.playground)
                }
            }
            .padding(.horizontal, 18)

            HStack(spacing: 10) {
                WackyButton(title: "How to Play", plate: "teal", height: 46, textSize: 16) { nav.push(.howToPlay) }
                WackyButton(title: "Settings", plate: "midnight", icon: "settings", height: 46, textSize: 16) {
                    nav.push(.settings)
                }
            }
            .padding(.horizontal, 40)
        }
    }
}
