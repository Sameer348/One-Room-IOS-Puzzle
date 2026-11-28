import SpriteKit

/// The playable room. Owns the camera, HUD and overlay stack; delegates rules to PuzzleManager
/// and close-ups to the Inspection overlays.
final class GameScene: BaseScene, InspectionHost {
    private let world = SKNode()
    private let cam = SKCameraNode()
    private let overlayLayer = SKNode()
    private var room: RoomNode!
    private var hud: HUDNode!
    private var overlay: OverlayNode?
    private var fitScale: CGFloat = 0.4
    private var sequenceRunning = false

    // MARK: Layout

    /// Room scale (points per room unit) that fits the room between the top bar and inventory.
    static func roomFitScale(size: CGSize, insets: UIEdgeInsets) -> CGFloat {
        let area = roomViewport(size: size, insets: insets)
        let w = size.width / RoomLayout.size.width, h = area.height / RoomLayout.size.height
        guard isWide(size: size, insets: insets) else { return min(w, h) }
        // Wider screens (iPad): grow until the painted canvas covers the whole screen,
        // cropping a little ceiling/floor rather than showing empty bands at the sides.
        let cover = max(size.width / RoomLayout.canvas.width, size.height / RoomLayout.canvas.height)
        return min(w, max(h, cover))
    }

    /// True when the room is height-limited (wider aspect than the room, e.g. iPad).
    static func isWide(size: CGSize, insets: UIEdgeInsets) -> Bool {
        let area = roomViewport(size: size, insets: insets)
        return area.height / RoomLayout.size.height < size.width / RoomLayout.size.width
    }

    /// Vertical band (camera space, y-up from screen centre) available for the room.
    static func roomViewport(size: CGSize, insets: UIEdgeInsets) -> (top: CGFloat, bottom: CGFloat, height: CGFloat) {
        let top = size.height / 2 - max(insets.top, 12) - HUDNode.topBarHeight
        let bottom = -size.height / 2 + max(insets.bottom, 10) + InventoryPanel.height + 6
        return (top, bottom, max(100, top - bottom))
    }

    override init(size: CGSize, insets: UIEdgeInsets) {
        super.init(size: size, insets: insets)
        build()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func build() {
        addChild(world)
        addChild(cam)
        camera = cam

        room = RoomNode(texScale: SceneRouter.shared.roomTexScale())
        world.addChild(room)

        let vp = GameScene.roomViewport(size: size, insets: insets)
        fitScale = GameScene.roomFitScale(size: size, insets: insets)
        let wide = GameScene.isWide(size: size, insets: insets)
        let vig = SKSpriteNode(texture: UIArt.vignette(CGSize(width: 200, height: 300)),
                               size: wide ? CGSize(width: size.width * 1.08, height: size.height * 1.08)
                                          : CGSize(width: RoomLayout.size.width * fitScale * 1.06, height: vp.height * 1.08))
        vig.position = CGPoint(x: 0, y: wide ? 0 : (vp.top + vp.bottom) / 2)
        vig.zPosition = Z.lighting
        cam.addChild(vig)

        hud = HUDNode(screenSize: size, insets: insets)
        hud.zPosition = Z.hud
        cam.addChild(hud)
        overlayLayer.zPosition = Z.overlay
        cam.addChild(overlayLayer)

        hud.back.action = { SceneRouter.shared.showMenu() }
        hud.hint.action = { [weak self] in self?.showHint() }
        hud.settings.action = { [weak self] in self?.showSettings() }
        hud.inventory.onSelect = { [weak self] item in self?.itemSelected(item) }
        hud.inventory.onInspect = { [weak self] item in self?.inspectItem(item) }

        applyCamera()
        let p = GameSession.shared.progress
        room.apply(p, animated: false)
        hud.inventory.refresh(p.inventory)
        if p.completed || p.doorUnlocked {
            room.showDoorOpen()
        }
    }

    private func applyCamera() {
        let vp = GameScene.roomViewport(size: size, insets: insets)
        cam.setScale(1 / fitScale)
        let midY = (vp.top + vp.bottom) / 2
        cam.position = CGPoint(x: RoomLayout.size.width / 2, y: RoomLayout.size.height / 2 - midY / fitScale)
    }

    override func didMove(to view: SKView) {
        AudioManager.shared.ensureMusic()
        GameSession.shared.beginTiming()
        let p = GameSession.shared.progress
        if p.doorUnlocked && !p.completed {
            // Code was accepted before the app closed: finish the escape.
            run(.sequence([.wait(forDuration: 0.6), .run { [weak self] in self?.playEscapeSequence(alreadyOpen: true) }]))
        } else if p.completed {
            run(.sequence([.wait(forDuration: 0.5), .run { [weak self] in self?.showCompletion() }]))
        } else if p.inventory.isEmpty && !p.lampPlateOpened {
            run(.sequence([.wait(forDuration: 1.0), .run { [weak self] in
                self?.hud.toast.show("You wake in a locked room. The door won't budge. Look around.", duration: 4)
            }]))
        }
    }

    override func willMove(from view: SKView) {
        GameSession.shared.pauseTiming()
        GameSession.shared.save()
    }

    private var isInputLocked: Bool { sequenceRunning || overlay != nil }

    // MARK: Taps

    private var pressed: InteractiveObject?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isInputLocked, let t = touches.first else { return }
        pressed = room.object(at: t.location(in: room))
        pressed?.pressFeedback(true)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        let p = pressed
        pressed = nil
        p?.pressFeedback(false)
        guard let obj = p, let t = touches.first, room.object(at: t.location(in: room)) === obj else { return }
        handleTap(obj.objectID)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        pressed?.pressFeedback(false)
        pressed = nil
    }

