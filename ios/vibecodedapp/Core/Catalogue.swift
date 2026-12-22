import Foundation
import UIKit

struct Ingredient: Identifiable, Hashable, Sendable, Decodable {
    let id: String
    let name: String
    let group: String
    let kind: String
    var isBuddy: Bool { kind == "buddy" }
    var imageName: String { "ing_" + id }
}

struct Recipe: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let fun: String
    /// Ingredient ids in drawing order (first one can become the head).
    let a: String
    let b: String
    let featuredNumber: Int?
    var isFeatured: Bool { featuredNumber != nil }
}

private struct CatalogueFile: Decodable {
    struct Featured: Decodable { let id, a, b, name, fun: String; let number: Int }
    let ingredients: [Ingredient]
    let featured: [Featured]
    let pairs: [[String]]
}

/// All game data. Built once from the bundled catalogue, no network involved.
struct Catalogue: Sendable {
    static let shared = Catalogue()
    static let groupOrder = ["Animals", "Wild Animals", "Dinosaurs", "Sea Creatures",
                             "Food & Treats", "Magical & Fantasy", "Objects & Chaos", "Bonus Buddies"]

    let ingredients: [Ingredient]
    let byId: [String: Ingredient]
    let recipes: [String: Recipe]
    let featured: [Recipe]
    let allRecipes: [Recipe]
    /// Recipes with finished, painted art. Only these can be mixed.
    let playable: [Recipe]
    let playableIDs: Set<String>

    var totalPairs: Int { allRecipes.count }

    static func key(_ a: String, _ b: String) -> String {
        a < b ? a + "__" + b : b + "__" + a
    }

    func isPlayable(_ id: String) -> Bool { playableIDs.contains(id) }

    /// Any creature that can be drawn: the 70 regular recipes or one of the three legendary dragons.
    func anyRecipe(_ id: String) -> Recipe? {
        if let r = recipes[id] { return r }
        return Legendary.find(id)?.recipe
    }

    /// Ingredients that belong to at least one finished recipe.
    var firstOptions: Set<String> { Set(playable.flatMap { [$0.a, $0.b] }) }

    /// Ingredients that can be mixed with `first` into a finished recipe.
    func mates(of first: String) -> Set<String> {
        Set(playable.compactMap { r in r.a == first ? r.b : (r.b == first ? r.a : nil) })
    }

    /// The finished recipe for two ingredients, in either order.
    func playableRecipe(_ a: String, _ b: String) -> Recipe? {
        guard let r = recipe(a, b), playableIDs.contains(r.id) else { return nil }
        return r
    }

    func ingredients(in group: String) -> [Ingredient] {
        ingredients.filter { $0.group == group }
    }

    func recipe(_ a: String, _ b: String) -> Recipe? {
        guard a != b else { return nil }
        return recipes[Self.key(a, b)]
    }

    func ingredient(_ id: String) -> Ingredient? { byId[id] }

    func parts(of recipeID: String) -> (Ingredient, Ingredient)? {
        guard let r = recipes[recipeID], let x = byId[r.a], let y = byId[r.b] else { return nil }
        return (x, y)
    }

    private init() {
        guard let url = Bundle.main.url(forResource: "catalogue", withExtension: "json")
                ?? Bundle.main.url(forResource: "catalogue", withExtension: "json", subdirectory: "Resources"),
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(CatalogueFile.self, from: data) else {
            ingredients = []; byId = [:]; recipes = [:]; featured = []; allRecipes = []; playable = []; playableIDs = []
            return
        }
        let byId = Dictionary(uniqueKeysWithValues: file.ingredients.map { ($0.id, $0) })
        var featuredMap: [String: Recipe] = [:]
        var featuredList: [Recipe] = []
        for f in file.featured {
            let r = Recipe(id: f.id, name: f.name, fun: f.fun, a: f.a, b: f.b, featuredNumber: f.number)
            featuredMap[f.id] = r
            featuredList.append(r)
        }
        var map: [String: Recipe] = [:]
        var list: [Recipe] = []
        for p in file.pairs where p.count >= 3 {
            let id = p[0]
            if let f = featuredMap[id] {
                map[id] = f; list.append(f); continue
            }
            let ids = id.components(separatedBy: "__")
            guard ids.count == 2 else { continue }
            let r = Recipe(id: id, name: p[1], fun: p[2], a: ids[0], b: ids[1], featuredNumber: nil)
            map[id] = r; list.append(r)
        }
        self.ingredients = file.ingredients
        self.byId = byId
        self.recipes = map
        self.featured = featuredList
        self.allRecipes = list
        let ready = featuredList.filter { UIImage(named: "cr_special-" + $0.id) != nil }
        self.playable = ready
        self.playableIDs = Set(ready.map(\.id))
    }
}

/// Gentle, deterministic flavour text derived from the recipe.
enum Flavour {
    static func hash(_ s: String) -> UInt32 {
        var n: UInt32 = 0
        for u in s.utf16 { n = n &* 31 &+ UInt32(u) }
        return n
    }

    private static let personalities = [
        "Bouncy, playful and always giggling!", "Curious about absolutely everything!",
        "Cuddly, cheerful and a bit clumsy!", "Super silly and loves a good dance!",
        "Brave, bubbly and full of surprises!", "Sleepy in the morning, zoomy at night!"
    ]
    private static let snacks = ["Rainbow sprinkles", "Banana bites", "Bubble tea", "Jungle berries",
                                 "Cheesy crackers", "Star-shaped cookies"]

    static func personality(_ r: Recipe) -> String { personalities[Int(hash(r.id) % UInt32(personalities.count))] }

    static func snack(_ r: Recipe) -> String {
        let cat = Catalogue.shared
        for id in [r.a, r.b] {
            if let i = cat.byId[id], i.group == "Food & Treats" { return i.name + " (obviously!)" }
        }
        return snacks[Int(hash(r.id + "snack") % UInt32(snacks.count))]
    }
}
