import SpriteKit

/// STEP 7 — The door keypad. Four digits; correct code unlocks the door.
final class KeypadInspection: OverlayNode {
    weak var host: InspectionHost?
    private var entered: [Int] = []
    private var slots: [SKSpriteNode] = []
    private var slotLabels: [StyledLabel] = []
    private let message: StyledLabel
    private var locked = false
    private let slotRow = SKNode()

    init(screenSize: CGSize, insets: UIEdgeInsets, host: InspectionHost?) {
        self.host = host
        message = StyledLabel("The door's lock asks for four digits.", font: Fonts.italic, size: 16, color: Palette.creamDim, width: 260)
        super.init(screenSize: screenSize, insets: insets)
        AudioManager.shared.play(.interact, volume: 0.7)

        let keyW: CGFloat = 70, keyH: CGFloat = 50, gapX: CGFloat = 12, gapY: CGFloat = 10
        let width = min(screenSize.width - 36, keyW * 3 + gapX * 2 + 60)
        let height: CGFloat = 446
        let panel = PanelNode(size: CGSize(width: width, height: height), title: "Enter Code")
        content.addChild(panel)
        addCloseButton(to: panel)

        // Code slots.
        slotRow.position = CGPoint(x: 0, y: panel.top - 100)
        panel.addChild(slotRow)
        let slotTex = UIArt.slot(CGSize(width: 50, height: 56), selected: false)
        for i in 0..<4 {
            let s = SKSpriteNode(texture: slotTex, size: CGSize(width: 50, height: 56))
            s.position = CGPoint(x: CGFloat(i) * 58 - 87, y: 0)
            slotRow.addChild(s)
            slots.append(s)
            let l = StyledLabel("", font: Fonts.bold, size: 28, color: Palette.goldLight)
            l.position = s.position
            l.zPosition = 1
            slotRow.addChild(l)
            slotLabels.append(l)
        }
        message.position = CGPoint(x: 0, y: panel.top - 150)
        panel.addChild(message)

        // Keys: 1-9, blank, 0, backspace.
        let gridTop = panel.top - 200
        let labels: [String?] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", nil, "0", "⌫"]
        for (i, t) in labels.enumerated() {
            guard let t = t else { continue }
            let row = i / 3, col = i % 3
            let pos = CGPoint(x: CGFloat(col - 1) * (keyW + gapX), y: gridTop - CGFloat(row) * (keyH + gapY))
            let isBack = t == "⌫"
            let b = GameButton(title: isBack ? nil : t, icon: isBack ? .back : nil, style: .outline, size: CGSize(width: keyW, height: keyH),
                               fontSize: 24, accessibility: isBack ? "Delete" : t)
            b.position = pos
            b.debounce = 0.04
            b.action = { [weak self] in
                if isBack { self?.backspace() } else if let d = Int(t) { self?.press(d) }
            }
            panel.addChild(b)
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func refreshSlots() {
        for i in 0..<4 { slotLabels[i].update(i < entered.count ? "\(entered[i])" : "") }
    }

    private func press(_ d: Int) {
        guard !locked, entered.count < 4 else { return }
        entered.append(d)
        AudioManager.shared.play(.keypad, volume: 0.7)
        refreshSlots()
        let s = slots[entered.count - 1]
        s.run(.sequence([.scale(to: 1.08, duration: 0.06), .scale(to: 1, duration: 0.08)]))
        if entered.count == 4 { submit() }
    }

    private func backspace() {
        guard !locked, !entered.isEmpty else { return }
        entered.removeLast()
        AudioManager.shared.play(.keypad, volume: 0.5)
        refreshSlots()
    }

    private func submit() {
        locked = true
        if PuzzleManager.tryDoor(entered) {
            AudioManager.shared.play(.success)
            HapticManager.success()
            message.update("Accepted.")
            message.setColor(Palette.goldLight)
            for (i, s) in slots.enumerated() {
                s.texture = UIArt.slot(CGSize(width: 50, height: 56), selected: true)
                s.run(.sequence([.wait(forDuration: Double(i) * 0.06), .scale(to: 1.12, duration: 0.1), .scale(to: 1, duration: 0.12)]))
            }
            slotLabels.forEach { $0.run(.colorize(with: Palette.green, colorBlendFactor: 1, duration: 0.2)) }
            run(.sequence([.wait(forDuration: 0.8), .run { [weak self] in
                self?.dismiss()
                self?.host?.doorCodeAccepted()
            }]))
        } else {
            AudioManager.shared.play(.keypadError)
            HapticManager.error()
            message.update("The keypad blinks red. Try again.")
            slotRow.run(.shake(amount: 9, count: 4, duration: 0.32))
            slotLabels.forEach { $0.run(.colorize(with: Palette.red, colorBlendFactor: 1, duration: 0.1)) }
            run(.sequence([.wait(forDuration: 0.7), .run { [weak self] in
                guard let self = self else { return }
                self.entered.removeAll()
                self.slotLabels.forEach { $0.colorBlendFactor = 0 }
                self.refreshSlots()
                self.locked = false
            }]))
        }
    }
}
