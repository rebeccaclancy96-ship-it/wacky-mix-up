import Foundation

enum Slot: String, CaseIterable, Codable, Sendable {
    case head, face, neck, body, back, hand
}

struct Accessory: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let slot: Slot
    var imageName: String { "acc_" + id }

    static let all: [Accessory] = [
        Accessory(id: "cap", name: "Paw Cap", slot: .head),
        Accessory(id: "crown", name: "Royal Crown", slot: .head),
        Accessory(id: "wizard-hat", name: "Wizard Hat", slot: .head),
        Accessory(id: "sunglasses", name: "Cool Shades", slot: .face),
        Accessory(id: "pink-bow", name: "Pink Bow", slot: .head),
        Accessory(id: "bow-tie", name: "Bow Tie", slot: .neck),
        Accessory(id: "scarf", name: "Cosy Scarf", slot: .neck),
        Accessory(id: "medal", name: "Gold Medal", slot: .neck),
        Accessory(id: "donut-ring", name: "Donut Float", slot: .body),
        Accessory(id: "swim-ring", name: "Splash Ring", slot: .body),
        Accessory(id: "wings", name: "Fairy Wings", slot: .back),
        Accessory(id: "wand", name: "Magic Wand", slot: .hand)
    ]
    static let byId = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
}
