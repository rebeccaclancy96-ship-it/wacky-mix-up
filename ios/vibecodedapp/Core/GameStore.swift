import Foundation
import Observation

private struct SaveData: Codable {
    var version = 3
    var discovered: [String] = []
    var selected: String?
    var legendaryID: String?
    var trophyAwarded: Bool?
    var pendingTrophyReveal: Bool?
    var pendingLegendaryReveal: Bool?
    var outfits: [String: [String: String]] = [:]
    var sound = false
    var music: Bool?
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
    var musicOn = true { didSet { save() } }
    var bubblePops = 0
    /// Separate from the 70 regular discoveries: one secret dragon per save, assigned once.
    private(set) var legendaryID: String?
    private(set) var trophyAwarded = false
    private(set) var pendingTrophyReveal = false
    private(set) var pendingLegendaryReveal = false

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
        awardTrophyIfEarned()
        save()
        return true
    }

    // MARK: Trophy and legendary

    var legendary: Legendary? { Legendary.find(legendaryID) }

    /// True for a regular discovered creature or the player's one chosen dragon. Everything locked is false.
    func isUnlocked(_ id: String) -> Bool {
        if let l = legendary, l.id == id { return true }
        return discovered.contains(id) && catalogue.isPlayable(id)
    }

    /// Everything the player can play with and dress up.
    var unlockedRecipes: [Recipe] { discoveredRecipes + (legendary.map { [$0.recipe] } ?? []) }

    /// Awards the trophy exactly once, as soon as all 70 supported recipes are discovered.
    private func awardTrophyIfEarned() {
        guard !trophyAwarded, !catalogue.playable.isEmpty, featuredFound >= catalogue.playable.count else { return }
        trophyAwarded = true
        pendingTrophyReveal = true
    }

    func finishTrophyReveal() {
        guard pendingTrophyReveal else { return }
        pendingTrophyReveal = false
        save()
    }

    /// Picks and saves the dragon on the first successful ritual; afterwards always returns the same one.
    /// Returns nil (and reveals nothing) if the save could not be written.
    func completeRitual() -> Legendary? {
        guard trophyAwarded else { return nil }
        if let existing = legendary { return existing }
        guard let pick = Legendary.all.randomElement() else { return nil }
        legendaryID = pick.id
        pendingLegendaryReveal = true
        if !commit() {
    
            pendingLegendaryReveal = false
            return nil
        }
        return pick
    }

    func finishLegendaryReveal() {
        guard pendingLegendaryReveal else { return }
        pendingLegendaryReveal = false
        save()
    }

    /// The creature currently chosen for the playground and wardrobe. Always an unlocked one, or nil.
    var activeRecipe: Recipe? {
        if let sel = selected, isUnlocked(sel) { return catalogue.anyRecipe(sel) }
        return unlockedRecipes.first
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
        legendaryID = nil
        trophyAwarded = false
        pendingTrophyReveal = false
        pendingLegendaryReveal = false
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
        legendaryID = Legendary.find(s.legendaryID)?.id
        trophyAwarded = s.trophyAwarded ?? false
        pendingTrophyReveal = s.pendingTrophyReveal ?? false
        pendingLegendaryReveal = (s.pendingLegendaryReveal ?? false) && legendaryID != nil
        if let sel = s.selected, isUnlocked(sel) { selected = sel } else { selected = nil }
        outfits = s.outfits.filter { catalogue.recipes[$0.key] != nil || Legendary.isLegendary($0.key) }
        musicOn = s.music ?? true
        soundOn = s.sound
        reduceMotion = s.reduceMotion
        awardTrophyIfEarned()
        if trophyAwarded != (s.trophyAwarded ?? false) { save() }
    }

    private func save() { _ = commit() }

    /// Writes the whole save in one step and checks it can be read back.
    @discardableResult
    private func commit() -> Bool {
        let s = SaveData(discovered: discovered, selected: selected, legendaryID: legendaryID,
                         trophyAwarded: trophyAwarded, pendingTrophyReveal: pendingTrophyReveal,
                         pendingLegendaryReveal: pendingLegendaryReveal, outfits: outfits,
                         sound: soundOn, music: musicOn, reduceMotion: reduceMotion)
        guard let data = try? JSONEncoder().encode(s) else { return false }
        UserDefaults.standard.set(data, forKey: defaultsKey)
        return UserDefaults.standard.data(forKey: defaultsKey) == data
    }
}
