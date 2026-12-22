import SwiftUI

struct LabView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    let prefill: String?

    @State private var slotA: String?
    @State private var slotB: String?
    @State private var pickingSlot: Int?
    @State private var mixing = false
    @State private var mixProgress = 0.0
    @State private var mixTask: Task<Void, Never>?

    private let catalogue = Catalogue.shared

    private var canMix: Bool {
        guard let a = slotA, let b = slotB, !mixing else { return false }
        return catalogue.playableRecipe(a, b) != nil
    }

    /// Ingredients the player may choose for a slot: only those that make a finished creature.
    private func allowed(forSlot index: Int) -> Set<String> {
        let other = index == 0 ? slotB : slotA
        if let other { return catalogue.mates(of: other) }
        return catalogue.firstOptions
    }

    var body: some View {
        ZStack {
            ScreenBackground(name: "laboratory")
            VStack(spacing: 10) {
                topBar
                WoodenSign(title: "Wacky Laboratory", width: 280, size: 26)
                machine
                    .frame(maxHeight: 195)
                panel
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: 560)
            .disabled(mixing)

            if mixing { MixingOverlay(a: slotA, b: slotB, progress: mixProgress, reduceMotion: store.reduceMotion) }
        }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: Binding(get: { pickingSlot.map(SlotID.init) }, set: { pickingSlot = $0?.value })) { slot in
            IngredientPicker(allowed: allowed(forSlot: slot.value)) { picked in
                if slot.value == 0 { slotA = picked } else { slotB = picked }
                SoundPlayer.shared.play(.select, enabled: store.soundOn)
            }
        }
        .onAppear { applyPrefill() }
        .onDisappear { cancelMix() }
    }

    private var topBar: some View {
        HStack { BackButton { nav.pop() }; Spacer() }
    }

    private var machine: some View {
        Image("home_machine").resizable().scaledToFit().accessibilityHidden(true)
    }

    private var panel: some View {
        VStack(spacing: 14) {
            Text("Choose 2 ingredients to mix!")
                .font(WackyFont.game(20, relativeTo: .title3))
                .foregroundStyle(.white).multilineTextAlignment(.center)
                .shadow(color: .wkOutline, radius: 2, y: 1)
            HStack(spacing: 10) {
                slotTile(slotA, index: 0)
                OutlinedText(text: "+", size: 44, fill: .wkSun, width: 3)
                    .accessibilityHidden(true)
                slotTile(slotB, index: 1)
            }
            HStack(spacing: 10) {
                WackyButton(title: "Mix It Up!", plate: "lime", height: 66, textSize: 26, enabled: canMix) { startMix() }
                    .accessibilityIdentifier("mix-it-up-button")
                WackyButton(title: "Surprise", plate: "purple", icon: "surprise", height: 66, textSize: 18) { surprise() }
                    .frame(maxWidth: 160)
                    .accessibilityIdentifier("surprise-mix-button")
            }
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0x5A2AA8), Color(hex: 0x3A1A78)], startPoint: .top, endPoint: .bottom))
                .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Color(hex: 0xB77CFF), lineWidth: 4))
                .shadow(color: .black.opacity(0.4), radius: 8, y: 4)
        }
    }

    private func slotTile(_ id: String?, index: Int) -> some View {
        let ingredient = id.flatMap { catalogue.byId[$0] }
        return Button {
            Haptics.tap()
            SoundPlayer.shared.play(.tap, enabled: store.soundOn)
            pickingSlot = index
        } label: {
            ZStack {
                if ingredient == nil {
                    Image("lab_ingredient-slot").resizable().scaledToFit()
                } else {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(LinearGradient(colors: [Color(hex: 0x7A3BD0), Color(hex: 0x4B2490)], startPoint: .top, endPoint: .bottom))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color(hex: 0xE9D2FF), lineWidth: 3))
                        .padding(4)
                }
                if let ingredient {
                    VStack(spacing: 0) {
                        Image(ingredient.imageName).resizable().scaledToFit().padding(14)
                            .transition(.scale.combined(with: .opacity))
                        Text(ingredient.name).font(WackyFont.game(15, relativeTo: .caption))
                            .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.7)
                            .padding(.bottom, 8)
                    }
                }
            }
            .frame(width: 128, height: 124)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: id)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(ingredient.map { "Ingredient \(index + 1): \($0.name). Tap to change." } ?? "Choose ingredient \(index + 1)")
        .accessibilityIdentifier("slot-\(index + 1)")
        .contextMenu {
            if ingredient != nil {
                Button("Remove", role: .destructive) { if index == 0 { slotA = nil } else { slotB = nil } }
            }
        }
        .overlay(alignment: .topTrailing) {
            if ingredient != nil {
                Button {
                    Haptics.tap()
                    if index == 0 { slotA = nil } else { slotB = nil }
                } label: {
                    Image(systemName: "xmark.circle.fill").font(.system(size: 26))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.wkMagenta)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Remove ingredient \(index + 1)")
                .offset(x: 10, y: -10)
            }
        }
    }

    // MARK: Actions

    private func applyPrefill() {
        guard let prefill, slotA == nil, slotB == nil, let r = catalogue.recipes[prefill],
              catalogue.isPlayable(r.id) else { return }
        slotA = r.a; slotB = r.b
    }

    private func surprise() {
        guard let r = catalogue.playable.randomElement() else { return }
        let flip = Bool.random()
        slotA = flip ? r.a : r.b
        slotB = flip ? r.b : r.a
        SoundPlayer.shared.play(.select, enabled: store.soundOn)
        Haptics.pop()
    }

    private func startMix() {
        guard canMix, let a = slotA, let b = slotB, let recipe = catalogue.playableRecipe(a, b) else { return }
        mixing = true
        mixProgress = 0
        SoundPlayer.shared.play(.mixStart, enabled: store.soundOn)
        Haptics.pop()
        let duration = store.reduceMotion ? 0.4 : 1.4
        withAnimation(.linear(duration: duration)) { mixProgress = 1 }
        mixTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            let isNew = store.discover(recipe.id)
            store.selected = recipe.id
            mixing = false
            SoundPlayer.shared.play(isNew ? .reward : .reveal, enabled: store.soundOn)
            Haptics.celebrate()
            nav.push(.reveal(id: recipe.id, isNew: isNew))
            // Fresh lab when the player comes back to mix again.
            slotA = nil; slotB = nil
        }
    }

    private func cancelMix() {
        mixTask?.cancel()
        mixTask = nil
        mixing = false
    }
}

