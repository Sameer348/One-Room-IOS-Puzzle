import SpriteKit

/// Custom SpriteKit button with normal / pressed / disabled states.
final class GameButton: SKSpriteNode {
    var action: (() -> Void)?
    var isEnabled = true {
        didSet {
            alpha = isEnabled ? 1 : 0.42
        }
    }

    private let normalTex: SKTexture
    private let pressedTex: SKTexture
    private var label: StyledLabel?
    private var iconNode: SKSpriteNode?
    private var pressed = false
    private var lastFire = Date.distantPast
    /// Minimum time between two activations of this button.
    var debounce: TimeInterval = 0.3

    init(title: String?, icon: IconKind? = nil, style: ButtonStyle, size: CGSize, fontSize: CGFloat? = nil, accessibility: String? = nil) {
        normalTex = UIArt.button(size, style: style, pressed: false)
        pressedTex = UIArt.button(size, style: style, pressed: true)
        let full = CGSize(width: size.width + 12, height: size.height + 12)
        super.init(texture: normalTex, color: .clear, size: full)
        isUserInteractionEnabled = true

        if let icon = icon {
            let s = min(size.width, size.height) * (title == nil ? 0.56 : 0.42)
            let n = SKSpriteNode(texture: UIArt.icon(icon, size: s), size: CGSize(width: s, height: s))
            if title != nil { n.position = CGPoint(x: -size.width / 2 + s * 0.9, y: 0) }
            n.zPosition = 1
            addChild(n)
            iconNode = n
        }
        if let t = title {
            let fs = fontSize ?? min(22, size.height * 0.4)
            let l = StyledLabel(t, font: Fonts.title, size: fs, color: UIArt.textColor(for: style), kern: style == .outline ? 1.6 : 0.6)
            if style != .gold { l.withShadow(offset: 1.2, alpha: 0.6) }
            l.position = CGPoint(x: icon == nil ? 0 : s(size) * 0.3, y: 1)
            l.zPosition = 1
            addChild(l)
            label = l
        }
        isAccessibilityElement = true
        accessibilityLabel = accessibility ?? title
        accessibilityTraits = .button
    }

    private func s(_ size: CGSize) -> CGFloat { min(size.width, size.height) }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    func setTitle(_ t: String) {
        label?.update(t)
        accessibilityLabel = t
    }

    private func setPressed(_ p: Bool) {
        guard p != pressed else { return }
        pressed = p
        texture = p ? pressedTex : normalTex
        removeAction(forKey: "press")
        run(.scale(to: p ? 0.95 : 1, duration: 0.08), withKey: "press")
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled else { return }
        setPressed(true)
        HapticManager.tapLight()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled, let t = touches.first, let parent = parent else { return }
        setPressed(contains(t.location(in: parent)))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled, let t = touches.first, let parent = parent else { setPressed(false); return }
        let inside = contains(t.location(in: parent))
        let wasPressed = pressed
        setPressed(false)
        guard inside, wasPressed else { return }
        // Guard against double taps firing twice during transitions.
        let now = Date()
        guard now.timeIntervalSince(lastFire) > debounce else { return }
        lastFire = now
        AudioManager.shared.play(.click, volume: 0.8)
        action?()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { setPressed(false) }
}

/// Toggle switch with ON/OFF text so state never relies on colour alone.
final class ToggleNode: SKSpriteNode {
    var onChange: ((Bool) -> Void)?
    private(set) var isOn: Bool
    private let stateLabel: StyledLabel

    init(isOn: Bool) {
        self.isOn = isOn
        stateLabel = StyledLabel(isOn ? "On" : "Off", font: Fonts.body, size: 14, color: Palette.creamDim)
        super.init(texture: UIArt.toggle(on: isOn), color: .clear, size: CGSize(width: 58, height: 34))
        isUserInteractionEnabled = true
        stateLabel.horizontalAlignmentMode = .right
        stateLabel.position = CGPoint(x: -36, y: 0)
        addChild(stateLabel)
        isAccessibilityElement = true
        accessibilityTraits = .button
        refresh()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func refresh() {
        texture = UIArt.toggle(on: isOn)
        stateLabel.update(isOn ? "On" : "Off")
        accessibilityValue = isOn ? "On" : "Off"
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let parent = parent, contains(t.location(in: parent)) else { return }
        isOn.toggle()
        refresh()
        run(.sequence([.scale(to: 0.94, duration: 0.06), .scale(to: 1, duration: 0.08)]))
        AudioManager.shared.play(.click, volume: 0.7)
        HapticManager.tapLight()
        onChange?(isOn)
    }
}
