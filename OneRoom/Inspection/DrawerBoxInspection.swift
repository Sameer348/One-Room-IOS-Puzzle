import SpriteKit

/// STEP 4 & 5 — The desk drawer: a three-dial combination lock, and the key inside.
final class DrawerInspection: InspectionOverlay {
    private var digits = [0, 0, 0]
    private var dialLabels: [StyledLabel] = []
    private let lockNode = SKNode()
    private var front: SKSpriteNode?
    private var key: TouchSprite?
    private var openView: SKSpriteNode?

    init(screenSize: CGSize, insets: UIEdgeInsets, host: InspectionHost?) {
        let p = PuzzleManager.progress
        let cap: String
        if !p.drawerUnlocked { cap = "A three-dial combination lock. Set the dials, then pull." }
        else if !p.keyCollected { cap = "Something glints on the velvet." }
        else { cap = "The drawer is empty now." }
        super.init(screenSize: screenSize, insets: insets, title: "Desk Drawer", caption: cap, host: host)
        if p.drawerUnlocked { showOpen(animated: false, withKey: !p.keyCollected) } else { buildLock() }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func buildLock() {
        let fw = artArea.width
        let fh = min(fw * 0.42, artArea.height * 0.36)
        let f = SKSpriteNode(texture: TextureFactory.make("insp.drawerFront", size: CGSize(width: fw, height: fh)) { c, r in
            ObjectArt.drawDrawerFront(c, r, detailed: true)
        }, size: CGSize(width: fw, height: fh))
        f.position = CGPoint(x: artArea.midX, y: artArea.maxY - fh / 2)
        f.zPosition = 2
        panel.addChild(f)
        front = f

        lockNode.position = CGPoint(x: artArea.midX, y: artArea.maxY - fh - (artArea.height - fh) / 2 + 6)
        lockNode.zPosition = 3
        panel.addChild(lockNode)
        let wheelSize = CGSize(width: 62, height: 78)
        let spacing: CGFloat = min(92, (artArea.width - 20) / 3)
        let wheelTex = TextureFactory.make("insp.dialWheel", size: wheelSize) { c, r in
            let p = rrPath(r.inset(2), 10)
            c.shadowed(CGSize(width: 0, height: 3), 5, UIColor.black.a(0.7)) { c.fill(p, Palette.goldDark) }
            c.vgrad(p, [Palette.goldDeep, Palette.gold, Palette.goldLight, Palette.gold, Palette.goldDeep], [0, 0.25, 0.5, 0.75, 1])
            for i in 0..<9 { c.fill(rectPath(CGRect(x: r.minX + 6, y: r.minY + 8 + CGFloat(i) * 7.5, width: 4, height: 1.2)), Palette.goldDeep.a(0.6)) }
            for i in 0..<9 { c.fill(rectPath(CGRect(x: r.maxX - 10, y: r.minY + 8 + CGFloat(i) * 7.5, width: 4, height: 1.2)), Palette.goldDeep.a(0.6)) }
            let win = r.sub(0.2, 0.22, 0.8, 0.78)
            c.fill(rrPath(win, 6), UIColor(hex: 0xF3E7C9))
            c.vgrad(rrPath(win, 6), [UIColor.black.a(0.35), UIColor.clear, UIColor.black.a(0.35)])
            c.stroke(rrPath(win, 6), Palette.goldDeep, 1.5)
        }
        for i in 0..<3 {
            let x = CGFloat(i - 1) * spacing
            let wheel = SKSpriteNode(texture: wheelTex, size: wheelSize)
            wheel.position = CGPoint(x: x, y: 0)
            lockNode.addChild(wheel)
            let l = StyledLabel("0", font: Fonts.bold, size: 30, color: Palette.ink)
            l.position = CGPoint(x: x, y: 0)
            l.zPosition = 1
            lockNode.addChild(l)
            dialLabels.append(l)
            for dir in [1, -1] {
                let arrow = TouchSprite(texture: chevron(up: dir > 0), color: .clear, size: CGSize(width: 56, height: 40))
                arrow.position = CGPoint(x: x, y: CGFloat(dir) * 64)
                arrow.isAccessibilityElement = true
                arrow.accessibilityLabel = "Dial \(i + 1) \(dir > 0 ? "up" : "down")"
                arrow.onTap = { [weak self, weak arrow] in
                    self?.turn(i, by: dir)
                    arrow?.run(.sequence([.scale(to: 0.88, duration: 0.05), .scale(to: 1, duration: 0.08)]))
                }
                lockNode.addChild(arrow)
            }
        }
        let pull = GameButton(title: "Pull", style: .gold, size: CGSize(width: 150, height: 44), fontSize: 19, accessibility: "Pull the drawer")
        pull.position = CGPoint(x: 0, y: -122)
        pull.action = { [weak self] in self?.tryOpen() }
        lockNode.addChild(pull)
        if lockNode.calculateAccumulatedFrame().minY + lockNode.position.y < artArea.minY - 10 {
            lockNode.setScale(0.86)
        }
    }

    private func chevron(up: Bool) -> SKTexture {
        TextureFactory.make("insp.chevron.\(up)", size: CGSize(width: 56, height: 40)) { c, r in
            let p = up ? polyPath([r.p(0.28, 0.7), r.p(0.5, 0.3), r.p(0.72, 0.7)], close: false)
                       : polyPath([r.p(0.28, 0.3), r.p(0.5, 0.7), r.p(0.72, 0.3)], close: false)
            c.stroke(p, UIColor.black.a(0.5), 7)
            c.stroke(p, Palette.gold, 4.5)
        }
    }

    private func turn(_ i: Int, by d: Int) {
        digits[i] = (digits[i] + d + 10) % 10
        dialLabels[i].update("\(digits[i])")
        dialLabels[i].run(.sequence([.moveBy(x: 0, y: CGFloat(d) * 4, duration: 0.04), .moveBy(x: 0, y: CGFloat(-d) * 4, duration: 0.06)]))
        AudioManager.shared.play(.keypad, volume: 0.35)
        HapticManager.tapLight()
    }

    private func tryOpen() {
        if PuzzleManager.tryDrawer(digits) {
            AudioManager.shared.play(.drawerOpen)
            HapticManager.puzzleSolved()
            lockNode.run(.sequence([.fadeOut(withDuration: 0.25), .removeFromParent()]))
            front?.run(.sequence([.group([.moveBy(x: 0, y: -24, duration: 0.45).eased(), .scale(to: 1.06, duration: 0.45)]),
                                  .fadeOut(withDuration: 0.2), .removeFromParent()]))
            run(.sequence([.wait(forDuration: 0.4), .run { [weak self] in
                self?.showOpen(animated: true, withKey: true)
                self?.host?.roomStateChanged(animated: true)
            }]))
            setCaption("Click. The drawer slides open. Something glints on the velvet.")
        } else {
            AudioManager.shared.play(.locked)
            HapticManager.error()
            front?.run(.shake(amount: 6, count: 4, duration: 0.3))
            dialLabels.forEach { l in
                l.run(.sequence([.colorize(with: Palette.red, colorBlendFactor: 1, duration: 0.1), .wait(forDuration: 0.3),
                                 .colorize(withColorBlendFactor: 0, duration: 0.2)]))
            }
            setCaption("The drawer rattles but stays shut.")
        }
    }

    private func showOpen(animated: Bool, withKey: Bool) {
        let size = fit(aspect: 1.45, fill: 0.92)
        let v = SKSpriteNode(texture: TextureFactory.make("insp.drawerOpen", size: size) { c, r in ObjectArt.drawDrawerOpen(c, r) }, size: size)
        v.position = artArea.center
        v.zPosition = 2
        panel.addChild(v)
        openView = v
        if animated { v.alpha = 0; v.setScale(0.92); v.run(.group([.fadeIn(withDuration: 0.35), .scale(to: 1, duration: 0.35)])) }
        guard withKey else { return }
        let ks = CGSize(width: size.width * 0.5, height: size.width * 0.19)
        let k = TouchSprite(texture: ItemArt.large(.ornateKey, size: ks), color: .clear, size: ks)
        k.position = CGPoint(x: 0, y: size.height * 0.18)
        k.zRotation = 0.12
        k.zPosition = 1
        k.isAccessibilityElement = true
        k.accessibilityLabel = "Ornate key"
        k.accessibilityHint = "Take the key."
        k.onTap = { [weak self] in self?.takeKey() }
        v.addChild(k)
        addSparkle(to: k, offset: CGPoint(x: -ks.width * 0.3, y: ks.height * 0.1))
        key = k
    }

    private func takeKey() {
        guard let k = key else { return }
        key = nil
        k.isUserInteractionEnabled = false
        k.childNode(withName: "sparkle")?.removeFromParent()
        AudioManager.shared.play(.keyPickup)
        HapticManager.puzzleSolved()
        PuzzleManager.collectKey()
        host?.inventoryChanged(highlight: .ornateKey)
        flyToInventory(k, item: .ornateKey) {}
        host?.roomStateChanged(animated: true)
        setCaption("Ornate Key added to your inventory.")
    }
}

/// STEP 6 — The decorative box. The ornate key opens it; inside is the symbol card.
final class BoxInspection: InspectionOverlay {
    private let box = SKSpriteNode()
    private var card: TouchSprite?
    private var busy = false
    private let boxSize: CGSize

