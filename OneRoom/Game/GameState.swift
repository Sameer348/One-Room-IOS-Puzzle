import Foundation

/// Local-only persistence (UserDefaults). No personal data, no iCloud, no network.
enum SaveManager {
    private static let progressKey = "oneroom.progress.v1"

    static func loadProgress() -> GameProgress {
        guard let data = UserDefaults.standard.data(forKey: progressKey) else { return GameProgress() }
        do {
            return try JSONDecoder().decode(GameProgress.self, from: data)
        } catch {
            // Corrupted save: start over instead of crashing.
            UserDefaults.standard.removeObject(forKey: progressKey)
            return GameProgress()
        }
    }

    static func saveProgress(_ p: GameProgress) {
        guard let data = try? JSONEncoder().encode(p) else { return }
        UserDefaults.standard.set(data, forKey: progressKey)
    }

    static func clearProgress() {
        UserDefaults.standard.removeObject(forKey: progressKey)
    }
}

/// Player preferences, stored locally.
enum GameSettings {
    private static let d = UserDefaults.standard
    private static func flag(_ key: String) -> Bool { d.object(forKey: key) as? Bool ?? true }

    static var sound: Bool {
        get { flag("oneroom.sound") }
        set { d.set(newValue, forKey: "oneroom.sound") }
    }
    static var music: Bool {
        get { flag("oneroom.music") }
        set { d.set(newValue, forKey: "oneroom.music"); AudioManager.shared.musicSettingChanged() }
    }
    static var haptics: Bool {
        get { flag("oneroom.haptics") }
        set { d.set(newValue, forKey: "oneroom.haptics") }
    }
}

/// Owns the live progress for the session and persists it.
final class GameSession {
    static let shared = GameSession()

    private(set) var progress: GameProgress
    private var activeSince: Date?

    private init() { progress = SaveManager.loadProgress() }

    func update(_ change: (inout GameProgress) -> Void) {
        change(&progress)
        progress.sanitize()
        save()
    }

    func beginTiming() { if activeSince == nil { activeSince = Date() } }

    func pauseTiming() {
        guard let since = activeSince else { return }
        let elapsed = Date().timeIntervalSince(since)
        if elapsed.isFinite && elapsed > 0 && elapsed < 60 * 60 * 24 { progress.playTime += elapsed }
        activeSince = nil
    }

    func save() {
        if activeSince != nil {
            // Fold elapsed time into the save, then keep timing.
            pauseTiming()
            activeSince = Date()
        }
        SaveManager.saveProgress(progress)
    }

    func newGame() {
        activeSince = nil
        progress = GameProgress()
        progress.started = true
        SaveManager.saveProgress(progress)
    }

    func resetAll() {
        activeSince = nil
        progress = GameProgress()
        SaveManager.clearProgress()
    }
}
