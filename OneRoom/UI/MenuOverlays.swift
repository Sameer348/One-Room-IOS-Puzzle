import SpriteKit

// MARK: - How To Play

final class HowToPlayOverlay: OverlayNode {
    init(screenSize: CGSize, insets: UIEdgeInsets) {
        super.init(screenSize: screenSize, insets: insets)
        let rows: [(IconKind, String)] = [
            (.magnifier, "Tap objects to inspect them."),
            (.eye, "Look carefully for clues."),
            (.box, "Collect useful items."),
            (.puzzle, "Combine clues logically."),
            (.key, "Use items on compatible objects."),
            (.door, "Unlock the door."),
        ]
        let size = panelSize(maxWidth: 360, maxHeight: 560)
        let panel = PanelNode(size: size, title: "How to Play")
        content.addChild(panel)
        addCloseButton(to: panel)
        let listTop = panel.top - 84
        let okY = panel.bottom + 44
        let step = min(58, (listTop - okY - 40) / CGFloat(rows.count))
        for (i, row) in rows.enumerated() {
            let y = listTop - CGFloat(i) * step
            let icon = SKSpriteNode(texture: UIArt.icon(row.0, size: 34), size: CGSize(width: 34, height: 34))
            icon.position = CGPoint(x: -size.width / 2 + 44, y: y)
            icon.zPosition = 1
            panel.addChild(icon)
            let l = StyledLabel(row.1, font: Fonts.body, size: 17, color: Palette.cream, width: size.width - 110, align: .left)
            l.position = CGPoint(x: -size.width / 2 + 76, y: y)
            l.zPosition = 1
            panel.addChild(l)
        }
        let ok = GameButton(title: "OK", style: .gold, size: CGSize(width: 140, height: 44))
        ok.position = CGPoint(x: 0, y: okY)
        ok.zPosition = 2
        ok.action = { [weak self] in self?.dismiss() }
        panel.addChild(ok)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }
}

// MARK: - Settings

final class SettingsOverlay: OverlayNode {
    var onReset: (() -> Void)?
    var onMainMenu: (() -> Void)?

