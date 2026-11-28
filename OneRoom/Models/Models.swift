import Foundation

/// The room's fictional symbol language. Every glyph is an original, simple geometric mark.
enum Glyph: String, Codable, CaseIterable {
    case sun, mountain, water, moon, star, diamond, tree, eye

    var name: String {
        switch self {
        case .sun: return "Sun"
        case .mountain: return "Peak"
        case .water: return "Water"
        case .moon: return "Moon"
        case .star: return "Star"
        case .diamond: return "Gem"
        case .tree: return "Tree"
        case .eye: return "Eye"
        }
    }
}

enum ItemID: String, Codable, CaseIterable {
    case clueNote, ornateKey, symbolCard

    var title: String {
        switch self {
        case .clueNote: return "Clue Note"
        case .ornateKey: return "Ornate Key"
        case .symbolCard: return "Symbol Card"
        }
    }

    var details: String {
        switch self {
        case .clueNote: return "Found beneath the lamp. A sun, and an arrow pointing down."
        case .ornateKey: return "A small brass key with a clover-shaped bow."
        case .symbolCard: return "Four symbols, read from left to right."
        }
    }
}

/// The puzzle's single source of truth. Every answer is derived from these tables,
/// so the clues in the art and the codes the game accepts can never disagree.
enum PuzzleData {
    /// Number written inside each marked book on the shelf.
    static let bookNumbers: [Glyph: Int] = [.sun: 4, .mountain: 7, .water: 2, .moon: 9, .star: 1, .diamond: 6]

    /// Order revealed by the painting: the sunbeam falls from the sun, through the peak, into the water.
    static let paintingOrder: [Glyph] = [.sun, .mountain, .water]

    /// Symbols printed on the card inside the decorative box.
    static let cardGlyphs: [Glyph] = [.moon, .star, .mountain, .sun]

    static var drawerCode: [Int] { paintingOrder.compactMap { bookNumbers[$0] } }
    static var doorCode: [Int] { cardGlyphs.compactMap { bookNumbers[$0] } }

    /// Books on the inspection shelf, left to right, top row then bottom row. nil = unmarked book.
    static let shelfTop: [Glyph?] = [nil, .moon, nil, nil, .water, nil, .sun]
    static let shelfBottom: [Glyph?] = [nil, .diamond, nil, .mountain, nil, nil, .star]
}

/// Everything persisted about the current run. Decoding is tolerant: any missing or
/// malformed field falls back to its default so a corrupted save can never crash the game.
struct GameProgress: Codable, Equatable {
    var started = false
    var lampPlateOpened = false
    var noteCollected = false
    var seenBooks: [Glyph] = []
    var drawerUnlocked = false
    var keyCollected = false
    var boxOpened = false
    var cardCollected = false
    var doorUnlocked = false
    var completed = false
    var inventory: [ItemID] = []
    var hintsUsed = 0
    var playTime: Double = 0

    init() {}

    private enum CodingKeys: String, CodingKey {
        case started, lampPlateOpened, noteCollected, seenBooks, drawerUnlocked, keyCollected
        case boxOpened, cardCollected, doorUnlocked, completed, inventory, hintsUsed, playTime
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func b(_ k: CodingKeys) -> Bool { (try? c.decodeIfPresent(Bool.self, forKey: k)) ?? nil ?? false }
        started = b(.started)
        lampPlateOpened = b(.lampPlateOpened)
        noteCollected = b(.noteCollected)
        drawerUnlocked = b(.drawerUnlocked)
        keyCollected = b(.keyCollected)
        boxOpened = b(.boxOpened)
        cardCollected = b(.cardCollected)
        doorUnlocked = b(.doorUnlocked)
        completed = b(.completed)
        let rawBooks = (try? c.decodeIfPresent([String].self, forKey: .seenBooks)) ?? nil ?? []
        seenBooks = rawBooks.compactMap(Glyph.init(rawValue:))
        let rawItems = (try? c.decodeIfPresent([String].self, forKey: .inventory)) ?? nil ?? []
        inventory = rawItems.compactMap(ItemID.init(rawValue:))
        hintsUsed = max(0, (try? c.decodeIfPresent(Int.self, forKey: .hintsUsed)) ?? nil ?? 0)
        let t = (try? c.decodeIfPresent(Double.self, forKey: .playTime)) ?? nil ?? 0
        playTime = t.isFinite ? max(0, t) : 0
        sanitize()
    }

    /// Repairs impossible combinations (e.g. a key that was used but never found).
    mutating func sanitize() {
        if noteCollected { lampPlateOpened = true }
        if keyCollected { drawerUnlocked = true }
        if cardCollected { boxOpened = true }
        if boxOpened { keyCollected = true; drawerUnlocked = true }
        if completed { doorUnlocked = true }
        var seen = Set<ItemID>()
        inventory = inventory.filter { seen.insert($0).inserted }
        if boxOpened { inventory.removeAll { $0 == .ornateKey } }
        if noteCollected && !inventory.contains(.clueNote) { inventory.insert(.clueNote, at: 0) }
        if keyCollected && !boxOpened && !inventory.contains(.ornateKey) { inventory.append(.ornateKey) }
        if cardCollected && !inventory.contains(.symbolCard) { inventory.append(.symbolCard) }
        var seenGlyphs = Set<Glyph>()
        seenBooks = seenBooks.filter { PuzzleData.bookNumbers[$0] != nil && seenGlyphs.insert($0).inserted }
    }
}
