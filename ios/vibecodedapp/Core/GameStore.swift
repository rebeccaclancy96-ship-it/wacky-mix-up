import Foundation
import Observation

private struct SaveData: Codable {
    var version = 2
    var discovered: [String] = []
    var selected: String?
    var outfits: [String: [String: String]] = [:]
    var sound = false
    var reduceMotion = false
}

@MainActor
@Observable
final class GameStore {
    /// The one shared discovery list. Empty for a brand-new player; nothing is ever unlocked by viewing.
    private(set) var discovered: [String] = []
    var selected: String? { didSet { save() } }
    private(set) var outfits: [String: [String: String]] = [:]
    var soundOn = false { didSet { save() } }
    var reduceMotion = false { didSet { save() } }
    var bubblePops = 0

    private let catalogue = Catalogue.shared
    private let defaultsKey = "wacky.save.v1"

    init() { load() }

    // MARK: Discovery

    func isDiscovered(_ id: String) -> Bool { discovered.contains(id) }

    /// Returns true when the creature is new to the collection.
    @discardableResult
    func discover(_ id: String) -> Bool {
        guard catalogue.isPlayable(id), !discovered.contains(id) else { return false }
        discovered.append(id)
        save()
        return true
    }

    /// The creature currently chosen for the playground and wardrobe. Always an unlocked one, or nil.
    var activeRecipe: Recipe? {
        if let sel = selected, discovered.contains(sel), catalogue.isPlayable(sel) { return catalogue.recipes[sel] }
        return discoveredRecipes.first
    }

    /// Finished creatures the player has found.
    var discoveredRecipes: [Recipe] { discovered.compactMap { catalogue.recipes[$0] }.filter { catalogue.isPlayable($0.id) } }
    /// Saved from an earlier version and still waiting for a painted redraw. Never deleted.
    var legacyRecipes: [Recipe] { discovered.compactMap { catalogue.recipes[$0] }.filter { !catalogue.isPlayable($0.id) } }
    var featuredFound: Int { catalogue.playable.filter { isDiscovered($0.id) }.count }

    // MARK: Outfits

    func outfit(for id: String) -> [Slot: String] {
        var out: [Slot: String] = [:]
        for (k, v) in outfits[id] ?? [:] {
            if let slot = Slot(rawValue: k), let acc = Accessory.byId[v], acc.slot == slot { out[slot] = v }
        }
        return out
    }

    /// Wear an item; tapping the worn item takes it off. Returns true if now worn.
    @discardableResult
    func toggle(_ acc: Accessory, on id: String) -> Bool {
        var o = outfits[id] ?? [:]
        let worn = o[acc.slot.rawValue] == acc.id
        if worn { o.removeValue(forKey: acc.slot.rawValue) } else { o[acc.slot.rawValue] = acc.id }
        outfits[id] = o.isEmpty ? nil : o
        save()
        return !worn
    }

    func clearOutfit(_ id: String) {
        outfits[id] = nil
        save()
    }

    func resetAll() {
        discovered = []
        selected = nil
        outfits = [:]
        bubblePops = 0
        save()
    }

    // MARK: Persistence

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey),
              let s = try? JSONDecoder().decode(SaveData.self, from: data) else { return }
        var seen = Set<String>()
        let list = s.discovered.filter { catalogue.recipes[$0] != nil && seen.insert($0).inserted }
        discovered = list
        if let sel = s.selected, list.contains(sel), catalogue.isPlayable(sel) { selected = sel } else { selected = nil }
        outfits = s.outfits.filter { catalogue.recipes[$0.key] != nil }
        soundOn = s.sound
        reduceMotion = s.reduceMotion
    }

    private func save() {
        let s = SaveData(discovered: discovered, selected: selected, outfits: outfits,
                         sound: soundOn, reduceMotion: reduceMotion)
        if let data = try? JSONEncoder().encode(s) {
            UserDefaults.standard.set(data, forKey: defaultsKey)
        }
    }
}
