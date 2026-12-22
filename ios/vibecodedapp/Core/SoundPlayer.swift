import AVFoundation

enum SoundEffect: String, CaseIterable {
    case tap, select, bubblePop = "bubble-pop", bounce, giggle, dance, nap, feed, wardrobe, reward
    case mixStart = "mix-start", reveal
}

@MainActor
final class SoundPlayer {
    static let shared = SoundPlayer()
    private var players: [SoundEffect: AVAudioPlayer] = [:]

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        for effect in SoundEffect.allCases {
            let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "wav")
                ?? Bundle.main.url(forResource: effect.rawValue, withExtension: "wav", subdirectory: "Sounds")
                ?? Bundle.main.url(forResource: effect.rawValue, withExtension: "wav", subdirectory: "Resources/Sounds")
            if let url, let p = try? AVAudioPlayer(contentsOf: url) {
                p.volume = 0.5
                p.prepareToPlay()
                players[effect] = p
            }
        }
    }

    func play(_ effect: SoundEffect, enabled: Bool) {
        guard enabled, let p = players[effect] else { return }
        p.currentTime = 0
        p.play()
    }
}
