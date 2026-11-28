import SpriteKit
import CoreImage

final class MainMenuScene: BaseScene {
    private var overlay: OverlayNode?
    private var playButton: GameButton!

    override init(size: CGSize, insets: UIEdgeInsets) {
        super.init(size: size, insets: insets)
        build()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func didMove(to view: SKView) {
        AudioManager.shared.ensureMusic()
    }

    private func build() {
        let W = size.width, H = size.height

        // The room itself, softly blurred and darkened behind the menu.
        let blur = SKEffectNode()
        blur.shouldRasterize = true
        blur.shouldEnableEffects = true
        blur.filter = CIFilter(name: "CIGaussianBlur", parameters: [kCIInputRadiusKey: 5.0])
        let room = RoomNode(texScale: SceneRouter.shared.roomTexScale())
        room.disableInteraction()
        room.apply(GameSession.shared.progress, animated: false)
        let roomScale = max(H / (RoomLayout.size.height * 0.92), W / (RoomLayout.size.width * 0.9))
        room.setScale(roomScale)
        room.position = CGPoint(x: -RoomLayout.size.width / 2 * roomScale, y: -RoomLayout.size.height * 0.52 * roomScale)
        blur.addChild(room)
        blur.zPosition = -10
        addChild(blur)
        let shade = SKSpriteNode(color: UIColor(hex: 0x070B17), size: CGSize(width: W, height: H))
        shade.alpha = 0.62
        shade.zPosition = -5
        addChild(shade)
        let vig = SKSpriteNode(texture: UIArt.vignette(CGSize(width: 200, height: 400)), size: CGSize(width: W * 1.1, height: H * 1.1))
        vig.zPosition = -4
        addChild(vig)
        let dust = Particles.dust(area: CGSize(width: W, height: H), density: 1.5)
        dust.particleScale = 0.18
        dust.zPosition = -3
        addChild(dust)

        // Vertical stack: emblem, title, divider, subtitle, buttons.
        let avail = H - insets.top - insets.bottom
        let k = min(1, avail / 760)
        let emblemSize = 150 * k
        let stack = SKNode()
        stack.zPosition = 50
        addChild(stack)

        let glow = SKSpriteNode(texture: UIArt.glow(), size: CGSize(width: emblemSize * 2.6, height: emblemSize * 2.6))
        glow.color = Palette.lamp
        glow.colorBlendFactor = 1
        glow.blendMode = .add
        glow.alpha = 0.3
        stack.addChild(glow)
        glow.run(.repeatForever(.sequence([.fadeAlpha(to: 0.18, duration: 2.2).eased(), .fadeAlpha(to: 0.34, duration: 2.2).eased()])))
        let emblemTex = TextureFactory.make("menu.emblem", size: CGSize(width: emblemSize, height: emblemSize)) { c, r in
            c.translateBy(x: 0, y: r.height)
            c.scaleBy(x: 1, y: -1)
            EmblemArt.draw(c, size: r.width, framed: true)
        }
        let emblem = SKSpriteNode(texture: emblemTex, size: CGSize(width: emblemSize, height: emblemSize))
        emblem.isAccessibilityElement = true
        emblem.accessibilityLabel = "A door, slightly open, with warm light behind it."
        stack.addChild(emblem)

        var y = -emblemSize / 2 - 30 * k
        let oneTex = UIArt.goldText("ONE", font: Fonts.title, size: 50 * k, kern: 6)
        let one = SKSpriteNode(texture: oneTex, size: oneTex.size())
        one.position = CGPoint(x: 0, y: y)
        stack.addChild(one)
        y -= 54 * k
        let roomTex = UIArt.goldText("ROOM", font: Fonts.title, size: 66 * k, kern: 5)
        let roomTitle = SKSpriteNode(texture: roomTex, size: roomTex.size())
        roomTitle.position = CGPoint(x: 0, y: y)
        roomTitle.isAccessibilityElement = true
        roomTitle.accessibilityLabel = "One Room"
        stack.addChild(roomTitle)
        y -= 48 * k
        let div = SKSpriteNode(texture: UIArt.divider(width: 240, keyhole: true), size: CGSize(width: 240, height: 30))
        div.position = CGPoint(x: 0, y: y)
        stack.addChild(div)
        y -= 34 * k
        let sub = StyledLabel("Some doors are locked for a reason.", font: Fonts.italic, size: 18 * max(0.9, k), color: Palette.cream).withShadow()
        sub.position = CGPoint(x: 0, y: y)
        stack.addChild(sub)
        y -= 66 * k

        let p = GameSession.shared.progress
        let btnSize = CGSize(width: min(250, W - 80), height: 52 * max(0.9, k))
        playButton = GameButton(title: p.started && !p.completed ? "CONTINUE" : "PLAY", style: .outline, size: btnSize, fontSize: 22)
        playButton.action = { SceneRouter.shared.startGame() }
        let how = GameButton(title: "HOW TO PLAY", style: .outline, size: btnSize, fontSize: 20)
        how.action = { [weak self] in self?.showHowToPlay() }
        let settings = GameButton(title: "SETTINGS", style: .outline, size: btnSize, fontSize: 20)
        settings.action = { [weak self] in self?.showSettings() }
        for b in [playButton!, how, settings] {
            b.position = CGPoint(x: 0, y: y)
            stack.addChild(b)
            y -= btnSize.height + 18 * k
        }

        // Centre the stack vertically in the safe area.
        let frame = stack.calculateAccumulatedFrame()
        let safeMid = (insets.bottom - insets.top) / 2
        stack.position = CGPoint(x: 0, y: safeMid - frame.midY + 10)

        // Gentle entrance.
        stack.alpha = 0
        stack.run(.sequence([.wait(forDuration: 0.15), .fadeIn(withDuration: 0.8)]))

        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let v = StyledLabel("v\(version)", font: Fonts.body, size: 11, color: Palette.creamDim.a(0.5))
        v.position = CGPoint(x: 0, y: -H / 2 + max(insets.bottom, 10) + 8)
        addChild(v)
    }

    private func present(_ o: OverlayNode) {
        guard overlay == nil || overlay?.parent == nil else { return }
        o.zPosition = Z.overlay
        o.onDismiss = { [weak self] in self?.overlay = nil }
        o.present(in: self)
        overlay = o
    }

    private func showHowToPlay() {
        present(HowToPlayOverlay(screenSize: size, insets: insets))
    }

    private func showSettings() {
        let s = SettingsOverlay(screenSize: size, insets: insets, inGame: false)
        s.onReset = { [weak self] in self?.playButton.setTitle("PLAY") }
        present(s)
    }
}
