import SwiftUI

struct SettingsView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    @State private var showGate = false
    @State private var showParent = false

    var body: some View {
        @Bindable var store = store
        ZStack {
            ScreenBackground(name: "collection")
            VStack(spacing: 14) {
                HStack { BackButton { nav.pop() }; Spacer() }
                WoodenSign(title: "Settings", width: 240, size: 28)
                VStack(spacing: 0) {
                    toggleRow("Music", "music.note", $store.musicOn, id: "music-toggle")
                    Divider()
                    toggleRow("Sound effects", "speaker.wave.2.fill", $store.soundOn, id: "sound-toggle")
                    Divider()
                    toggleRow("Calm motion", "figure.walk.motion", $store.reduceMotion, id: "motion-toggle")
                }
                .padding(.horizontal, 16)
                .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.wkCream))
                .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.wkSun, lineWidth: 4))

                WackyButton(title: "How to Play", plate: "teal", height: 58, textSize: 20) { nav.push(.howToPlay) }
                WackyButton(title: "Parent Area", plate: "purple", icon: "parent", height: 58, textSize: 20) { showGate = true }
                    .accessibilityIdentifier("parent-area-button")
                Spacer()
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: 520)
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showGate) {
            AdultGate { showGate = false; showParent = true }
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showParent) { ParentAreaView().presentationDetents([.large]) }
    }

    private func toggleRow(_ title: String, _ symbol: String, _ value: Binding<Bool>, id: String) -> some View {
        Toggle(isOn: value) {
            Label(title, systemImage: symbol).font(WackyFont.game(19, relativeTo: .headline))
                .foregroundStyle(Color.wkOutline)
        }
        .tint(.wkLime).frame(minHeight: 60)
        .accessibilityIdentifier(id)
    }
}

/// Simple grown-up question so children don't wander into the parent area.
struct AdultGate: View {
    let onPass: () -> Void
    @State private var a = Int.random(in: 6...9)
    @State private var b = Int.random(in: 6...9)
    @State private var answer = ""
    @State private var wrong = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 16) {
            Text("Grown-ups only").font(.title2.bold())
            Text("To continue, what is \(a) × \(b)?").font(.title3)
            TextField("Answer", text: $answer)
                .keyboardType(.numberPad).textFieldStyle(.roundedBorder).frame(maxWidth: 160)
                .multilineTextAlignment(.center).focused($focused)
                .accessibilityIdentifier("gate-answer")
            if wrong { Text("Not quite. Try again!").foregroundStyle(.red) }
            Button("Continue") {
                if Int(answer) == a * b { onPass() } else {
                    wrong = true; answer = ""; a = Int.random(in: 6...9); b = Int.random(in: 6...9)
                }
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
        }
        .padding().onAppear { focused = true }
        .tint(.wkViolet)
        .environment(\.colorScheme, .light)
    }
}

struct ParentAreaView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            List {
                Section("Privacy") {
                    Label("Wacky Mix-Up! works completely offline.", systemImage: "wifi.slash")
                    Label("No ads, accounts, purchases or tracking.", systemImage: "hand.raised.fill")
                    Label("Progress is saved only on this device.", systemImage: "iphone")
                    Label("No links or sharing in the children's game.", systemImage: "link.badge.plus")
                    if let url = URL(string: "https://staticfiles.net/QUnfLx8Q4QCrwT_MokBuHUQxF-ULX0947YVwThW-wI4/p/n/privacy.html") {
                        Link(destination: url) { Label("Privacy Policy", systemImage: "doc.text.fill") }
                            .accessibilityIdentifier("privacy-policy-link")
                    }
                }
                Section("Progress") {
                    LabeledContent("Creatures discovered", value: "\(store.discovered.count)")
                    LabeledContent("Bubbles popped", value: "\(store.bubblePops)")
                    Button("Reset game…", role: .destructive) { confirmReset = true }
                        .accessibilityIdentifier("reset-game")
                }
            }
            .navigationTitle("Parent Area")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .confirmationDialog("Erase all creatures and outfits?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Erase everything", role: .destructive) { store.resetAll(); dismiss() }
                Button("Cancel", role: .cancel) {}
            }
        }
        .tint(.wkViolet)
        .environment(\.colorScheme, .light)
    }
}

struct HowToPlayView: View {
    @Environment(Navigator.self) private var nav

    private struct Step: Identifiable {
        let id: Int
        let title: String
        let image: String
        let text: String
    }

    private let steps: [Step] = [
        Step(id: 1, title: "Pick two items", image: "icon_lab", text: "Choose any two different ingredients in the lab."),
        Step(id: 2, title: "Mix it up", image: "lab_mixing-burst", text: "Press Mix It Up! and watch the machine go."),
        Step(id: 3, title: "Meet your creature", image: "cr_special-donut__penguin",
             text: "Play with it, dress it up and collect them all!")
    ]

    var body: some View {
        ZStack {
            ScreenBackground(name: "collection")
            VStack(spacing: 14) {
                HStack { BackButton { nav.pop() }; Spacer() }
                WoodenSign(title: "How to Play", width: 270, size: 28)
                ForEach(steps) { step in
                    HStack(spacing: 14) {
                        Image(step.image).resizable().scaledToFit().frame(width: 86, height: 86)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(step.id). \(step.title)").font(WackyFont.game(22, relativeTo: .title3)).foregroundStyle(Color.wkOutline)
                            Text(step.text).font(WackyFont.game(16, relativeTo: .body)).foregroundStyle(Color.wkViolet)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.wkCream))
                    .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.wkSun, lineWidth: 4))
                    .accessibilityElement(children: .combine)
                }
                Spacer()
                WackyButton(title: "Let's Play!", plate: "yellow", icon: "play", height: 70, textSize: 28) {
                    nav.replaceTop(.lab(prefill: nil))
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 12)
            .frame(maxWidth: 520)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}
