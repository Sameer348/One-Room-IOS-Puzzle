import SpriteKit

/// STEP 1 — The lamp. A loose brass plate hides a carved sun and an arrow, plus a folded note.
final class LampInspection: InspectionOverlay {
    private var plate: TouchSprite?
    private var note: TouchSprite?
    private let lampSize: CGSize
    private let lamp: SKSpriteNode

    init(screenSize: CGSize, insets: UIEdgeInsets, host: InspectionHost?) {
        let p = PuzzleManager.progress
        let cap: String
        if !p.lampPlateOpened { cap = "The brass plate on the base looks loose." }
        else if !p.noteCollected { cap = "A sun, carved beneath the plate. A folded note is tucked inside." }
        else { cap = "A sun, carved into the base, and an arrow pointing down." }
        lamp = SKSpriteNode()
        lampSize = .zero
        super.init(screenSize: screenSize, insets: insets, title: "Desk Lamp", caption: cap, host: host)

        let size = fit(aspect: 120 / 270, fill: 0.96)
        lamp.texture = TextureFactory.make("insp.lamp", size: size) { c, r in ObjectArt.drawLamp(c, r, plate: false, carving: true) }
        lamp.size = size
        lamp.position = artArea.center
        lamp.zPosition = 2
        panel.addChild(lamp)
        addBackGlow(at: CGPoint(x: artArea.midX, y: artArea.midY + size.height * 0.25), size: size.width * 3.2, alpha: p.lampPlateOpened ? 0.45 : 0.3)

        let local = CGRect(origin: CGPoint(x: -size.width / 2, y: -size.height / 2), size: size)
        let pr = ObjectArt.plateRect(CGRect(origin: .zero, size: size))
        // Convert the y-down plate rect to the sprite's y-up local coords.
        let plateCenter = CGPoint(x: local.minX + pr.midX, y: local.maxY - pr.midY)

        if !p.noteCollected {
            let ns = CGSize(width: size.width * 0.3, height: size.width * 0.36)
            let n = TouchSprite(texture: ItemArt.icon(.clueNote, size: ns.width * 1.2), color: .clear, size: CGSize(width: ns.width * 1.2, height: ns.width * 1.2))
            n.position = CGPoint(x: plateCenter.x + size.width * 0.33, y: plateCenter.y + size.height * 0.02)
            n.zRotation = -0.35
            n.zPosition = 1
            n.isAccessibilityElement = true
            n.accessibilityLabel = "Folded note"
            n.accessibilityHint = "Take the note."
            n.onTap = { [weak self] in self?.takeNote() }
            n.isHidden = !p.lampPlateOpened
            lamp.addChild(n)
            note = n
            if p.lampPlateOpened { addSparkle(to: n) }
        }
        if !p.lampPlateOpened {
            let tex = TextureFactory.make("insp.lampPlate", size: pr.size) { c, r in ObjectArt.drawLampPlate(c, r.inset(1)) }
            let pl = TouchSprite(texture: tex, color: .clear, size: pr.size)
            pl.position = plateCenter
            pl.zPosition = 2
            pl.isAccessibilityElement = true
            pl.accessibilityLabel = "Loose brass plate"
            pl.accessibilityHint = "Slide the plate aside."
            pl.onTap = { [weak self] in self?.slidePlate() }
            lamp.addChild(pl)
            plate = pl
            addSparkle(to: pl, offset: CGPoint(x: pr.width * 0.3, y: pr.height * 0.2))
            // Extra-generous touch target around the small plate.
            let hit = TouchSprite(size: CGSize(width: max(88, pr.width * 1.4), height: max(64, pr.height * 2)))
            hit.position = plateCenter
            hit.zPosition = 3
            hit.onTap = { [weak self] in self?.slidePlate() }
            hit.name = "plateHit"
            lamp.addChild(hit)
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func slidePlate() {
        guard let pl = plate else { return }
        plate = nil
        lamp.childNode(withName: "plateHit")?.removeFromParent()
        pl.isUserInteractionEnabled = false
        pl.childNode(withName: "sparkle")?.removeFromParent()
        AudioManager.shared.play(.drawerOpen, volume: 0.5)
        HapticManager.puzzleSolved()
        pl.run(.sequence([.moveBy(x: 0, y: 4, duration: 0.1),
                          .group([.moveBy(x: -lamp.size.width * 0.55, y: -lamp.size.height * 0.07, duration: 0.5).eased(), .rotate(byAngle: 0.5, duration: 0.5),
                                  .fadeOut(withDuration: 0.5)]),
                          .removeFromParent()]))
        PuzzleManager.openLampPlate()
        host?.roomStateChanged(animated: true)
        // The lamp flares brighter.
        addBackGlow(at: CGPoint(x: artArea.midX, y: artArea.midY + lamp.size.height * 0.25), size: lamp.size.width * 3, alpha: 0)
        if let g = panel.children.last { g.run(.sequence([.fadeAlpha(to: 0.5, duration: 0.25), .fadeAlpha(to: 0.18, duration: 0.8)])) }
        note?.isHidden = false
        note?.alpha = 0
        note?.run(.sequence([.wait(forDuration: 0.35), .fadeIn(withDuration: 0.3)]))
        if let n = note { addSparkle(to: n) }
        setCaption("A sun, carved beneath the plate. A folded note is tucked inside. The lamp burns brighter.")
    }

    private func takeNote() {
        guard let n = note, plate == nil else { return }
        note = nil
        n.isUserInteractionEnabled = false
        n.childNode(withName: "sparkle")?.removeFromParent()
        AudioManager.shared.play(.paper)
        HapticManager.puzzleSolved()
        PuzzleManager.collectNote()
        host?.inventoryChanged(highlight: .clueNote)
        flyToInventory(n, item: .clueNote) {}
        setCaption("Clue Note added to your inventory.")
    }
}

/// STEP 2 — The painting. After the lamp is turned up, faint gilded marks appear along a sunbeam.
final class PaintingInspection: InspectionOverlay {
    init(screenSize: CGSize, insets: UIEdgeInsets, host: InspectionHost?) {
        let revealed = PuzzleManager.paintingRevealed
        let cap = revealed ? "In the brighter light, faint gold marks shimmer in the paint, along a single sunbeam."
                           : "A quiet lake beneath the mountains. The paint looks oddly uneven in places."
        super.init(screenSize: screenSize, insets: insets, title: "Painting", caption: cap, host: host)
        let size = fit(aspect: 300 / 236, fill: 1)
        let tex = TextureFactory.make("insp.painting", size: size) { c, r in ObjectArt.drawPainting(c, r) }
        let n = SKSpriteNode(texture: tex, size: size)
        n.position = artArea.center
        n.zPosition = 2
        panel.addChild(n)
        if revealed {
            let marks = SKSpriteNode(texture: TextureFactory.make("insp.paintingMarks", size: size) { c, r in ObjectArt.drawPaintingMarks(c, r) }, size: size)
            marks.blendMode = .add
            marks.zPosition = 1
            marks.alpha = 0
            n.addChild(marks)
            marks.run(.sequence([.wait(forDuration: 0.3), .fadeAlpha(to: 1, duration: 1.0),
                                 .repeatForever(.sequence([.fadeAlpha(to: 0.6, duration: 1.4), .fadeAlpha(to: 1, duration: 1.4)]))]))
            n.isAccessibilityElement = true
            n.accessibilityLabel = "Painting with three gold marks along a sunbeam: a sun at the top, a peak in the middle, water at the bottom."
        } else {
            n.isAccessibilityElement = true
            n.accessibilityLabel = "Painting of mountains and a lake at sunset."
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }
}
