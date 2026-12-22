import Foundation

/// The three secret dragons. Exactly one is assigned per save, once, by the Legendary Laboratory ritual.
struct Legendary: Identifiable, Sendable {
    enum Ability: Sendable { case rainbowBubbles, shootingStars, cloudFloat }

    let id: String
    let name: String
    let personality: String
    let snack: String
    let abilityName: String
    let ability: Ability
    /// Head anchor in the 320-space (270pt sprite box at 25,8) for wearables.
    let headAnchor: (CGFloat, CGFloat)

    var recipe: Recipe {
        Recipe(id: id, name: name, fun: abilityName, a: "rainbow", b: "star", featuredNumber: nil)
    }

    static let ritualIngredients: Set<String> = ["rainbow", "star", "cloud"]
    static let trophyID = "golden_laboratory_trophy"

    static let all: [Legendary] = [
        Legendary(id: "legendary_prism_puff", name: "Prism Puff", personality: "Bubbly and adventurous!",
                  snack: "Rainbow berries", abilityName: "Blows colourful rainbow bubbles",
                  ability: .rainbowBubbles, headAnchor: (149, 81)),
        Legendary(id: "legendary_stardust", name: "Stardust", personality: "Curious, sleepy and magical!",
                  snack: "Moon biscuits", abilityName: "Makes a gentle shower of shooting stars",
                  ability: .shootingStars, headAnchor: (163, 78)),
        Legendary(id: "legendary_nimbus_noodle", name: "Nimbus Noodle", personality: "Goofy, cuddly and bouncy!",
                  snack: "Cloud puffs", abilityName: "Floats on a soft little cloud",
                  ability: .cloudFloat, headAnchor: (190, 84))
    ]

    static func find(_ id: String?) -> Legendary? {
        guard let id else { return nil }
        return all.first { $0.id == id }
    }

    static func isLegendary(_ id: String) -> Bool { all.contains { $0.id == id } }
}
