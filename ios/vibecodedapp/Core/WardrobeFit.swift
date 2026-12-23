import Foundation
import CoreGraphics

/// Swift port of the wardrobe fit kit's reference geometry (wardrobe-fit.mjs). All profile coordinates are
/// normalized to the FULL original creature PNG, including its transparent margin.
struct WardrobeFit: Sendable {
    struct CreatureProfile: Decodable, Sendable {
        let spriteWidth: Double
        let spriteHeight: Double
        let head: [Double]?
        let eyes: [Double]?
        let neck: [Double]?
        let back: [Double]?
        let waist: [Double]?
        let grip: [Double]?
        let intrinsicWings: Bool?
        let intrinsicHeadgear: Bool?
    }

    struct AccessoryProfile: Decodable, Sendable {
        let slot: String
        let pivot: [Double]
        let factor: Double?
        let layer: String
        let splitY: Double?
        let width: Double
        let height: Double
        let lensLeft: [Double]?
        let lensRight: [Double]?
    }

    struct Placed: Identifiable, Sendable {
        let id: String
        let slot: String
        let width: Double
        let height: Double
        let centerX: Double
        let centerY: Double
        let angle: Double
        let layer: String
        let splitY: Double?
        var clip: Clip = .none
        var key: String { id + (clip == .top ? "-top" : clip == .bottom ? "-bottom" : "") }
    }

    enum Clip: Sendable { case none, top, bottom }

    struct Stage: Sendable {
        let creatureX: Double
        let creatureY: Double
        let creatureWidth: Double
        let creatureHeight: Double
        let back: [Placed]
        let front: [Placed]
        let blocked: [(id: String, reason: String)]
    }

    private struct File: Decodable {
        let creatures: [String: CreatureProfile]
        let accessories: [String: AccessoryProfile]
    }

    static let shared = WardrobeFit()
    let creatures: [String: CreatureProfile]
    let accessories: [String: AccessoryProfile]

    private init() {
        guard let url = Bundle.main.url(forResource: "wardrobe_fit_manifest", withExtension: "json")
                ?? Bundle.main.url(forResource: "wardrobe_fit_manifest", withExtension: "json", subdirectory: "Resources"),
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(File.self, from: data) else {
            creatures = [:]; accessories = [:]
            return
        }
        creatures = file.creatures
        accessories = file.accessories
    }

    // MARK: Compatibility

    func hasProfile(_ creatureID: String) -> Bool { creatures[creatureID] != nil }

    func compatibility(_ creatureID: String, _ accessoryID: String) -> (ok: Bool, reason: String?) {
        guard let c = creatures[creatureID], let a = accessories[accessoryID] else { return (false, "Missing fit profile") }
        switch a.slot {
        case "head" where c.intrinsicHeadgear == true || c.head == nil:
            return (false, "This creature already has special headgear.")
        case "face" where c.eyes == nil:
            return (false, "These glasses do not fit this side-facing creature.")
        case "neck" where c.neck == nil:
            return (false, "This creature has no suitable neck position.")
        case "back" where c.intrinsicWings == true || c.back == nil:
            return (false, "This creature already has wings or no suitable wing attachment.")
        case "waist" where c.waist == nil:
            return (false, "This float does not fit this creature's shape.")
        case "hand" where c.grip == nil:
            return (false, "This creature has no suitable wand-holding pose.")
        default:
            return (true, nil)
        }
    }

    // MARK: Geometry

    private func rotate(_ x: Double, _ y: Double, _ deg: Double) -> (Double, Double) {
        let r = deg * .pi / 180
        return (x * cos(r) - y * sin(r), x * sin(r) + y * cos(r))
    }

    private func place(_ id: String, _ a: AccessoryProfile, _ tx: Double, _ ty: Double, _ width: Double,
                       _ angle: Double = 0, pivot: [Double]? = nil, height: Double? = nil) -> Placed {
        let pv = pivot ?? a.pivot
        let h = height ?? (width * a.height / a.width)
        let (dx, dy) = rotate((0.5 - pv[0]) * width, (0.5 - pv[1]) * h, angle)
        return Placed(id: id, slot: a.slot, width: width, height: h, centerX: tx + dx, centerY: ty + dy,
                      angle: angle, layer: a.layer, splitY: a.splitY)
    }

    private func clamp(_ n: Double, _ lo: Double, _ hi: Double) -> Double { min(hi, max(lo, n)) }

