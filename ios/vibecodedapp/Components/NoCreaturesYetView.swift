import SwiftUI

/// Friendly empty state shown by the playground and wardrobe until the first creature is discovered.
struct NoCreaturesYetView: View {
    @Environment(Navigator.self) private var nav
    let title: String

    var body: some View {
        ZStack {
            ScreenBackground(name: "collection")
            VStack(spacing: 18) {
                HStack { BackButton { nav.pop() }; Spacer() }
                WoodenSign(title: title, width: 220, size: 24)
                Spacer()
                Image("frame_mystery-card").resizable().scaledToFit().frame(width: 150)
                    .overlay { OutlinedText(text: "?", size: 64, fill: .wkSun, width: 4) }
                    .accessibilityHidden(true)
                OutlinedText(text: "Let's make your first Wacky Creature!", size: 30, fill: .white, width: 3)
                    .padding(.horizontal, 24)
                Text("Mix two ingredients in the lab to meet someone new.")
                    .font(WackyFont.game(17, relativeTo: .body)).foregroundStyle(.white)
                    .shadow(color: .wkOutline, radius: 2, y: 1).multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                Spacer()
                WackyButton(title: "Go to the Lab", plate: "lime", icon: "lab", height: 74, textSize: 28) {
                    nav.replaceTop(.lab(prefill: nil))
                }
                .accessibilityIdentifier("go-to-lab-button")
                .padding(.horizontal, 30).padding(.bottom, 24)
            }
            .frame(maxWidth: 520)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}
