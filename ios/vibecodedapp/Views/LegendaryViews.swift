import SwiftUI

/// The secret ritual room. Only trophy owners can enter.
struct LegendaryLabView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav

    @State private var slots: [String?] = [nil, nil, nil]
    @State private var pickingSlot: Int?
    @State private var committing = false
    @State private var phase = -1
    @State private var errorMessage: String?
    @State private var ritualTask: Task<Void, Never>?
    private let catalogue = Catalogue.shared

    private var ready: Bool {
        let chosen = slots.compactMap { $0 }
        return chosen.count == 3 && Set(chosen) == Legendary.ritualIngredients && !committing
    }

    var body: some View {
        ZStack {
            ScreenBackground(name: "laboratory")
            if store.trophyAwarded {
                content
                if phase >= 0 { LegendaryMixOverlay(phase: phase, reduceMotion: store.reduceMotion) }
            } else {
                lockedView
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: Binding(get: { pickingSlot.map(SlotRef.init) }, set: { pickingSlot = $0?.value })) { ref in
            IngredientPicker(allowed: allowed(for: ref.value)) { picked in
                slots[ref.value] = picked
                SoundPlayer.shared.play(.select, enabled: store.soundOn)
            }
        }
        .onAppear {
            if store.trophyAwarded, store.pendingLegendaryReveal { nav.replaceTop(.legendaryReveal(isFirst: true)) }
        }
        .onDisappear { ritualTask?.cancel(); ritualTask = nil; committing = false; phase = -1 }
    }

    private func allowed(for index: Int) -> Set<String> {
        var others = Set<String>()
        for (i, s) in slots.enumerated() where i != index { if let s { others.insert(s) } }
        return Legendary.ritualIngredients.subtracting(others)
    }

    private var lockedView: some View {
        VStack(spacing: 18) {
            HStack { BackButton { nav.pop() }; Spacer() }
            Spacer()
            Image(systemName: "lock.fill").font(.system(size: 60)).foregroundStyle(Color.wkSun)
            OutlinedText(text: "This door is locked!", size: 30)
            Text("Discover all 70 creatures to open it.").font(WackyFont.game(17, relativeTo: .body))
                .foregroundStyle(.white).shadow(color: .wkOutline, radius: 2, y: 1)
            Spacer()
        }
        .padding(.horizontal, 20)
        .accessibilityIdentifier("legendary-locked")
    }

    private var content: some View {
        VStack(spacing: 10) {
            HStack { BackButton { nav.pop() }; Spacer() }
            WoodenSign(title: "Legendary Laboratory", width: 300, size: 22)
            Image("legend_dragon_base").resizable().interpolation(.high).scaledToFit()
                .frame(maxHeight: 230)
                .shadow(color: .wkSun.opacity(0.7), radius: 24)
                .accessibilityLabel("The base dragon waiting for magic")
            Text("Add Rainbow, Star and Cloud!").font(WackyFont.game(20, relativeTo: .title3))
                .foregroundStyle(.white).shadow(color: .wkOutline, radius: 2, y: 1)
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { i in slotTile(i) }
            }
            if let errorMessage {
                Text(errorMessage).font(WackyFont.game(15, relativeTo: .body)).foregroundStyle(Color.wkSun)
            }
            Spacer(minLength: 0)
            WackyButton(title: "Mix the Magic!", plate: "lime", icon: "surprise", height: 70, textSize: 28, enabled: ready) {
                startRitual()
            }
            .accessibilityIdentifier("legendary-mix-button")
            .padding(.bottom, 14)
        }
        .padding(.horizontal, 18)
        .frame(maxWidth: 560)
        .disabled(committing)
    }

    private func slotTile(_ i: Int) -> some View {
        let ing = slots[i].flatMap { catalogue.byId[$0] }
        return Button {
            Haptics.tap()
            pickingSlot = i
        } label: {
            ZStack {
                if let ing {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(LinearGradient(colors: [Color(hex: 0x7A3BD0), Color(hex: 0x4B2490)], startPoint: .top, endPoint: .bottom))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color(hex: 0xE9D2FF), lineWidth: 3))
                    VStack(spacing: 0) {
                        Image(ing.imageName).resizable().scaledToFit().padding(12)
                        Text(ing.name).font(WackyFont.game(14, relativeTo: .caption)).foregroundStyle(.white).padding(.bottom, 6)
                    }
                } else {
                    Image("lab_ingredient-slot").resizable().scaledToFit()
                }
            }
            .frame(width: 104, height: 104)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(ing.map { "Magic slot \(i + 1): \($0.name). Tap to change." } ?? "Choose magic ingredient \(i + 1)")
        .accessibilityIdentifier("legend-slot-\(i + 1)")
    }

    private func startRitual() {
        guard ready, !committing else { return }
        committing = true
        errorMessage = nil
        // The dragon is chosen and saved before anything is shown. If saving fails nothing is revealed.
        guard let dragon = store.completeRitual() else {
            committing = false
            errorMessage = "Oops! The magic fizzled. Please try again."
            return
        }
        let isFirst = store.pendingLegendaryReveal
        Haptics.pop()
        SoundPlayer.shared.play(.mixStart, enabled: store.soundOn)
        let step = store.reduceMotion ? 0.35 : 0.95
        ritualTask = Task { @MainActor in
            for p in 0..<4 {
                phase = p
                try? await Task.sleep(for: .seconds(step))
                if Task.isCancelled { return }
            }
            phase = -1
            committing = false
            slots = [nil, nil, nil]
            store.selected = dragon.id
            nav.push(.legendaryReveal(isFirst: isFirst))
        }
    }
}

