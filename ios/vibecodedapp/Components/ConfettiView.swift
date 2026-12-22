import SwiftUI

/// Gentle falling confetti. Pass `calm` to show a few still pieces instead of motion.
struct ConfettiView: View {
    var calm = false
    private struct Piece {
        let x: Double, speed: Double, size: Double, phase: Double, spin: Double
        let color: Color
    }
    private static let colors: [Color] = [.wkSun, .wkMagenta, .wkSky, .wkLime, .wkOrange, .wkGrape, .white]
    private let pieces: [Piece] = (0..<46).map { i in
        Piece(x: Double.random(in: 0...1), speed: Double.random(in: 0.12...0.3), size: Double.random(in: 7...13),
              phase: Double.random(in: 0...1), spin: Double.random(in: -4...4), color: colors[i % colors.count])
    }
    @State private var start = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: calm)) { timeline in
            let t = timeline.date.timeIntervalSince(start)
            Canvas { ctx, size in
                for p in pieces {
                    let progress = calm ? p.phase : ((t * p.speed + p.phase).truncatingRemainder(dividingBy: 1.0))
                    let y = progress * (size.height + 40) - 20
                    let x = p.x * size.width + sin(t * 2 + p.phase * 10) * (calm ? 0 : 14)
                    var c = ctx
                    c.translateBy(x: x, y: y)
                    c.rotate(by: .radians(calm ? p.spin : t * p.spin))
                    let rect = CGRect(x: -p.size / 2, y: -p.size / 3, width: p.size, height: p.size * 0.6)
                    c.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(p.color))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
