import AVFoundation
import Foundation

enum SoundEffect: String, CaseIterable {
    case tap, select, bubblePop = "bubble-pop", bounce, giggle, dance, nap, feed, wardrobe, reward
    case mixStart = "mix-start", reveal
}

@MainActor
final class SoundPlayer {
    static let shared = SoundPlayer()
    private var players: [SoundEffect: AVAudioPlayer] = [:]

    private var music: AVAudioPlayer?

    /// Loops the background tune, leaving alone anything the family is already listening to.
    func setMusic(playing: Bool) {
        guard playing else { music?.pause(); return }
        if music == nil {
            let url = Bundle.main.url(forResource: "music", withExtension: "m4a")
                ?? Bundle.main.url(forResource: "music", withExtension: "m4a", subdirectory: "Sounds")
                ?? Bundle.main.url(forResource: "music", withExtension: "m4a", subdirectory: "Resources/Sounds")
            guard let url, let player = try? AVAudioPlayer(contentsOf: url) else {
                NSLog("[Sound] background music could not be loaded")
                return
            }
            player.numberOfLoops = -1
            player.volume = 0.3
            music = player
        }
        let othersPlaying = AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint
        NSLog("[Sound] music requested, other audio playing: %@", othersPlaying ? "yes" : "no")
        guard let music, !music.isPlaying, !othersPlaying else { return }
        let started = music.play()
        NSLog("[Sound] background music started: %@", started ? "yes" : "no")
    }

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
