import SwiftUI

/// Horizontal picker of discovered creatures, shared by Playground and Dress Up.
struct CreatureStrip: View {
    @Environment(GameStore.self) private var store
    var onSelect: () -> Void = {}

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(store.unlockedRecipes) { r in
                        Button {
                            Haptics.tap()
                            store.selected = r.id
                            onSelect()
                        } label: {
                            CreatureView(recipe: r, outfit: store.outfit(for: r.id), size: 60)
                                .padding(6)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(store.activeRecipe?.id == r.id ? Color.wkSun : Color.wkViolet.opacity(0.85)))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(store.activeRecipe?.id == r.id ? Color.white : Color.wkGrape, lineWidth: 3))
                        }
                        .buttonStyle(PressableStyle())
                        .id(r.id)
                        .accessibilityLabel(r.name)
                        .accessibilityAddTraits(store.activeRecipe?.id == r.id ? [.isSelected] : [])
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 4)
            }
            .onAppear { if let id = store.activeRecipe?.id { proxy.scrollTo(id, anchor: .center) } }
        }
        .frame(height: 84)
    }
}

private struct Bubble: Identifiable {
    let id = UUID()
    let x: CGFloat
    let size: CGFloat
    let color: Color
    let delay: Double
}

private enum PlayAction { case none, dance, tickle, bounce, nap, feed }

private struct Pose {
    var y: CGFloat = 0
    var rotation: Double = 0
    var scaleX: CGFloat = 1
    var scaleY: CGFloat = 1
}

