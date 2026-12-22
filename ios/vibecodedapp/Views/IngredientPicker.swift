import SwiftUI

struct IngredientPicker: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(GameStore.self) private var store
    let blocked: String?
    let onPick: (String) -> Void

    @State private var group = Catalogue.groupOrder[0]
    private let catalogue = Catalogue.shared
    private let columns = [GridItem(.adaptive(minimum: 96, maximum: 140), spacing: 10)]

    private static let chipColors: [Color] = [.wkSun, .wkGrape, .wkSky, .wkLime, .wkOrange, .wkMagenta, .wkSky, .wkLime]

    var body: some View {
        ZStack {
            ScreenBackground(name: "ingredients")
            VStack(spacing: 8) {
                HStack {
                    BackButton { dismiss() }
                    Spacer()
                }
                WoodenSign(title: "Pick Your Ingredients", width: 250, size: 20)
                chips
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(catalogue.ingredients(in: group)) { ing in tile(ing) }
                    }
                    .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
                }
                .id(group)
            }
            .frame(maxWidth: 600)
        }
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(Catalogue.groupOrder.enumerated()), id: \.element) { index, g in
                    Button {
                        Haptics.tap()
                        SoundPlayer.shared.play(.tap, enabled: store.soundOn)
                        withAnimation(.snappy) { group = g }
                    } label: {
                        Text(g)
                            .font(WackyFont.game(15, relativeTo: .subheadline))
                            .foregroundStyle(group == g ? Color.wkOutline : .white)
                            .padding(.horizontal, 14).frame(minHeight: 44)
                            .background(Capsule().fill(group == g ? Self.chipColors[index] : Color.wkViolet.opacity(0.85)))
                            .overlay(Capsule().stroke(group == g ? Color.white : Color.wkGrape, lineWidth: 2.5))
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityLabel(g)
                    .accessibilityAddTraits(group == g ? [.isSelected] : [])
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 52)
    }

    private func tile(_ ing: Ingredient) -> some View {
        let isBlocked = ing.id == blocked
        return Button {
            guard !isBlocked else { Haptics.tap(); return }
            Haptics.pop()
            onPick(ing.id)
            dismiss()
        } label: {
            ZStack {
                Image("frame_ingredient-card").resizable().scaledToFit()
                VStack(spacing: 2) {
                    Image(ing.imageName).resizable().scaledToFit().padding(.horizontal, 14).padding(.top, 14)
                    Text(ing.name).font(WackyFont.game(14, relativeTo: .caption))
                        .foregroundStyle(Color.wkOutline).lineLimit(1).minimumScaleFactor(0.65)
                        .padding(.bottom, 20).padding(.horizontal, 10)
                }
            }
            .opacity(isBlocked ? 0.4 : 1)
            .overlay(alignment: .topTrailing) {
                if isBlocked {
                    Image(systemName: "checkmark.circle.fill").font(.title2)
                        .foregroundStyle(Color.wkLime, Color.wkOutline).padding(6)
                }
            }
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(ing.name + (isBlocked ? ", already chosen" : ""))
        .accessibilityIdentifier("ingredient-" + ing.id)
    }
}