    private func handleTap(_ id: RoomObjectID) {
        guard !isInputLocked else { return }
        let p = GameSession.shared.progress
        let selected = hud.inventory.selected
        hud.toast.hide()

        // Using a selected item on an object.
        if let item = selected {
            hud.inventory.clearSelection()
            if item == .ornateKey && id == .box {
                present(BoxInspection(screenSize: size, insets: insets, host: self, autoUseKey: true))
                return
            }
            if item == .ornateKey && id != .box {
                AudioManager.shared.play(.locked, volume: 0.6)
                hud.toast.show("The key doesn't fit here.")
                return
            }
        }

        switch id {
        case .lamp:
            present(LampInspection(screenSize: size, insets: insets, host: self))
        case .painting:
            present(PaintingInspection(screenSize: size, insets: insets, host: self))
        case .bookshelf, .shelfPlant:
            present(BookshelfInspection(screenSize: size, insets: insets, host: self))
        case .drawer:
            present(DrawerInspection(screenSize: size, insets: insets, host: self))
        case .box:
            present(BoxInspection(screenSize: size, insets: insets, host: self))
        case .door, .keypad:
            if p.doorUnlocked { return }
            present(KeypadInspection(screenSize: size, insets: insets, host: self))
        case .desk:
            tapFeedback("A heavy oak desk. Its centre drawer has a combination lock.")
        case .clock:
            tapFeedback("Tick… tock. The clock keeps perfect time, unlike you.")
        case .rug:
            tapFeedback("A worn rug. Nothing hidden underneath.")
        case .plant:
            tapFeedback("A healthy plant. Someone has been watering it.")
        case .sconce:
            tapFeedback("A small brass wall light.")
        case .pencils:
            tapFeedback("Pencils, all neatly sharpened.")
        }
    }

    private func tapFeedback(_ text: String) {
        AudioManager.shared.play(.interact, volume: 0.5)
        HapticManager.tapLight()
        hud.toast.show(text)
    }

    private func present(_ o: OverlayNode) {
        guard overlay == nil, !sequenceRunning else { return }
        o.onDismiss = { [weak self] in
            guard let self = self else { return }
            self.overlay = nil
            // Safety net: always leave the room and inventory in sync with saved progress.
            self.hud.inventory.refresh(GameSession.shared.progress.inventory)
            self.room.apply(GameSession.shared.progress, animated: true)
        }
        o.present(in: overlayLayer)
        overlay = o
    }