    init(screenSize: CGSize, insets: UIEdgeInsets, host: InspectionHost?, autoUseKey: Bool = false) {
        let p = PuzzleManager.progress
        let cap: String
        if !p.boxOpened { cap = PuzzleManager.canOpenBox ? "The ornate key might fit this keyhole. Tap the lock." : "Locked. The keyhole is small and ornate." }
        else if !p.cardCollected { cap = "A card rests on the velvet." }
        else { cap = "The box is empty now." }
        boxSize = CGSize(width: 1, height: 1)
        super.init(screenSize: screenSize, insets: insets, title: "Decorative Box", caption: cap, host: host)
        let size = fit(aspect: 112 / 84, fill: 0.9)
        box.size = size
        box.position = CGPoint(x: artArea.midX, y: artArea.midY - size.height * 0.08)
        box.zPosition = 2
        panel.addChild(box)
        addBackGlow(at: box.position, size: size.width * 1.6, alpha: 0.16)
        setTexture(open: p.boxOpened)
        if !p.boxOpened {
            let hit = TouchSprite(size: size)
            hit.zPosition = 3
            hit.isAccessibilityElement = true
            hit.accessibilityLabel = "Box keyhole"
            hit.accessibilityHint = PuzzleManager.canOpenBox ? "Use the ornate key." : "Locked."
            hit.onTap = { [weak self] in self?.tryOpen() }
            hit.name = "hit"
            box.addChild(hit)
            if PuzzleManager.canOpenBox { addSparkle(to: hit, offset: CGPoint(x: 0, y: -size.height * 0.03)) }
            if autoUseKey && PuzzleManager.canOpenBox {
                run(.sequence([.wait(forDuration: 0.45), .run { [weak self] in self?.tryOpen() }]))
            }
        } else if !p.cardCollected {
            addCard(animated: false)
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func setTexture(open: Bool) {
        let s = box.size
        box.texture = TextureFactory.make("insp.box.\(open)", size: s) { c, r in ObjectArt.drawBox(c, r, open: open) }
    }

    private func tryOpen() {
        guard !busy else { return }
        guard PuzzleManager.canOpenBox else {
            AudioManager.shared.play(.locked)
            HapticManager.error()
            box.run(.shake(amount: 5, count: 3, duration: 0.25))
            setCaption("Locked. The keyhole is small and ornate.")
            return
        }
        busy = true
        // Commit immediately so closing the view mid-animation can't lose progress.
        _ = PuzzleManager.openBox()
        host?.inventoryChanged(highlight: nil)
        box.childNode(withName: "hit")?.removeFromParent()
        // Escutcheon keyhole position in sprite coords (y-up).
        let keyhole = CGPoint(x: 0, y: box.size.height * (0.5 - 0.56))
        let ks = CGSize(width: box.size.width * 0.42, height: box.size.width * 0.16)
        let k = SKSpriteNode(texture: ItemArt.large(.ornateKey, size: ks), size: ks)
        k.anchorPoint = CGPoint(x: 0.92, y: 0.5)
        k.zRotation = .pi / 2
        k.position = CGPoint(x: keyhole.x, y: keyhole.y - box.size.height * 0.9)
        k.alpha = 0
        k.zPosition = 4
        box.addChild(k)
        let insert = SKAction.group([.fadeIn(withDuration: 0.2), .move(to: CGPoint(x: keyhole.x, y: keyhole.y - 4), duration: 0.55).eased()])
        let turn = SKAction.sequence([.run { AudioManager.shared.play(.boxUnlock) }, .scaleX(to: 0.35, duration: 0.25), .wait(forDuration: 0.25)])
        k.run(.sequence([insert, turn, .fadeOut(withDuration: 0.2), .removeFromParent(), .run { [weak self] in self?.lidOpens() }]))
        setCaption("The key turns with a soft click…")
    }

    private func lidOpens() {
        HapticManager.puzzleSolved()
        host?.roomStateChanged(animated: true)
        let flash = SKSpriteNode(texture: UIArt.glow(), size: CGSize(width: box.size.width * 1.6, height: box.size.width * 1.2))
        flash.color = Palette.lamp
        flash.colorBlendFactor = 1
        flash.blendMode = .add
        flash.alpha = 0
        flash.position = CGPoint(x: 0, y: box.size.height * 0.1)
        flash.zPosition = 5
        box.addChild(flash)
        flash.run(.sequence([.fadeAlpha(to: 0.8, duration: 0.2), .fadeAlpha(to: 0.0, duration: 0.8), .removeFromParent()]))
        box.run(.sequence([.scale(to: 1.04, duration: 0.12), .scale(to: 1, duration: 0.2)]))
        setTexture(open: true)
        let b = Particles.burst(count: 20, speed: 70)
        b.position = CGPoint(x: 0, y: box.size.height * 0.05)
        b.zPosition = 6
        box.addChild(b)
        addCard(animated: true)
        setCaption("The lid opens. A card rests on the velvet.")
    }

    private func addCard(animated: Bool) {
        let cs = CGSize(width: box.size.width * 0.62, height: box.size.width * 0.31)
        let c = TouchSprite(texture: ItemArt.large(.symbolCard, size: cs), color: .clear, size: cs)
        let target = CGPoint(x: 0, y: box.size.height * 0.28)
        c.zPosition = 6
        c.isAccessibilityElement = true
        c.accessibilityLabel = "Symbol card"
        c.accessibilityHint = "Take the card."
        c.onTap = { [weak self] in self?.takeCard() }
        box.addChild(c)
        if animated {
            c.position = CGPoint(x: 0, y: box.size.height * 0.05)
            c.setScale(0.4)
            c.alpha = 0
            c.run(.sequence([.wait(forDuration: 0.3), .group([.fadeIn(withDuration: 0.3), .move(to: target, duration: 0.6).eased(), .scale(to: 1, duration: 0.6)])]))
        } else {
            c.position = target
        }
        addSparkle(to: c, offset: CGPoint(x: cs.width * 0.35, y: cs.height * 0.3))
        card = c
    }

    private func takeCard() {
        guard let c = card else { return }
        card = nil
        c.isUserInteractionEnabled = false
        c.childNode(withName: "sparkle")?.removeFromParent()
        AudioManager.shared.play(.paper)
        HapticManager.puzzleSolved()
        PuzzleManager.collectCard()
        host?.inventoryChanged(highlight: .symbolCard)
        flyToInventory(c, item: .symbolCard) {}
        setCaption("Symbol Card added to your inventory.")
    }
}
