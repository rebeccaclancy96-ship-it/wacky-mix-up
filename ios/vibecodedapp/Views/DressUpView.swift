import SwiftUI

struct DressUpView: View {
    @Environment(GameStore.self) private var store
    @Environment(Navigator.self) private var nav
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var wiggle = 0
    @State private var note: String?
    @State private var noteTask: Task<Void, Never>?
    private let catalogue = Catalogue.shared
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    private var recipe: Recipe? { store.activeRecipe }

    var body: some View {
        if store.unlockedRecipes.isEmpty {
            NoCreaturesYetView(title: "Dress Up")
        } else {
            content
        }
    }

    private var content: some View {
        ZStack {
            ScreenBackground(name: "ingredients", tint: Color(hex: 0x4A1D6B))
            VStack(spacing: 6) {
                HStack {
                    BackButton { nav.pop() }
                    Spacer()
                    Button {
                        guard let r = recipe else { return }
                        Haptics.tap()
                        withAnimation(.snappy) { store.clearOutfit(r.id) }
                    } label: {
                        Text("Clear Outfit").font(WackyFont.game(16, relativeTo: .headline)).foregroundStyle(.white)
                            .padding(.horizontal, 16).frame(minHeight: 44)
                            .background(Capsule().fill(Color.wkMagenta))
                            .overlay(Capsule().stroke(Color.wkOutline, lineWidth: 3))
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityIdentifier("clear-outfit")
                }
                .padding(.horizontal, 12)
                WoodenSign(title: "Dress Up", width: 170, size: 22)
                CreatureStrip()
                stage
                wardrobe
            }
            .frame(maxWidth: 600)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var stage: some View {
        ZStack {
            if let r = recipe {
                CreatureView(recipe: r, outfit: store.outfit(for: r.id), size: sizeClass == .regular ? 460 : 300)
                    .scaleEffect(wiggle % 2 == 0 ? 1 : 1.04)
                    .animation(.spring(response: 0.3, dampingFraction: 0.5), value: wiggle)
                    .offset(y: 10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("bg_dress-up").resizable().scaledToFill().accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Color.wkSun, lineWidth: 4))
        .overlay(alignment: .top) {
            if let note {
                Text(note).font(WackyFont.game(16, relativeTo: .callout)).foregroundStyle(Color.wkOutline)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(Capsule().fill(Color.wkCream))
                    .overlay(Capsule().stroke(Color.wkSun, lineWidth: 3))
                    .padding(.top, 10).padding(.horizontal, 20)
                    .transition(.scale.combined(with: .opacity))
                    .accessibilityIdentifier("fit-note")
            }
        }
        .padding(.horizontal, 14)
    }

    private func label(_ acc: Accessory, ok: Bool, reason: String?, worn: Bool) -> String {
        if !ok { return "\(acc.name). Doesn't fit this creature. \(reason ?? "")" }
        return worn ? "\(acc.name), wearing. Tap to take off." : acc.name
    }

    private func showNote(_ text: String) {
        withAnimation(.spring) { note = text }
        noteTask?.cancel()
        noteTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            withAnimation { note = nil }
        }
    }

    private var wardrobe: some View {
        let worn = recipe.map { store.outfit(for: $0.id) } ?? [:]
        return VStack {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Accessory.all) { acc in tile(acc, worn: worn[acc.slot] == acc.id) }
            }
            .padding(.horizontal, 14).padding(.vertical, 4)
        }
    }

    private func tile(_ acc: Accessory, worn isWorn: Bool) -> some View {
        let fit = fitResult(acc)
        return Button { tapped(acc, fit: fit) } label: { tileLabel(acc, ok: fit.ok, worn: isWorn) }
            .buttonStyle(PressableStyle())
            .accessibilityLabel(label(acc, ok: fit.ok, reason: fit.reason, worn: isWorn))
            .accessibilityIdentifier("wear-" + acc.id)
    }

    private func fitResult(_ acc: Accessory) -> (ok: Bool, reason: String?) {
        guard let r = recipe else { return (false, nil) }
        return WardrobeFit.shared.compatibility(r.id, acc.id)
    }

    private func tapped(_ acc: Accessory, fit: (ok: Bool, reason: String?)) {
        guard let r = recipe else { return }
        guard fit.ok else {
            Haptics.tap()
            showNote(fit.reason ?? "This one doesn't fit \(r.name) yet.")
            return
        }
        Haptics.pop()
        SoundPlayer.shared.play(.wardrobe, enabled: store.soundOn)
        withAnimation(.snappy) { store.toggle(acc, on: r.id) }
        wiggle += 1
    }

    private func tileLabel(_ acc: Accessory, ok: Bool, worn isWorn: Bool) -> some View {
        VStack(spacing: 0) {
            Image(acc.imageName).resizable().scaledToFit().frame(height: 40)
            Text(acc.name).font(WackyFont.game(11, relativeTo: .caption2))
                .foregroundStyle(Color.wkOutline).lineLimit(1).minimumScaleFactor(0.6)
        }
        .opacity(ok ? 1 : 0.38)
        .padding(.horizontal, 4).padding(.vertical, 6).frame(maxWidth: .infinity, minHeight: 66)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(isWorn ? Color.wkSun : Color.wkCream))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(isWorn ? Color.white : Color.wkGrape, lineWidth: 3))
        .overlay(alignment: .topTrailing) {
            if isWorn && ok {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.wkLime, Color.wkOutline).padding(4)
            } else if !ok {
                Image(systemName: "lock.fill").font(.caption).foregroundStyle(Color.wkGrape).padding(6)
            }
        }
    }
}