struct PlaygroundView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    @Environment(\.horizontalSizeClass) private var sizeClass

    @State private var action: PlayAction = .none
    @State private var trigger = 0
    @State private var message: String?
    @State private var napping = false
    @State private var bubbles: [Bubble] = []
    @State private var pops = 0
    @State private var showFood = false
    @State private var foodItem = "banana"
    @State private var hearts = false
    @State private var resetTask: Task<Void, Never>?
    @State private var asleepBreath = false
    @State private var abilityTick = 0

    private let catalogue = Catalogue.shared
    private let foods = ["banana", "pizza", "donut", "strawberry"]
    private let bubbleColors: [Color] = [.wkSky, .wkMagenta, .wkSun, .wkLime, .wkGrape, .wkOrange]

    private var recipe: Recipe? { store.activeRecipe }

    var body: some View {
        if store.unlockedRecipes.isEmpty {
            NoCreaturesYetView(title: "Playground")
        } else {
            content
        }
    }

    private var content: some View {
        ZStack {
            ScreenBackground(name: "ingredients", tint: Color(hex: 0x1D6B3A))
            VStack(spacing: 6) {
                HStack {
                    BackButton { cancelAll(); nav.pop() }
                    Spacer()
                    Label("\(pops)", systemImage: "bubbles.and.sparkles.fill")
                        .font(WackyFont.game(18, relativeTo: .headline)).foregroundStyle(.white)
                        .padding(.horizontal, 14).frame(minHeight: 44)
                        .background(Capsule().fill(Color.wkViolet.opacity(0.9)))
                        .accessibilityLabel("Bubbles popped: \(pops)")
                        .accessibilityIdentifier("pop-count")
                }
                .padding(.horizontal, 12)
                WoodenSign(title: "Playground", width: 190, size: 22)
                CreatureStrip { resetPose() }
                stage
                controls
            }
            .frame(maxWidth: 600)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear { cancelAll() }
    }

    // MARK: Stage

    private var stage: some View {
        ZStack {
            if let r = recipe {
                AbilityEffects(ability: Legendary.find(r.id)?.ability, tick: abilityTick, calm: store.reduceMotion)
                creature(r)
                if let message {
                    Text(message).font(WackyFont.game(20, relativeTo: .title3)).foregroundStyle(Color.wkOutline)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(Capsule().fill(Color.wkCream))
                        .overlay(Capsule().stroke(Color.wkSun, lineWidth: 3))
                        .offset(y: -140).transition(.scale.combined(with: .opacity))
                }
                if showFood {
                    Image("ing_" + foodItem).resizable().scaledToFit().frame(width: 70)
                        .offset(x: 70, y: 70).transition(.scale)
                }
                if hearts { HeartBurst().allowsHitTesting(false) }
                if napping {
                    OutlinedText(text: "Zzz", size: 30, fill: .wkSky).offset(x: 80, y: -110)
                }
            }
            GeometryReader { geo in
                ForEach(bubbles) { b in
                    FloatingBubble(bubble: b, height: geo.size.height, width: geo.size.width) { pop(b) }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("bg_playground").resizable().scaledToFill().accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Color.wkSun, lineWidth: 4))
        .padding(.horizontal, 14)
    }

    private func creature(_ r: Recipe) -> some View {
        CreatureView(recipe: r, outfit: store.outfit(for: r.id), size: sizeClass == .regular ? 440 : 250)
            .scaleEffect(napping ? (asleepBreath ? 1.03 : 0.97) : 1, anchor: .bottom)
            .keyframeAnimator(initialValue: Pose(), trigger: trigger) { content, p in
                content.scaleEffect(x: p.scaleX, y: p.scaleY, anchor: .bottom)
                    .rotationEffect(.degrees(p.rotation), anchor: .bottom)
                    .offset(y: p.y)
            } keyframes: { _ in
                let m = motion(for: action)
                KeyframeTrack(\.rotation) {
                    LinearKeyframe(-m.rot, duration: 0.2)
                    LinearKeyframe(m.rot, duration: 0.4)
                    LinearKeyframe(-m.rot, duration: 0.4)
                    LinearKeyframe(m.rot, duration: 0.4)
                    LinearKeyframe(0, duration: 0.2)
                }
                KeyframeTrack(\.y) {
                    CubicKeyframe(-m.jump, duration: 0.3)
                    CubicKeyframe(0, duration: 0.3)
                    CubicKeyframe(-m.jump * 0.6, duration: 0.3)
                    CubicKeyframe(0, duration: 0.3)
                    CubicKeyframe(-m.jump * 0.3, duration: 0.3)
                    CubicKeyframe(0, duration: 0.3)
                }
                KeyframeTrack(\.scaleX) {
                    CubicKeyframe(m.sx, duration: 0.15)
                    CubicKeyframe(1, duration: 0.2)
                    CubicKeyframe(1 + (m.sx - 1) * 0.5, duration: 0.15)
                    CubicKeyframe(1, duration: 0.3)
                }
                KeyframeTrack(\.scaleY) {
                    CubicKeyframe(m.sy, duration: 0.15)
                    CubicKeyframe(1, duration: 0.2)
                    CubicKeyframe(1 + (m.sy - 1) * 0.5, duration: 0.15)
                    CubicKeyframe(1, duration: 0.3)
                }
            }
            .offset(y: 24)
            .onTapGesture { run(.tickle) }
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel("\(r.name). Tap to tickle.")
            .accessibilityIdentifier("creature")
    }

    private struct Motion {
        var rot: Double = 0
        var jump: CGFloat = 0
        var sx: CGFloat = 1
        var sy: CGFloat = 1
    }

    private func motion(for action: PlayAction) -> Motion {
        let calm = store.reduceMotion
        switch action {
        case .dance: return Motion(rot: calm ? 5 : 12, jump: calm ? 6 : 20)
        case .tickle: return Motion(sx: 1.12, sy: 0.9)
        case .bounce: return Motion(jump: calm ? 25 : 100, sx: 0.96, sy: 1.08)
        case .feed: return Motion(sx: 0.94, sy: 1.1)
        case .nap, .none: return Motion()
        }
    }

    // MARK: Controls

    private var controls: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                actionButton("Dance", "music.note", .wkMagenta) { run(.dance) }
                actionButton("Tickle", "hand.point.up.left.fill", .wkSky) { run(.tickle) }
                actionButton("Bounce", "arrow.up.circle.fill", .wkLime) { run(.bounce) }
            }
            HStack(spacing: 8) {
                actionButton(napping ? "Wake" : "Nap", "moon.zzz.fill", .wkGrape) { toggleNap() }
                Menu {
                    ForEach(foods, id: \.self) { f in
                        Button(catalogue.byId[f]?.name ?? f) { feed(f) }
                    }
                } label: {
                    pill("Feed", "fork.knife", .wkOrange)
                }
                .accessibilityLabel("Feed")
                actionButton("Pop Bubbles", "circle.hexagongrid.fill", .wkSun, dark: true) { spawnBubbles() }
            }
        }
        .padding(.horizontal, 14).padding(.bottom, 8)
    }

    private func pill(_ title: String, _ symbol: String, _ color: Color, dark: Bool = false) -> some View {
        VStack(spacing: 2) {
            Image(systemName: symbol).font(.system(size: 22, weight: .bold))
            Text(title).font(WackyFont.game(13, relativeTo: .caption)).lineLimit(1).minimumScaleFactor(0.7)
        }
        .foregroundStyle(dark ? Color.wkOutline : .white)
        .frame(maxWidth: .infinity, minHeight: 58)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(color.gradient))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.wkOutline, lineWidth: 3))
        .shadow(color: .black.opacity(0.3), radius: 2, y: 2)
    }

    private func actionButton(_ title: String, _ symbol: String, _ color: Color, dark: Bool = false,
                              _ act: @escaping () -> Void) -> some View {
        Button { Haptics.tap(); act() } label: { pill(title, symbol, color, dark: dark) }
            .buttonStyle(PressableStyle())
            .accessibilityLabel(title)
            .accessibilityIdentifier("play-" + title.lowercased().replacingOccurrences(of: " ", with: "-"))
    }

    // MARK: Behaviour

    private func run(_ a: PlayAction) {
        abilityTick += 1
        if napping { napping = false }
        action = a
        trigger += 1
        let sfx: SoundEffect = switch a {
        case .dance: .dance
        case .tickle: .giggle
        case .bounce: .bounce
        case .feed: .feed
        default: .tap
        }
        SoundPlayer.shared.play(sfx, enabled: store.soundOn)
        let lines: [PlayAction: [String]] = [
            .dance: ["Wiggle wiggle!", "Look at me go!", "Boogie time!"],
            .tickle: ["Hee hee hee!", "That tickles!", "Giggle giggle!"],
            .bounce: ["Boing!", "Wheee!", "Up, up, up!"]
        ]
        say(lines[a]?.randomElement())
        if a == .tickle { burstHearts() }
    }

    private func toggleNap() {
        napping.toggle()
        SoundPlayer.shared.play(.nap, enabled: store.soundOn)
        if napping {
            say("Zzz... so sleepy...")
            if !store.reduceMotion {
                withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { asleepBreath = true }
            }
        } else {
            asleepBreath = false
            say("Good morning!")
        }
    }

    private func feed(_ food: String) {
        napping = false
        foodItem = food
        withAnimation(.spring) { showFood = true }
        let line: [String: String] = [
            "banana": "Ooh, a banana! Peel-ing great!", "pizza": "Pizza! Extra cheesy!",
            "donut": "A donut! Sprinkle party!", "strawberry": "Yum, a juicy strawberry!"
        ]
        resetTask?.cancel()
        resetTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            run(.feed)
            say(line[food])
            withAnimation(.easeOut(duration: 0.3)) { showFood = false }
        }
    }

    private func say(_ text: String?) {
        guard let text else { return }
        withAnimation(.spring) { message = text }
        resetTask?.cancel()
        resetTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.8))
            guard !Task.isCancelled else { return }
            withAnimation { message = nil }
        }
    }

    private func burstHearts() {
        withAnimation { hearts = true }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            withAnimation { hearts = false }
        }
    }

    private func spawnBubbles() {
        SoundPlayer.shared.play(.bubblePop, enabled: store.soundOn)
        let fresh = (0..<6).map { i in
            Bubble(x: CGFloat.random(in: 0.08...0.92), size: CGFloat.random(in: 54...78),
                   color: bubbleColors[i % bubbleColors.count], delay: Double(i) * 0.12)
        }
        bubbles.append(contentsOf: fresh)
        if bubbles.count > 18 { bubbles.removeFirst(bubbles.count - 18) }
    }

    private func pop(_ b: Bubble) {
        guard bubbles.contains(where: { $0.id == b.id }) else { return }
        bubbles.removeAll { $0.id == b.id }
        pops += 1
        store.bubblePops += 1
        Haptics.pop()
        SoundPlayer.shared.play(.bubblePop, enabled: store.soundOn)
    }

    private func resetPose() {
        napping = false; asleepBreath = false; action = .none; trigger += 1
    }

    private func cancelAll() {
        resetTask?.cancel()
        resetTask = nil
        napping = false
        bubbles.removeAll()
    }
}

