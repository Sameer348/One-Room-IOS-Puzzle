import SpriteKit

/// The illustrated room: a baked background plus separate sprites for every object that
/// can be tapped or animated. Lives in world space (y-up room units).
final class RoomNode: SKNode {
    let texScale: CGFloat

    private(set) var objects: [RoomObjectID: InteractiveObject] = [:]
    private let lampGlow = SKSpriteNode(texture: UIArt.glow())
    private let lampCore = SKSpriteNode(texture: UIArt.glow())
    private let paintingMarks = SKSpriteNode()
    private let doorwayLight = SKSpriteNode()
    private let doorGlow = SKSpriteNode(texture: UIArt.glow())
    private let floorShaft = SKSpriteNode()
    private let keypadLED = SKSpriteNode(texture: UIArt.dot())
    private var handle: SKSpriteNode!
    private var secondHand: SKSpriteNode!
    private var doorParticles: SKEmitterNode?

    init(texScale: CGFloat) {
        self.texScale = texScale
        super.init()
        build()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    // MARK: Build

    private func place(_ id: RoomObjectID, _ rect: CGRect, z: CGFloat, label: String, hint: String, texture: SKTexture) -> InteractiveObject {
        let o = InteractiveObject(id: id, texture: texture, size: rect.size, label: label, hint: hint)
        o.position = rect.center
        o.zPosition = z
        addChild(o)
        objects[id] = o
        return o
    }

    private func tex(_ key: String, _ size: CGSize, _ draw: @escaping (CGContext, CGRect) -> Void) -> SKTexture {
        TextureFactory.make("room.\(key)", size: size, scale: texScale, draw: draw)
    }

    private func build() {
        let L = RoomLayout.self
        let bg = SKSpriteNode(texture: RoomArt.background(scale: texScale), size: L.canvas)
        bg.position = CGPoint(x: L.size.width / 2, y: L.size.height / 2)
        bg.zPosition = 0
        addChild(bg)

        // Light behind the door (revealed when it opens).
        doorwayLight.texture = tex("doorway", L.doorLeaf.size) { c, r in
            c.radial(r.p(0.4, 0.55), r.height * 0.75, [UIColor(hex: 0xFFFBEA), UIColor(hex: 0xFFE0A0), UIColor(hex: 0xFFB24A), UIColor(hex: 0xC8641A)], [0, 0.3, 0.7, 1])
        }
        doorwayLight.size = L.doorLeaf.size
        doorwayLight.position = L.doorLeaf.center
        doorwayLight.zPosition = 1.5
        doorwayLight.alpha = 0
        addChild(doorwayLight)

        _ = place(.rug, L.rug, z: 1, label: "Rug", hint: "A patterned rug.", texture: RoomArt.rug(scale: texScale))
        _ = place(.bookshelf, L.bookshelf, z: 2, label: "Bookshelf", hint: "Inspect the books.", texture: RoomArt.bookshelf(scale: texScale))
        _ = place(.shelfPlant, L.shelfPlant, z: 3, label: "Hanging plant", hint: "A trailing plant.",
                  texture: tex("shelfPlant", L.shelfPlant.size) { c, r in ObjectArt.drawShelfPlant(c, r) })
        objects[.shelfPlant]?.hitRect = CGRect(x: -60, y: L.shelfPlant.height / 2 - 220, width: 140, height: 200)

        let painting = place(.painting, L.painting, z: 2, label: "Painting", hint: "A framed landscape. Inspect it.",
                             texture: tex("painting", L.painting.size) { c, r in ObjectArt.drawPainting(c, r) })
        paintingMarks.texture = tex("paintingMarks", L.painting.size) { c, r in ObjectArt.drawPaintingMarks(c, r) }
        paintingMarks.size = L.painting.size
        paintingMarks.zPosition = 0.5
        paintingMarks.alpha = 0
        paintingMarks.blendMode = .add
        painting.addChild(paintingMarks)

        _ = place(.sconce, L.sconce, z: 2, label: "Wall sconce", hint: "A small wall light.",
                  texture: tex("sconce", L.sconce.size) { c, r in ObjectArt.drawSconce(c, r) })
        let sconceGlow = SKSpriteNode(texture: UIArt.glow(), size: CGSize(width: 260, height: 260))
        sconceGlow.color = Palette.lamp
        sconceGlow.colorBlendFactor = 1
        sconceGlow.blendMode = .add
        sconceGlow.alpha = 0.32
        sconceGlow.position = CGPoint(x: L.sconce.midX, y: L.sconce.maxY - 26)
        sconceGlow.zPosition = 29
        addChild(sconceGlow)

        let clock = place(.clock, L.clock, z: 2, label: "Wall clock", hint: "An antique clock.",
                          texture: tex("clock", L.clock.size) { c, r in ObjectArt.drawClock(c, r) })
        secondHand = SKSpriteNode(texture: tex("secondHand", CGSize(width: 6, height: 80)) { c, r in
            c.fill(rectPath(CGRect(x: r.midX - 0.8, y: 0, width: 1.6, height: r.height)), UIColor(hex: 0x8A1E14))
            c.fill(circlePath(CGPoint(x: r.midX, y: r.height * 0.82), 2.6), UIColor(hex: 0x8A1E14))
        }, size: CGSize(width: 6, height: 80))
        secondHand.anchorPoint = CGPoint(x: 0.5, y: 0.18)
        secondHand.zPosition = 1
        clock.addChild(secondHand)
        var ticks: [SKAction] = []
        for _ in 0..<60 {
            ticks.append(.rotate(byAngle: -.pi / 30, duration: 0.08))
            ticks.append(.wait(forDuration: 0.92))
        }
        secondHand.run(.repeatForever(.sequence(ticks)))

        let door = place(.door, L.doorLeaf, z: 2, label: "Locked door", hint: "Opens the door keypad.",
                         texture: tex("door", L.doorLeaf.size) { c, r in ObjectArt.drawDoor(c, r) })
        door.anchorPoint = CGPoint(x: 1, y: 0.5)
        door.position = CGPoint(x: L.doorLeaf.maxX, y: L.doorLeaf.midY)
        handle = SKSpriteNode(texture: tex("handle", CGSize(width: 56, height: 18)) { c, r in ObjectArt.drawHandle(c, r) },
                              size: CGSize(width: 56, height: 18))
        handle.anchorPoint = CGPoint(x: 9 / 56, y: 0.5)
        handle.position = CGPoint(x: -L.doorLeaf.width + L.doorLeaf.width * 0.11, y: -L.doorLeaf.height * 0.02)
        handle.zPosition = 1
        door.addChild(handle)

        _ = place(.keypad, L.keypad, z: 2, label: "Door keypad", hint: "Enter the door code.",
                  texture: tex("keypad", L.keypad.size) { c, r in ObjectArt.drawKeypad(c, r) })
        objects[.keypad]?.hitRect = CGRect(x: -34, y: -50, width: 68, height: 100)
        keypadLED.size = CGSize(width: 14, height: 14)
        keypadLED.color = Palette.red
        keypadLED.colorBlendFactor = 1
        keypadLED.blendMode = .add
        keypadLED.position = CGPoint(x: 0, y: L.keypad.height * 0.35)
        keypadLED.zPosition = 1
        objects[.keypad]?.addChild(keypadLED)
        keypadLED.run(.repeatForever(.sequence([.fadeAlpha(to: 0.45, duration: 1.2), .fadeAlpha(to: 1, duration: 1.2)])))

        _ = place(.desk, L.desk, z: 3, label: "Desk", hint: "A heavy wooden desk.", texture: RoomArt.desk(scale: texScale))
        _ = place(.drawer, L.drawer, z: 3.5, label: "Locked desk drawer", hint: "Has a three-dial combination lock.",
                  texture: tex("drawerClosed", L.drawer.size) { c, r in ObjectArt.drawDrawerFront(c, r, detailed: false) })
        _ = place(.pencils, L.pencilCup, z: 4, label: "Pencil cup", hint: "Pencils and pens.",
                  texture: tex("pencils", L.pencilCup.size) { c, r in ObjectArt.drawPencilCup(c, r) })
        _ = place(.box, L.box, z: 4, label: "Decorative box", hint: "An ornate locked box.",
                  texture: tex("boxClosed", L.box.size) { c, r in ObjectArt.drawBox(c, r, open: false) })
        _ = place(.lamp, L.lamp, z: 4, label: "Desk lamp", hint: "A brass lamp. Inspect it.",
                  texture: tex("lamp", L.lamp.size) { c, r in ObjectArt.drawLamp(c, r, plate: true) })

        // Warm lamp light over everything (additive).
        lampGlow.size = CGSize(width: 1100, height: 1100)
        lampGlow.color = Palette.lamp
        lampGlow.colorBlendFactor = 1
        lampGlow.blendMode = .add
        lampGlow.alpha = 0.3
        lampGlow.position = CGPoint(x: L.lamp.midX, y: L.lamp.minY + L.lamp.height * 0.75)
        lampGlow.zPosition = 30
        addChild(lampGlow)
        lampCore.size = CGSize(width: 220, height: 160)
        lampCore.color = Palette.lampHot
        lampCore.colorBlendFactor = 1
        lampCore.blendMode = .add
        lampCore.alpha = 0.55
        lampCore.position = CGPoint(x: L.lamp.midX, y: L.lamp.minY + L.lamp.height * 0.74)
        lampCore.zPosition = 31
        addChild(lampCore)
        startFlicker()

        // Foreground plant (adds depth).
        _ = place(.plant, L.floorPlant, z: 20, label: "Potted plant", hint: "A large leafy plant.",
                  texture: tex("floorPlant", L.floorPlant.size) { c, r in ObjectArt.drawFloorPlant(c, r) })
        if let plant = objects[.plant] {
            plant.anchorPoint = CGPoint(x: 0.5, y: 0)
            plant.position = CGPoint(x: L.floorPlant.midX, y: L.floorPlant.minY)
            plant.run(.repeatForever(.sequence([.rotate(toAngle: 0.012, duration: 3.2).eased(), .rotate(toAngle: -0.01, duration: 3.6).eased()])))
        }

        // Light shaft on the floor when the door opens.
        let shaftRect = CGRect(x: 520, y: 0, width: 560, height: 410)
        floorShaft.texture = tex("shaft", shaftRect.size) { c, r in
            let p = polyPath([CGPoint(x: 712 - 520, y: 10), CGPoint(x: 938 - 520, y: 10), CGPoint(x: r.width, y: r.height), CGPoint(x: 20, y: r.height)])
            c.linear(p, [Palette.lamp.a(0.7), Palette.lamp.a(0.0)], CGPoint(x: r.midX, y: 0), CGPoint(x: r.midX, y: r.height))
        }
        floorShaft.size = shaftRect.size
        floorShaft.position = shaftRect.center
        floorShaft.blendMode = .add
        floorShaft.alpha = 0
        floorShaft.zPosition = 19
        addChild(floorShaft)
        doorGlow.size = CGSize(width: 900, height: 1000)
        doorGlow.color = Palette.lamp
        doorGlow.colorBlendFactor = 1
        doorGlow.blendMode = .add
        doorGlow.alpha = 0
        doorGlow.position = L.doorLeaf.center
        doorGlow.zPosition = 32
        addChild(doorGlow)

        // Dust floating in the lamplight.
        let dust = Particles.dust(area: CGSize(width: 900, height: 1000))
        dust.position = CGPoint(x: 500, y: 800)
        dust.particleScale = 0.45
        dust.particleScaleRange = 0.25
        dust.zPosition = 25
        addChild(dust)
    }

    private func startFlicker() {
        var seq: [SKAction] = []
        var rng = SeededRandom(9)
        for _ in 0..<14 {
            let a = rng.range(0.9, 1.06)
            seq.append(.customAction(withDuration: rng.range(0.12, 0.6)) { [weak self] _, _ in
                guard let self = self else { return }
                self.lampGlow.xScale = a
                self.lampGlow.yScale = a
            })
        }
        lampGlow.run(.repeatForever(.sequence(seq)), withKey: "flicker")
        lampCore.run(.repeatForever(.sequence([.fadeAlpha(to: 0.48, duration: 0.9), .fadeAlpha(to: 0.6, duration: 0.7),
                                                .fadeAlpha(to: 0.52, duration: 0.15), .fadeAlpha(to: 0.58, duration: 1.1)])))
    }

    /// Used when the room is only a backdrop (main menu).
    func disableInteraction() {
        objects.values.forEach { $0.isTappable = false }
    }

    /// Topmost tappable object at `p` (room coordinates).
    func object(at p: CGPoint) -> InteractiveObject? {
        objects.values.filter { $0.hit(p) }.max { $0.zPosition < $1.zPosition }
    }

    // MARK: State

    func apply(_ p: GameProgress, animated: Bool) {
        setLampBright(p.lampPlateOpened, animated: animated)
        setDrawerOpen(p.drawerUnlocked)
        setBoxOpen(p.boxOpened)
        if p.doorUnlocked { keypadLED.removeAllActions(); keypadLED.alpha = 1; keypadLED.color = Palette.green }
    }

    func setLampBright(_ on: Bool, animated: Bool) {
        objects[.lamp]?.texture = tex(on ? "lampOpen" : "lamp", RoomLayout.lamp.size) { c, r in ObjectArt.drawLamp(c, r, plate: !on, carving: on) }
        let d = animated ? 1.2 : 0
        lampGlow.run(.fadeAlpha(to: on ? 0.42 : 0.3, duration: d))
        if on {
            paintingMarks.removeAllActions()
            paintingMarks.run(.sequence([.fadeAlpha(to: 0.4, duration: d),
                                         .repeatForever(.sequence([.fadeAlpha(to: 0.15, duration: 1.8), .fadeAlpha(to: 0.4, duration: 1.8)]))]))
        } else {
            paintingMarks.removeAllActions()
            paintingMarks.alpha = 0
        }
    }

    func setDrawerOpen(_ open: Bool) {
        guard let d = objects[.drawer] else { return }
        let L = RoomLayout.self
        if open {
            let size = CGSize(width: L.drawer.width + 8, height: 74)
            d.texture = tex("drawerOpen", size) { c, r in ObjectArt.drawDrawerOpen(c, r) }
            d.size = size
            d.position = CGPoint(x: L.drawer.midX, y: L.drawer.minY - 12 + size.height / 2)
            d.accessibilityLabel = "Open desk drawer"
        } else {
            d.texture = tex("drawerClosed", L.drawer.size) { c, r in ObjectArt.drawDrawerFront(c, r, detailed: false) }
            d.size = L.drawer.size
            d.position = L.drawer.center
            d.accessibilityLabel = GameSession.shared.progress.keyCollected ? "Empty desk drawer" : "Locked desk drawer"
        }
    }

    func setBoxOpen(_ open: Bool) {
        guard let b = objects[.box] else { return }
        b.texture = tex(open ? "boxOpen" : "boxClosed", RoomLayout.box.size) { c, r in ObjectArt.drawBox(c, r, open: open) }
        b.accessibilityLabel = open ? "Open decorative box" : "Decorative box"
    }

    // MARK: Door sequence

    func keypadAccepted() {
        keypadLED.removeAllActions()
        keypadLED.alpha = 1
        keypadLED.run(.colorize(with: Palette.green, colorBlendFactor: 1, duration: 0.2))
        keypadLED.run(.sequence([.scale(to: 1.8, duration: 0.15), .scale(to: 1, duration: 0.2)]))
    }

    func unlockHandle() {
        handle.run(.sequence([.rotate(toAngle: -0.55, duration: 0.25).eased(), .wait(forDuration: 0.25), .rotate(toAngle: 0, duration: 0.3).eased()]))
    }

    func openDoor(duration: TimeInterval = 2.6) {
        guard let door = objects[.door] else { return }
        door.isTappable = false
        doorwayLight.run(.fadeIn(withDuration: duration * 0.4))
        let swing = SKAction.scaleX(to: 0.14, duration: duration).eased()
        door.run(.group([swing, .colorize(with: .black, colorBlendFactor: 0.45, duration: duration)]))
        floorShaft.run(.sequence([.wait(forDuration: duration * 0.2), .fadeAlpha(to: 0.9, duration: duration * 0.8)]))
        doorGlow.run(.sequence([.wait(forDuration: duration * 0.15), .fadeAlpha(to: 0.55, duration: duration)]))
        let e = Particles.doorLight(width: RoomLayout.doorLeaf.width * 0.8, height: RoomLayout.doorLeaf.height * 0.9)
        e.position = RoomLayout.doorLeaf.center
        e.zPosition = 33
        e.particleBirthRate = 0
        addChild(e)
        doorParticles = e
        e.run(.sequence([.wait(forDuration: duration * 0.3), .run { e.particleBirthRate = 26 }]))
    }

    /// Restores the final open-door look without animation (resume after completion).
    func showDoorOpen() {
        guard let door = objects[.door] else { return }
        door.xScale = 0.14
        door.color = .black
        door.colorBlendFactor = 0.45
        door.isTappable = false
        doorwayLight.alpha = 1
        floorShaft.alpha = 0.9
        doorGlow.alpha = 0.55
    }

    var doorCenter: CGPoint { RoomLayout.doorLeaf.center }
}
