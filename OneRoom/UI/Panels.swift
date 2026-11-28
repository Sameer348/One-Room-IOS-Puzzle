import SpriteKit

/// A navy panel with a gold border and an optional ornamental title.
final class PanelNode: SKSpriteNode {
    let contentSize: CGSize

    init(size: CGSize, title: String? = nil) {
        contentSize = size
        let pad = UIArt.panelPad
        super.init(texture: UIArt.panel(size), color: .clear, size: CGSize(width: size.width + pad * 2, height: size.height + pad * 2))
        // Swallow taps so they do not fall through to the dimmer.
        isUserInteractionEnabled = true
        if let title = title {
            let t = StyledLabel(title.uppercased(), font: Fonts.title, size: 21, color: Palette.gold, kern: 2).withShadow()
            t.position = CGPoint(x: 0, y: size.height / 2 - 30)
            t.zPosition = 1
            addChild(t)
            let d = SKSpriteNode(texture: UIArt.divider(width: min(220, size.width - 40)), size: CGSize(width: min(220, size.width - 40), height: 14))
            d.position = CGPoint(x: 0, y: size.height / 2 - 52)
            d.zPosition = 1
            addChild(d)
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    var top: CGFloat { contentSize.height / 2 }
    var bottom: CGFloat { -contentSize.height / 2 }
}

/// Full-screen modal layer: dims everything below and hosts a panel.
class OverlayNode: SKNode {
    let screenSize: CGSize
    let insets: UIEdgeInsets
    let dimmer: TouchSprite
    let content = SKNode()
    var dismissOnBackgroundTap = true
    var onDismiss: (() -> Void)?
    private(set) var isDismissing = false

    init(screenSize: CGSize, insets: UIEdgeInsets, dim: CGFloat = 0.72) {
        self.screenSize = screenSize
        self.insets = insets
        dimmer = TouchSprite(size: CGSize(width: screenSize.width * 1.5, height: screenSize.height * 1.5), color: UIColor(hex: 0x03050B))
        super.init()
        dimmer.alpha = dim
        addChild(dimmer)
        content.zPosition = 10
        addChild(content)
        dimmer.onTap = { [weak self] in
            guard let self = self, self.dismissOnBackgroundTap else { return }
            self.dismiss()
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    func present(in parent: SKNode) {
        parent.addChild(self)
        alpha = 0
        content.setScale(0.94)
        run(.fadeIn(withDuration: 0.2))
        content.run(.scale(to: 1, duration: 0.24).eased(.easeOut))
        didPresent()
    }

    func didPresent() {}

    func dismiss() {
        guard !isDismissing else { return }
        isDismissing = true
        // Stop intercepting touches immediately so the next tap reaches the scene.
        func disable(_ n: SKNode) { n.isUserInteractionEnabled = false; n.children.forEach(disable) }
        disable(self)
        content.run(.scale(to: 0.96, duration: 0.16))
        run(.sequence([.fadeOut(withDuration: 0.18), .removeFromParent()]))
        // Safety net: if actions are not running (e.g. the view was paused), still remove the overlay.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in self?.removeFromParent() }
        onDismiss?()
    }

    /// Small close button in the panel's top-right corner.
    func addCloseButton(to panel: PanelNode) {
        let b = GameButton(title: nil, icon: .close, style: .icon, size: CGSize(width: 40, height: 40), accessibility: "Close")
        b.setScale(0.9)
        b.position = CGPoint(x: panel.contentSize.width / 2 - 14, y: panel.contentSize.height / 2 - 14)
        b.zPosition = 5
        b.action = { [weak self] in self?.dismiss() }
        panel.addChild(b)
    }

    /// Largest panel size that fits the safe area.
    func panelSize(maxWidth: CGFloat = 380, maxHeight: CGFloat = 620) -> CGSize {
        let w = min(maxWidth, screenSize.width - 36)
        let h = min(maxHeight, screenSize.height - insets.top - insets.bottom - 60)
        return CGSize(width: w, height: h)
    }
}

/// Short caption that fades in above the inventory and disappears on its own.
final class ToastNode: SKNode {
    private let bg: SKSpriteNode
    private let label: StyledLabel
    private let width: CGFloat

    init(width: CGFloat) {
        self.width = width
        label = StyledLabel("", font: Fonts.italic, size: 16, color: Palette.cream, width: width - 40, lineGap: 2)
        bg = SKSpriteNode(color: .clear, size: CGSize(width: width, height: 54))
        super.init()
        addChild(bg)
        label.zPosition = 1
        addChild(label)
        alpha = 0
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    func show(_ text: String, duration: TimeInterval = 3.2) {
        label.update(text)
        let h = max(50, label.frame.height + 26)
        bg.texture = UIArt.panel(CGSize(width: width, height: h), radius: 14)
        bg.size = CGSize(width: width + UIArt.panelPad * 2, height: h + UIArt.panelPad * 2)
        removeAllActions()
        let readTime = max(duration, Double(text.count) * 0.055)
        run(.sequence([.fadeIn(withDuration: 0.2), .wait(forDuration: readTime), .fadeOut(withDuration: 0.4)]))
        if UIAccessibility.isVoiceOverRunning {
            UIAccessibility.post(notification: .announcement, argument: text)
        }
    }

    func hide() {
        removeAllActions()
        run(.fadeOut(withDuration: 0.15))
    }
}
