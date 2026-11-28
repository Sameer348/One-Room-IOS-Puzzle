import SpriteKit

/// STEP 3 — The books. Six spines carry gold symbols; each has a number written inside its cover.
final class BookshelfInspection: InspectionOverlay {
    private let revealGlyph = SKSpriteNode()
    private let revealNumber = StyledLabel("", font: Fonts.bold, size: 40, color: Palette.goldLight)
    private let revealArrow = StyledLabel("=", font: Fonts.title, size: 30, color: Palette.gold)
    private var books: [(TouchSprite, Glyph?, CGRect, UIColor, UInt64)] = []

    private static let colors: [UInt32] = [0x7A1F1A, 0x23365E, 0x2E5A3A, 0x5C1A2A, 0x1F4E55, 0x8A5A22, 0x3B2A5A, 0x5A3420]

    init(screenSize: CGSize, insets: UIEdgeInsets, host: InspectionHost?) {
        super.init(screenSize: screenSize, insets: insets, title: "Bookshelf",
                   caption: "Some spines bear gold symbols. Tap a book to look inside.", host: host, captionSpace: 76)
        let shelf = CGSize(width: artArea.width, height: artArea.height * 0.8)
        let boardH: CGFloat = 12
        let rowYs: [CGFloat] = [shelf.height * 0.47, shelf.height - boardH - 4]
        let backdrop = SKSpriteNode(texture: TextureFactory.make("insp.shelf", size: shelf) { c, r in
            ObjectArt.drawShelfBackdrop(c, r, boardYs: rowYs, boardH: boardH)
        }, size: shelf)
        backdrop.position = CGPoint(x: artArea.midX, y: artArea.maxY - shelf.height / 2)
        backdrop.zPosition = 1
        panel.addChild(backdrop)

        let rows = [PuzzleData.shelfTop, PuzzleData.shelfBottom]
        var rng = SeededRandom(808)
        for (ri, row) in rows.enumerated() {
            let slotW = (shelf.width - 20) / CGFloat(row.count)
            let boardTopUp = shelf.height / 2 - rowYs[ri]
            let compH = ri == 0 ? rowYs[0] - 10 : rowYs[1] - rowYs[0] - boardH - 10
            for (i, glyph) in row.enumerated() {
                let w = slotW * rng.range(0.74, 0.9)
                let h = compH * (glyph != nil ? rng.range(0.84, 0.94) : rng.range(0.7, 0.9))
                let col = UIColor(hex: BookshelfInspection.colors[(i * 3 + ri * 5) % BookshelfInspection.colors.count])
                let seed = UInt64(900 + ri * 10 + i)
                let rect = CGRect(x: 0, y: 0, width: w, height: h)
                let b = TouchSprite(texture: spineTexture(rect, col, glyph, seed), color: .clear, size: rect.size)
                b.anchorPoint = CGPoint(x: 0.5, y: 0)
                b.position = CGPoint(x: -shelf.width / 2 + 10 + slotW * (CGFloat(i) + 0.5), y: boardTopUp)
                b.zPosition = 2
                b.isAccessibilityElement = true
                b.accessibilityLabel = glyph.map { "Book marked with the \($0.name) symbol" } ?? "Plain book"
                let idx = books.count
                b.onTap = { [weak self] in self?.tapBook(idx) }
                backdrop.addChild(b)
                books.append((b, glyph, rect, col, seed))
            }
        }

        // Reveal strip under the shelf.
        let stripY = artArea.minY + (artArea.height - shelf.height) / 2 - 2
        revealGlyph.size = CGSize(width: 64, height: 64)
        revealGlyph.position = CGPoint(x: -46, y: stripY)
        revealArrow.position = CGPoint(x: 0, y: stripY)
        revealNumber.position = CGPoint(x: 44, y: stripY)
        for n in [revealGlyph, revealArrow, revealNumber] as [SKNode] {
            n.alpha = 0
            n.zPosition = 3
            panel.addChild(n)
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func spineTexture(_ rect: CGRect, _ col: UIColor, _ glyph: Glyph?, _ seed: UInt64) -> SKTexture {
        let number = glyph.flatMap { PuzzleManager.hasSeen($0) ? PuzzleData.bookNumbers[$0] : nil }
        let key = "insp.book.\(seed).\(glyph?.rawValue ?? "-").\(number ?? -1)"
        return TextureFactory.make(key, size: rect.size) { c, r in
            RoomArt.drawSpine(c, r, col, glyph: glyph, seed: seed, tiny: false, number: number)
        }
    }

    private func tapBook(_ idx: Int) {
        let (b, glyph, rect, col, seed) = books[idx]
        guard b.action(forKey: "pull") == nil else { return }
        guard let g = glyph, let n = PuzzleManager.viewBook(g) else {
            AudioManager.shared.play(.interact, volume: 0.5)
            b.run(.sequence([.rotate(toAngle: 0.06, duration: 0.08), .rotate(toAngle: -0.04, duration: 0.1), .rotate(toAngle: 0, duration: 0.08)]), withKey: "pull")
            setCaption("Just an old book. Nothing written inside.")
            return
        }
        AudioManager.shared.play(.paper, volume: 0.8)
        HapticManager.tapLight()
        b.run(.sequence([.moveBy(x: 0, y: 16, duration: 0.15).eased(), .wait(forDuration: 0.5), .moveBy(x: 0, y: -16, duration: 0.18).eased()]), withKey: "pull")
        b.texture = spineTexture(rect, col, glyph, seed)
        revealGlyph.texture = TextureFactory.make("insp.revealGlyph.\(g.rawValue)", size: CGSize(width: 64, height: 64)) { c, r in
            GlyphArt.gilded(c, g, in: r.inset(11))
        }
        revealNumber.update("\(n)")
        for (i, node) in ([revealGlyph, revealArrow, revealNumber] as [SKNode]).enumerated() {
            node.removeAllActions()
            node.alpha = 0
            node.setScale(0.7)
            node.run(.sequence([.wait(forDuration: Double(i) * 0.08), .group([.fadeIn(withDuration: 0.2), .scale(to: 1, duration: 0.2)])]))
        }
        setCaption("Written inside the \(g.name) book's cover: \(n).")
        b.accessibilityLabel = "Book marked with the \(g.name) symbol. Number \(n)."
    }
}