private struct SlotID: Identifiable {
    let value: Int
    var id: Int { value }
}

/// Two specimen capsules, glowing pipes and a paw-print burst. Gentle, never flashing.
struct MixingOverlay: View {
    let a: String?
    let b: String?
    let progress: Double
    let reduceMotion: Bool
    @State private var spin = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color.wkNight.opacity(0.98).ignoresSafeArea()
            VStack(spacing: 18) {
                HStack(spacing: 22) {
                    capsule("lab_blue-chamber", a)
                    capsule("lab_pink-chamber", b)
                }
                ZStack {
                    Image("lab_mixing-burst").resizable().scaledToFit()
                        .frame(width: 210)
                        .rotationEffect(.degrees(spin ? 360 : 0))
                        .scaleEffect(pulse ? 1.08 : 0.94)
                        .blendMode(.screen)
                }
                OutlinedText(text: "Mixing...", size: 34)
                ProgressView(value: progress)
                    .tint(.wkLime).scaleEffect(y: 3.5)
                    .padding(.horizontal, 60)
            }
        }
        .transition(.opacity)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) { spin = true }
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) { pulse = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mixing your creature")
    }

    private func capsule(_ frame: String, _ id: String?) -> some View {
        ZStack {
            Image(frame).resizable().scaledToFit()
            if let id, let ing = Catalogue.shared.byId[id] {
                Image(ing.imageName).resizable().scaledToFit().padding(.horizontal, 22).offset(y: -6)
                    .offset(y: pulse ? -4 : 4)
            }
        }
        .frame(width: 130, height: 210)
    }
}