private struct FloatingBubble: View {
    let bubble: Bubble
    let height: CGFloat
    let width: CGFloat
    let onPop: () -> Void
    @State private var risen = false

    var body: some View {
        Button(action: onPop) {
            Circle()
                .fill(RadialGradient(colors: [.white.opacity(0.9), bubble.color.opacity(0.55)],
                                     center: UnitPoint(x: 0.3, y: 0.3), startRadius: 2, endRadius: bubble.size * 0.7))
                .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 2.5))
                .frame(width: bubble.size, height: bubble.size)
                .frame(width: 64, height: max(64, bubble.size))
        }
        .buttonStyle(.plain)
        .position(x: bubble.x * width, y: risen ? height * 0.12 : height + 40)
        .accessibilityLabel("Bubble. Tap to pop.")
        .onAppear {
            withAnimation(.easeOut(duration: 5.5).delay(bubble.delay)) { risen = true }
        }
    }
}

private struct HeartBurst: View {
    @State private var up = false
    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { i in
                Image(systemName: "heart.fill").foregroundStyle(Color.wkMagenta).font(.title)
                    .offset(x: CGFloat(i - 2) * 38, y: up ? -150 : -40)
                    .opacity(up ? 0 : 1)
            }
        }
        .onAppear { withAnimation(.easeOut(duration: 1)) { up = true } }
    }
}