    private func itemSelected(_ item: ItemID) {
        let hint = item == .ornateKey ? " — tap an object to use it, or tap again to inspect." : " — tap again to inspect."
        hud.toast.show(item.title + hint, duration: 2.5)
    }

    private func inspectItem(_ item: ItemID) {
        hud.inventory.clearSelection()
        present(ItemOverlay(item: item, screenSize: size, insets: insets, host: self))
    }

    private func showHint() {
        guard !isInputLocked else { return }
        present(HintOverlay(screenSize: size, insets: insets, hint: HintManager.nextHint()))
    }

    private func showSettings() {
        guard !isInputLocked else { return }
        let s = SettingsOverlay(screenSize: size, insets: insets, inGame: true)
        s.onReset = { SceneRouter.shared.startGame() }
        s.onMainMenu = { SceneRouter.shared.showMenu() }
        present(s)
    }

    // MARK: InspectionHost

    func inventoryChanged(highlight: ItemID?) {
        hud.inventory.refresh(GameSession.shared.progress.inventory, highlight: highlight)
    }

    func roomStateChanged(animated: Bool) {
        room.apply(GameSession.shared.progress, animated: animated)
    }

    func showToast(_ text: String) { hud.toast.show(text) }

    func inventoryTarget(for item: ItemID) -> CGPoint {
        let slot = hud.inventory.slotPosition(item) ?? hud.inventory.nextFreeSlotPosition
        return CGPoint(x: hud.inventory.position.x + slot.x, y: hud.inventory.position.y + slot.y)
    }

    func doorCodeAccepted() {
        playEscapeSequence(alreadyOpen: false)
    }

    // MARK: Escape

    private func playEscapeSequence(alreadyOpen: Bool) {
        guard !sequenceRunning else { return }
        sequenceRunning = true
        hud.setVisible(false)
        hud.toast.hide()
        // Push in toward the door, clamped so the view never leaves the painted room.
        let zoom: CGFloat = 1.3
        let k = fitScale * zoom
        let visW = size.width / k, visH = size.height / k
        let canvas = CGRect(x: -RoomLayout.margin.width, y: -RoomLayout.margin.height,
                            width: RoomLayout.canvas.width, height: RoomLayout.canvas.height)
        func clamp(_ v: CGFloat, _ lo: CGFloat, _ hi: CGFloat) -> CGFloat { lo > hi ? (lo + hi) / 2 : min(max(v, lo), hi) }
        let target = CGPoint(x: clamp(room.doorCenter.x - 40, canvas.minX + visW / 2, canvas.maxX - visW / 2),
                             y: clamp(room.doorCenter.y, canvas.minY + visH / 2, canvas.maxY - visH / 2))
        let move = SKAction.group([.move(to: target, duration: 1.8).eased(), .scale(to: 1 / k, duration: 1.8).eased()])
        cam.run(move)

        if alreadyOpen {
            room.showDoorOpen()
            run(.sequence([.wait(forDuration: 1.8), .run { [weak self] in self?.finishLevel() }]))
            return
        }
        run(.sequence([
            .wait(forDuration: 0.3),
            .run { [weak self] in self?.room.keypadAccepted(); AudioManager.shared.play(.keypad) },
            .wait(forDuration: 0.6),
            .run { [weak self] in
                self?.room.unlockHandle()
                AudioManager.shared.play(.doorUnlock)
                HapticManager.success()
            },
            .wait(forDuration: 0.9),
            .run { [weak self] in
                self?.room.openDoor(duration: 2.6)
                AudioManager.shared.play(.doorOpen)
            },
            .wait(forDuration: 4.2),
            .run { [weak self] in self?.finishLevel() },
        ]))
    }

    private func finishLevel() {
        PuzzleManager.markCompleted()
        AudioManager.shared.play(.complete)
        HapticManager.success()
        showCompletion()
    }

    private func showCompletion() {
        sequenceRunning = false
        hud.setVisible(false, animated: false)
        let c = CompletionOverlay(screenSize: size, insets: insets)
        c.onContinue = { SceneRouter.shared.showMenu() }
        c.onReplay = {
            GameSession.shared.newGame()
            HintManager.reset()
            SceneRouter.shared.startGame()
        }
        present(c)
    }
}
