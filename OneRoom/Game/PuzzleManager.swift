import Foundation

/// All puzzle rules live here. Scenes and overlays ask this manager; they never mutate progress directly.
enum PuzzleManager {
    private static var session: GameSession { .shared }
    static var progress: GameProgress { session.progress }

    // Step 1 — lamp
    static func openLampPlate() {
        session.update { $0.lampPlateOpened = true }
    }

    static func collectNote() {
        guard !progress.noteCollected else { return }
        session.update {
            $0.lampPlateOpened = true
            $0.noteCollected = true
            InventoryManager.add(.clueNote, to: &$0)
        }
    }

    /// The painting's hidden marks only show once the lamp has been turned up.
    static var paintingRevealed: Bool { progress.lampPlateOpened }

    // Step 3 — books
    static func viewBook(_ g: Glyph) -> Int? {
        guard let n = PuzzleData.bookNumbers[g] else { return nil }
        if !progress.seenBooks.contains(g) { session.update { $0.seenBooks.append(g) } }
        return n
    }

    static func hasSeen(_ g: Glyph) -> Bool { progress.seenBooks.contains(g) }

    // Step 4 — drawer
    static func tryDrawer(_ code: [Int]) -> Bool {
        if progress.drawerUnlocked { return true }
        guard code == PuzzleData.drawerCode else { return false }
        session.update { $0.drawerUnlocked = true }
        return true
    }

    // Step 5 — key
    static func collectKey() {
        guard progress.drawerUnlocked, !progress.keyCollected else { return }
        session.update {
            $0.keyCollected = true
            InventoryManager.add(.ornateKey, to: &$0)
        }
    }

    // Step 6 — box
    static var canOpenBox: Bool { progress.inventory.contains(.ornateKey) }

    static func openBox() -> Bool {
        if progress.boxOpened { return true }
        guard canOpenBox else { return false }
        session.update {
            $0.boxOpened = true
            InventoryManager.remove(.ornateKey, from: &$0)
        }
        return true
    }

    static func collectCard() {
        guard progress.boxOpened, !progress.cardCollected else { return }
        session.update {
            $0.cardCollected = true
            InventoryManager.add(.symbolCard, to: &$0)
        }
    }

    // Step 7 — door
    static func tryDoor(_ code: [Int]) -> Bool {
        if progress.doorUnlocked { return true }
        guard code == PuzzleData.doorCode else { return false }
        session.update { $0.doorUnlocked = true }
        return true
    }

    static func markCompleted() {
        session.pauseTiming()
        session.update { $0.completed = true; $0.doorUnlocked = true }
    }
}

enum InventoryManager {
    static func add(_ item: ItemID, to p: inout GameProgress) {
        if !p.inventory.contains(item) { p.inventory.append(item) }
    }

    static func remove(_ item: ItemID, from p: inout GameProgress) {
        p.inventory.removeAll { $0 == item }
    }

    static var items: [ItemID] { GameSession.shared.progress.inventory }
}

/// Context-sensitive hints. Each hint nudges toward the next step without giving the answer
/// away on the first press; repeated presses within a step become more direct.
enum HintManager {
    private static var stepKey = ""
    private static var tier = 0

    static func nextHint() -> String {
        let p = GameSession.shared.progress
        let (key, hints) = hintsFor(p)
        if key != stepKey { stepKey = key; tier = 0 } else { tier = min(tier + 1, hints.count - 1) }
        GameSession.shared.update { $0.hintsUsed += 1 }
        return hints[tier]
    }

    private static func hintsFor(_ p: GameProgress) -> (String, [String]) {
        if !p.noteCollected {
            return ("lamp", [
                "The desk lamp seems heavier at its base. Take a closer look.",
                "Tap the lamp, then tap the loose brass plate on its base.",
            ])
        }
        if !p.drawerUnlocked {
            return ("drawer", [
                "The lamp now shines brighter. Look at the painting again.",
                "Each mark in the painting matches a symbol on a book spine.",
                "Follow the sunbeam as it falls: sun, then peak, then water. Their book numbers open the drawer.",
            ])
        }
        if !p.keyCollected {
            return ("key", ["The drawer is open. Take what it holds."])
        }
        if !p.boxOpened {
            return ("box", [
                "That ornate key fits something small on the desk.",
                "Open the decorative box, then tap its keyhole.",
            ])
        }
        if !p.cardCollected {
            return ("card", ["Something waits inside the open box."])
        }
        return ("door", [
            "The card's symbols also appear on the books.",
            "Read the card left to right. Each symbol's book number is one digit of the door code.",
        ])
    }

    static func reset() { stepKey = ""; tier = 0 }
}