    func placeAccessory(_ creatureID: String, _ id: String) -> Placed? {
        guard let c = creatures[creatureID], let a = accessories[id], compatibility(creatureID, id).ok else { return nil }
        var eyeAngle = 0.0
        if let e = c.eyes, e.count >= 4 {
            eyeAngle = atan2((e[3] - e[1]) * c.spriteHeight, (e[2] - e[0]) * c.spriteWidth) * 180 / .pi
        }
        func pt(_ p: [Double]) -> (Double, Double, Double) {
            (p[0] * c.spriteWidth, p[1] * c.spriteHeight, (p.count > 2 ? p[2] : 0) * c.spriteWidth)
        }
        switch a.slot {
        case "face":
            guard let e = c.eyes, let la = a.lensLeft, let lb = a.lensRight else { return nil }
            let lx = e[0] * c.spriteWidth, ly = e[1] * c.spriteHeight
            let rx = e[2] * c.spriteWidth, ry = e[3] * c.spriteHeight
            let assetDistance = hypot((lb[0] - la[0]) * a.width, (lb[1] - la[1]) * a.height)
            let distance = hypot(rx - lx, ry - ly)
            let scale = distance / assetDistance
            let angle = eyeAngle - atan2((lb[1] - la[1]) * a.height, (lb[0] - la[0]) * a.width) * 180 / .pi
            return place(id, a, (lx + rx) / 2, (ly + ry) / 2, a.width * scale, angle,
                         pivot: [(la[0] + lb[0]) / 2, (la[1] + lb[1]) / 2])
        case "head":
            guard let h = c.head else { return nil }
            var (x, y, w) = pt(h)
            var angle = clamp(eyeAngle, -14, 14)
            if id == "pink-bow" { x -= w * 0.28; y += w * 0.045; angle -= 10 }
            return place(id, a, x, y, w * (a.factor ?? 1), angle)
        case "neck":
            guard let n = c.neck else { return nil }
            let (x, y, w) = pt(n)
            return place(id, a, x, y, w * (a.factor ?? 1), clamp(eyeAngle * 0.45, -9, 9))
        case "back":
            guard let b = c.back else { return nil }
            let (x, y, w) = pt(b)
            return place(id, a, x, y, min(c.spriteWidth * 0.94, w * (a.factor ?? 1)), 0)
        case "waist":
            guard let wst = c.waist else { return nil }
            let (x, y, w) = pt(wst)
            let width = w * (a.factor ?? 1)
            let height = id == "donut-ring" ? width * 0.58 : width * (a.height / a.width) * 0.78
            return place(id, a, x, y, width, 0, height: height)
        case "hand":
            guard let g = c.grip else { return nil }
            let (x, y, _) = pt(g)
            let backX = (c.back?.first ?? 0.5) * c.spriteWidth
            let side: Double = x < backX ? -1 : 1
            return place(id, a, x, y, c.spriteWidth * (a.factor ?? 1), 26 * side)
        default:
            return nil
        }
    }

    /// Fits the whole dressed creature (sprite plus wearables) inside a stage and splits layers.
    func stage(creatureID: String, outfitIDs: [String], width: Double, height: Double, padding: Double = 0.055) -> Stage? {
        guard let c = creatures[creatureID] else { return nil }
        var active: [String: Placed] = [:]
        var blocked: [(id: String, reason: String)] = []
        for id in outfitIDs {
            let ck = compatibility(creatureID, id)
            if !ck.ok { blocked.append((id, ck.reason ?? "")); continue }
            if let p = placeAccessory(creatureID, id) { active[p.slot] = p }
        }
        var left = 0.0, top = 0.0, right = c.spriteWidth, bottom = c.spriteHeight
        for p in active.values {
            let cs = abs(cos(p.angle * .pi / 180)), sn = abs(sin(p.angle * .pi / 180))
            let halfX = (p.width * cs + p.height * sn) / 2
            let halfY = (p.width * sn + p.height * cs) / 2
            left = min(left, p.centerX - halfX); right = max(right, p.centerX + halfX)
            top = min(top, p.centerY - halfY); bottom = max(bottom, p.centerY + halfY)
        }
        let pad = min(width, height) * padding
        let scale = min((width - 2 * pad) / (right - left), (height - 2 * pad) / (bottom - top))
        let ox = (width - (right - left) * scale) / 2 - left * scale
        let oy = (height - (bottom - top) * scale) / 2 - top * scale
        func map(_ p: Placed) -> Placed {
            Placed(id: p.id, slot: p.slot, width: p.width * scale, height: p.height * scale,
                   centerX: p.centerX * scale + ox, centerY: p.centerY * scale + oy, angle: p.angle,
                   layer: p.layer, splitY: p.splitY, clip: p.clip)
        }
        var back: [Placed] = [], front: [Placed] = []
        for p in active.values.map(map) {
            switch p.layer {
            case "back": back.append(p)
            case "split":
                var t = p; t.clip = .top; back.append(t)
                var b = p; b.clip = .bottom; front.append(b)
            default: front.append(p)
            }
        }
        let rank = ["waist": 0, "neck": 1, "hand": 2, "face": 3, "head": 4]
        front.sort { (rank[$0.slot] ?? 0) < (rank[$1.slot] ?? 0) }
        return Stage(creatureX: ox, creatureY: oy, creatureWidth: c.spriteWidth * scale,
                     creatureHeight: c.spriteHeight * scale, back: back, front: front, blocked: blocked)
    }
}

extension Slot {
    /// The fit kit calls the body slot "waist".
    var fitSlot: String { self == .body ? "waist" : rawValue }
}