    init(screenSize: CGSize, insets: UIEdgeInsets, inGame: Bool) {
        super.init(screenSize: screenSize, insets: insets)
        let size = CGSize(width: min(340, screenSize.width - 36), height: inGame ? 420 : 360)
        let panel = PanelNode(size: size, title: "Settings")
        content.addChild(panel)
        addCloseButton(to: panel)

        let rows: [(IconKind, String, Bool, (Bool) -> Void)] = [
            (.speaker, "Sound", GameSettings.sound, { GameSettings.sound = $0 }),
            (.music, "Music", GameSettings.music, { GameSettings.music = $0 }),
            (.phone, "Haptics", GameSettings.haptics, { on in GameSettings.haptics = on; if on { HapticManager.tapLight() } }),
        ]
        var y = panel.top - 96
        for row in rows {
            let icon = SKSpriteNode(texture: UIArt.icon(row.0, size: 30), size: CGSize(width: 30, height: 30))
            icon.position = CGPoint(x: -size.width / 2 + 40, y: y)
            panel.addChild(icon)
            let l = StyledLabel(row.1, font: Fonts.body, size: 19, color: Palette.cream, align: .left)
            l.position = CGPoint(x: -size.width / 2 + 68, y: y)
            panel.addChild(l)
            let t = ToggleNode(isOn: row.2)
            t.position = CGPoint(x: size.width / 2 - 46, y: y)
            t.accessibilityLabel = row.1
            t.onChange = row.3
            panel.addChild(t)
            y -= 58
        }
        let reset = GameButton(title: "Reset Progress", style: .gold, size: CGSize(width: 200, height: 44), fontSize: 18)
        reset.position = CGPoint(x: 0, y: y - 12)
        reset.accessibilityHint = "Clears your progress after confirmation."
        reset.action = { [weak self] in self?.confirmReset() }
        panel.addChild(reset)
        if inGame {
            let menu = GameButton(title: "Main Menu", icon: .home, style: .outline, size: CGSize(width: 200, height: 44), fontSize: 18)
            menu.position = CGPoint(x: 0, y: y - 70)
            menu.action = { [weak self] in
                self?.dismiss()
                self?.onMainMenu?()
            }
            panel.addChild(menu)
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func confirmReset() {
        let d = ConfirmDialog(screenSize: screenSize, insets: insets, title: "Reset Progress?",
                              message: "This will clear your current progress.", confirm: "Reset", cancel: "Cancel")
        d.zPosition = 50
        d.onConfirm = { [weak self] in
            GameSession.shared.resetAll()
            HintManager.reset()
            self?.dismiss()
            self?.onReset?()
        }
        d.present(in: self)
    }
}

// MARK: - Confirm dialog

final class ConfirmDialog: OverlayNode {
    var onConfirm: (() -> Void)?

    init(screenSize: CGSize, insets: UIEdgeInsets, title: String, message: String, confirm: String, cancel: String) {
        super.init(screenSize: screenSize, insets: insets, dim: 0.6)
        let size = CGSize(width: min(300, screenSize.width - 40), height: 190)
        let panel = PanelNode(size: size)
        content.addChild(panel)
        let t = StyledLabel(title, font: Fonts.title, size: 22, color: Palette.cream).withShadow()
        t.position = CGPoint(x: 0, y: 56)
        panel.addChild(t)
        let m = StyledLabel(message, font: Fonts.body, size: 16, color: Palette.creamDim, width: size.width - 50)
        m.position = CGPoint(x: 0, y: 12)
        panel.addChild(m)
        let bw = (size.width - 60) / 2
        let c = GameButton(title: cancel, style: .brown, size: CGSize(width: bw, height: 42), fontSize: 18)
        c.position = CGPoint(x: -bw / 2 - 8, y: -52)
        c.action = { [weak self] in self?.dismiss() }
        panel.addChild(c)
        let ok = GameButton(title: confirm, style: .red, size: CGSize(width: bw, height: 42), fontSize: 18)
        ok.position = CGPoint(x: bw / 2 + 8, y: -52)
        ok.action = { [weak self] in
            self?.dismiss()
            self?.onConfirm?()
        }
        panel.addChild(ok)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }
}

// MARK: - Hint

final class HintOverlay: OverlayNode {
    init(screenSize: CGSize, insets: UIEdgeInsets, hint: String) {
        super.init(screenSize: screenSize, insets: insets)
        let size = CGSize(width: min(330, screenSize.width - 40), height: 250)
        let panel = PanelNode(size: size, title: "Hint")
        content.addChild(panel)
        addCloseButton(to: panel)
        let bulb = SKSpriteNode(texture: UIArt.icon(.bulb, size: 40), size: CGSize(width: 40, height: 40))
        bulb.position = CGPoint(x: 0, y: 34)
        let glow = SKSpriteNode(texture: UIArt.glow(), size: CGSize(width: 120, height: 120))
        glow.color = Palette.lamp
        glow.colorBlendFactor = 1
        glow.blendMode = .add
        glow.alpha = 0.35
        glow.position = bulb.position
        panel.addChild(glow)
        panel.addChild(bulb)
        glow.run(.repeatForever(.sequence([.fadeAlpha(to: 0.15, duration: 1.1), .fadeAlpha(to: 0.4, duration: 1.1)])))
        let l = StyledLabel(hint, font: Fonts.italic, size: 18, color: Palette.cream, width: size.width - 50)
        l.position = CGPoint(x: 0, y: -40)
        panel.addChild(l)
        let used = GameSession.shared.progress.hintsUsed
        let u = StyledLabel("Hints used: \(used)", font: Fonts.body, size: 13, color: Palette.creamDim)
        u.position = CGPoint(x: 0, y: panel.bottom + 18)
        panel.addChild(u)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }
}

// MARK: - Level complete

final class CompletionOverlay: OverlayNode {
    var onContinue: (() -> Void)?
    var onReplay: (() -> Void)?

    init(screenSize: CGSize, insets: UIEdgeInsets) {
        super.init(screenSize: screenSize, insets: insets, dim: 0.45)
        dismissOnBackgroundTap = false
        let p = GameSession.shared.progress
        let size = CGSize(width: min(340, screenSize.width - 36), height: 400)
        let panel = PanelNode(size: size)
        content.addChild(panel)

        // Warm rays behind the stars.
        let rays = SKSpriteNode(texture: UIArt.glow(), size: CGSize(width: 340, height: 260))
        rays.color = Palette.lamp
        rays.colorBlendFactor = 1
        rays.blendMode = .add
        rays.alpha = 0.35
        rays.position = CGPoint(x: 0, y: 110)
        panel.addChild(rays)

        let stars = p.hintsUsed <= 1 ? 3 : (p.hintsUsed <= 4 ? 2 : 1)
        for i in 0..<3 {
            let big = i == 1
            let s = SKSpriteNode(texture: UIArt.star(big ? 60 : 48), size: CGSize(width: big ? 60 : 48, height: big ? 60 : 48))
            s.position = CGPoint(x: CGFloat(i - 1) * 58, y: big ? 128 : 116)
            s.zPosition = 2
            s.alpha = 0
            s.setScale(0.2)
            if i >= stars { s.colorBlendFactor = 0.85; s.color = UIColor(hex: 0x1A2240) }
            panel.addChild(s)
            s.run(.sequence([.wait(forDuration: 0.35 + Double(i) * 0.22),
                             .group([.fadeIn(withDuration: 0.2), .scale(to: 1.15, duration: 0.2)]),
                             .scale(to: 1, duration: 0.12)]))
            if i < stars {
                s.run(.sequence([.wait(forDuration: 0.35 + Double(i) * 0.22), .run { AudioManager.shared.play(.keypad, volume: 0.5) }]))
            }
        }
        for side in [-1, 1] as [CGFloat] {
            let l = SKSpriteNode(texture: UIArt.laurel(CGSize(width: 48, height: 116)), size: CGSize(width: 48, height: 116))
            l.position = CGPoint(x: side * (size.width / 2 - 30), y: 44)
            l.xScale = side < 0 ? 1 : -1
            panel.addChild(l)
        }
        let title = StyledLabel("LEVEL COMPLETE!", font: Fonts.title, size: min(23, (size.width - 110) / 10.5), color: Palette.cream, kern: 1).withShadow()
        title.position = CGPoint(x: 0, y: 52)
        panel.addChild(title)
        let sub = StyledLabel("Well Done!", font: Fonts.semiItalic, size: 21, color: Palette.gold)
        sub.position = CGPoint(x: 0, y: 18)
        panel.addChild(sub)
        let mins = Int(p.playTime) / 60, secs = Int(p.playTime) % 60
        let stats = StyledLabel("You escaped in \(mins)m \(String(format: "%02d", secs))s\nHints used: \(p.hintsUsed)",
                                font: Fonts.body, size: 15, color: Palette.creamDim, width: size.width - 80)
        stats.position = CGPoint(x: 0, y: -26)
        panel.addChild(stats)

        let cont = GameButton(title: "Continue", style: .gold, size: CGSize(width: 180, height: 46), fontSize: 20)
        cont.position = CGPoint(x: 0, y: -92)
        cont.action = { [weak self] in self?.onContinue?() }
        panel.addChild(cont)
        let replay = GameButton(title: "Replay", style: .outline, size: CGSize(width: 180, height: 42), fontSize: 17)
        replay.position = CGPoint(x: 0, y: -148)
        replay.action = { [weak self] in self?.onReplay?() }
        panel.addChild(replay)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func didPresent() {
        // Tiny golden sparkles drifting up.
        let e = Particles.sparkles(width: min(340, screenSize.width - 36))
        e.position = CGPoint(x: 0, y: -40)
        e.zPosition = 5
        content.addChild(e)
    }
}