private struct SlotRef: Identifiable {
    let value: Int
    var id: Int { value }
}

/// Glowing potion, rainbow swirl, star shower, soft cloud puff. Gentle and never flashing.
struct LegendaryMixOverlay: View {
    let phase: Int
    let reduceMotion: Bool
    @State private var spin = false

    private let titles = ["Glowing potion...", "Rainbow swirl...", "Star shower...", "Soft cloud puff..."]

    var body: some View {
        ZStack {
            Color.wkNight.opacity(0.97).ignoresSafeArea()
            VStack(spacing: 24) {
                ZStack {
                    switch phase {
                    case 0:
                        Image("lab_mixing-burst").resizable().scaledToFit().frame(width: 260).blendMode(.screen)
                            .scaleEffect(spin ? 1.08 : 0.92)
                    case 1:
                        Image("ing_rainbow").resizable().scaledToFit().frame(width: 220)
                            .rotationEffect(.degrees(spin ? 360 : 0))
                    case 2:
                        ForEach(0..<9, id: \.self) { i in
                            Image("ing_star").resizable().scaledToFit().frame(width: 46 + CGFloat(i % 3) * 10)
                                .offset(x: CGFloat(i - 4) * 26, y: spin ? 110 : -130)
                                .opacity(spin ? 0.2 : 1)
                        }
                    default:
                        Image("ing_cloud").resizable().scaledToFit().frame(width: 230)
                            .scaleEffect(spin ? 1.25 : 0.8).opacity(spin ? 0.7 : 1)
                    }
                }
                .frame(height: 280)
                .id(phase)
                .transition(.opacity)
                OutlinedText(text: titles[min(max(phase, 0), 3)], size: 32)
            }
        }
        .onChange(of: phase, initial: true) {
            spin = false
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9)) { spin = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Making magic")
    }
}

