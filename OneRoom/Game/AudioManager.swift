import AVFoundation
import UIKit

/// Plays locally bundled audio only. Uses the `.ambient` session category so it respects
/// the silent switch, mixes with other apps and never touches the microphone.
final class AudioManager {
    static let shared = AudioManager()

    enum SFX: String, CaseIterable {
        case click, interact, paper, locked
        case drawerOpen = "drawer_open"
        case keyPickup = "key_pickup"
        case boxUnlock = "box_unlock"
        case keypad
        case keypadError = "keypad_error"
        case success
        case doorUnlock = "door_unlock"
        case doorOpen = "door_open"
        case complete
    }

    private var pools: [SFX: [AVAudioPlayer]] = [:]
    private var music: AVAudioPlayer?
    private var musicWanted = false

    private init() {
        for s in SFX.allCases {
            guard let url = Bundle.main.url(forResource: s.rawValue, withExtension: "wav") else { continue }
            let players = (0..<2).compactMap { _ in try? AVAudioPlayer(contentsOf: url) }
            players.forEach { $0.prepareToPlay() }
            if !players.isEmpty { pools[s] = players }
        }
        if let url = Bundle.main.url(forResource: "ambience", withExtension: "m4a") {
            music = try? AVAudioPlayer(contentsOf: url)
            music?.numberOfLoops = -1
            music?.volume = 0
            music?.prepareToPlay()
        }
    }

    func configureSession() {
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? s.setActive(true)
    }

    func play(_ sfx: SFX, volume: Float = 1) {
        guard GameSettings.sound, let pool = pools[sfx] else { return }
        let p = pool.first(where: { !$0.isPlaying }) ?? pool[0]
        p.currentTime = 0
        p.volume = volume
        p.play()
    }

    // MARK: Music / ambience

    func startMusic() {
        musicWanted = true
        guard GameSettings.music, let m = music else { return }
        if !m.isPlaying {
            m.volume = 0
            m.play()
        }
        m.setVolume(0.55, fadeDuration: 2.0)
    }

    func stopMusic() {
        musicWanted = false
        music?.setVolume(0, fadeDuration: 0.6)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
            guard let self = self, !self.musicWanted else { return }
            self.music?.pause()
        }
    }

    func pauseMusic() { music?.pause() }

    func resumeMusic() {
        guard musicWanted, GameSettings.music, let m = music, !m.isPlaying else { return }
        m.play()
        m.setVolume(0.55, fadeDuration: 1.0)
    }

    func musicSettingChanged() {
        if GameSettings.music {
            if musicWanted { musicWanted = false; startMusic() }
        } else {
            music?.pause()
        }
    }

    /// Ensures music state matches the setting when a scene starts.
    func ensureMusic() {
        if GameSettings.music { startMusic() } else { musicWanted = true; music?.pause() }
    }
}

/// Native haptics (no permission required). Respects the Haptics setting.
enum HapticManager {
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let medium = UIImpactFeedbackGenerator(style: .medium)
    private static let notify = UINotificationFeedbackGenerator()

    static func tapLight() {
        guard GameSettings.haptics else { return }
        light.impactOccurred()
    }

    static func puzzleSolved() {
        guard GameSettings.haptics else { return }
        medium.impactOccurred()
    }

    static func success() {
        guard GameSettings.haptics else { return }
        notify.notificationOccurred(.success)
    }

    static func error() {
        guard GameSettings.haptics else { return }
        notify.notificationOccurred(.warning)
    }

    static func prepare() {
        light.prepare(); medium.prepare(); notify.prepare()
    }
}