/// "Wow! You discovered ..." for the one chosen dragon.
struct LegendaryRevealView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    let isFirst: Bool
    @State private var shown = false

    var body: some View {
        ZStack {
            ScreenBackground(name: "collection")
            if let l = store.legendary {
                VStack(spacing: 8) {
                    OutlinedText(text: isFirst ? "Wow! You discovered \(l.name)!" : "Say hi to \(l.name) again!",
                                 size: 28, fill: .wkSun, width: 3)
                        .padding(.top, 8)
                    LegendaryBadge()
                    CreatureView(recipe: l.recipe, outfit: store.outfit(for: l.id), size: 290, sparkles: true)
                        .scaleEffect(shown ? 1 : 0.2)
                        .frame(height: 300)
                    VStack(spacing: 6) {
                        Text(l.name).font(WackyFont.game(32, relativeTo: .largeTitle)).foregroundStyle(.white)
                            .shadow(color: .wkOutline, radius: 0, x: 2, y: 2)
                            .padding(.horizontal, 20).padding(.vertical, 4)
                            .background(Capsule().fill(Color.wkGrape)).overlay(Capsule().stroke(Color.wkOutline, lineWidth: 3))
                        Text(l.personality).font(WackyFont.game(17, relativeTo: .body)).foregroundStyle(Color.wkViolet)
                        Text("Loves \(l.snack.lowercased()). \(l.abilityName).")
                            .font(WackyFont.game(15, relativeTo: .callout)).foregroundStyle(Color.wkOutline)
                            .multilineTextAlignment(.center)
                    }
                    .padding(14).frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.wkCream))
                    .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.wkSun, lineWidth: 4))
                    Spacer(minLength: 0)
                    HStack(spacing: 10) {
                        WackyButton(title: "Play with Me", plate: "blue", icon: "playground", height: 60, textSize: 19) {
                            store.selected = l.id; nav.replaceTop(.playground)
                        }
                        WackyButton(title: "Dress Me Up", plate: "pink", icon: "dress-up", height: 60, textSize: 19) {
                            store.selected = l.id; nav.replaceTop(.dressUp)
                        }
                    }
                    WackyButton(title: "Home", plate: "purple", height: 52, textSize: 19) { nav.home() }
                        .padding(.bottom, 8)
                }
                .padding(.horizontal, 18).frame(maxWidth: 560)
                .overlay { ConfettiView(calm: store.reduceMotion).ignoresSafeArea() }
            } else {
                // Direct route without a dragon: nothing to reveal.
                VStack { HStack { BackButton { nav.pop() }; Spacer() }; Spacer() }.padding(.horizontal, 12)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            guard store.legendary != nil else { return }
            store.finishLegendaryReveal()
            if isFirst {
                SoundPlayer.shared.play(.reward, enabled: store.soundOn)
                Haptics.celebrate()
            }
            withAnimation(store.reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.7, dampingFraction: 0.55)) { shown = true }
        }
    }
}

/// Each dragon's own harmless playground magic. Triggered by any play action (and tapping the dragon).
struct AbilityEffects: View {
    let ability: Legendary.Ability?
    let tick: Int
    let calm: Bool
    @State private var bob = false

    var body: some View {
        ZStack {
            switch ability {
            case .cloudFloat?:
                Image("ing_cloud").resizable().scaledToFit().frame(width: 200)
                    .offset(y: bob ? 128 : 118).opacity(0.95)
                    .onAppear { if !calm { withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { bob = true } } }
            case .rainbowBubbles?:
                if tick > 0 { BubbleStream(calm: calm).id(tick) }
            case .shootingStars?:
                if tick > 0 { StarShower(calm: calm).id(tick) }
            case nil:
                EmptyView()
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct BubbleStream: View {
    let calm: Bool
    @State private var go = false
    private let colors: [Color] = [.wkMagenta, .wkSky, .wkSun, .wkLime, .wkGrape, .wkOrange, .wkSky, .wkMagenta]
    var body: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                Circle()
                    .fill(RadialGradient(colors: [.white.opacity(0.9), colors[i].opacity(0.55)], center: .init(x: 0.3, y: 0.3), startRadius: 1, endRadius: 24))
                    .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 2))
                    .frame(width: 26 + CGFloat(i % 3) * 8, height: 26 + CGFloat(i % 3) * 8)
                    .offset(x: CGFloat(i - 4) * 30 + 15, y: go ? -170 : 40)
                    .opacity(go ? 0 : 1)
            }
        }
        .onAppear { withAnimation(.easeOut(duration: calm ? 0.6 : 1.8)) { go = true } }
    }
}

private struct StarShower: View {
    let calm: Bool
    @State private var go = false
    var body: some View {
        ZStack {
            ForEach(0..<6, id: \.self) { i in
                Image(systemName: "star.fill").font(.system(size: 18 + CGFloat(i % 3) * 6))
                    .foregroundStyle(Color.wkSun).shadow(color: .white, radius: 4)
                    .offset(x: go ? CGFloat(i) * 20 - 20 : CGFloat(i) * 50 - 220, y: go ? 120 : -190 + CGFloat(i % 2) * 30)
                    .opacity(go ? 0 : 1)
            }
        }
        .onAppear { withAnimation(.easeIn(duration: calm ? 0.6 : 1.5)) { go = true } }
    }
}
