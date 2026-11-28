import SpriteKit

/// What an inspection view can ask of the game scene.
protocol InspectionHost: AnyObject {
    func inventoryChanged(highlight: ItemID?)
    func roomStateChanged(animated: Bool)
    func doorCodeAccepted()
    func showToast(_ text: String)
    /// Inventory slot position in camera (screen) space, used for pickup animations.
    func inventoryTarget(for item: ItemID) -> CGPoint
}

/// Base close-up view: dark backdrop, gold-framed panel, enlarged object, short caption.
class InspectionOverlay: OverlayNode {
    weak var host: InspectionHost?
    let panel: PanelNode
    let caption: StyledLabel
    /// Area available for the object art, in panel coordinates.
    let artArea: CGRect

    init(screenSize: CGSize, insets: UIEdgeInsets, title: String, caption text: String, host: InspectionHost?, captionSpace: CGFloat = 92) {
        self.host = host
        let w = min(380, screenSize.width - 28)
        let h = min(620, screenSize.height - insets.top - insets.bottom - 40)
        panel = PanelNode(size: CGSize(width: w, height: h), title: title)
        caption = StyledLabel(text, font: Fonts.italic, size: 17, color: Palette.cream, width: w - 48, lineGap: 2)
        artArea = CGRect(x: -w / 2 + 18, y: -h / 2 + captionSpace, width: w - 36, height: h - captionSpace - 72)
        super.init(screenSize: screenSize, insets: insets)
        content.addChild(panel)
        addCloseButton(to: panel)
        caption.position = CGPoint(x: 0, y: -h / 2 + captionSpace / 2 + 4)
        caption.zPosition = 5
        panel.addChild(caption)
        AudioManager.shared.play(.interact, volume: 0.7)
        HapticManager.tapLight()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    func setCaption(_ s: String) {
        caption.removeAllActions()
        caption.run(.sequence([.fadeAlpha(to: 0, duration: 0.12), .run { [weak self] in self?.caption.update(s) }, .fadeIn(withDuration: 0.2)]))
        if UIAccessibility.isVoiceOverRunning { UIAccessibility.post(notification: .announcement, argument: s) }
    }

    /// Size that fits `aspect` (w/h) inside the art area, scaled by `fill`.
    func fit(aspect: CGFloat, fill: CGFloat = 1) -> CGSize {
        var w = artArea.width * fill
        var h = w / aspect
        if h > artArea.height * fill { h = artArea.height * fill; w = h * aspect }
        return CGSize(width: w, height: h)
    }

    /// Soft warm light behind the object.
    func addBackGlow(at p: CGPoint, size: CGFloat, alpha: CGFloat = 0.28) {
        let g = SKSpriteNode(texture: UIArt.glow(), size: CGSize(width: size, height: size))
        g.color = Palette.lamp
        g.colorBlendFactor = 1
        g.blendMode = .add
        g.alpha = alpha
        g.position = p
        g.zPosition = 0.5
        panel.addChild(g)
    }

    /// Animates a picked-up item from its spot in the panel down to the inventory.
    func flyToInventory(_ node: SKNode, item: ItemID, completion: @escaping () -> Void) {
        guard let parent = node.parent else { completion(); return }
        let start = parent.convert(node.position, to: self)
        node.removeFromParent()
        node.position = start
        node.zPosition = 100
        addChild(node)
        let burst = Particles.burst()
        burst.position = start
        burst.zPosition = 99
        addChild(burst)
        let target = host?.inventoryTarget(for: item) ?? CGPoint(x: 0, y: -screenSize.height / 2 + 80)
        let lift = SKAction.group([.scale(by: 1.25, duration: 0.25).eased(.easeOut), .moveBy(x: 0, y: 24, duration: 0.25).eased(.easeOut),
                                   .rotate(byAngle: 0.25, duration: 0.25)])
        let fly = SKAction.group([.move(to: target, duration: 0.55).eased(.easeIn), .scale(to: 0.3, duration: 0.55), .fadeAlpha(to: 0.2, duration: 0.55)])
        node.run(.sequence([lift, .wait(forDuration: 0.12), fly, .removeFromParent(), .run(completion)]))
    }

    /// Small glints that hint at a tappable detail.
    func addSparkle(to node: SKNode, offset: CGPoint = .zero) {
        let s = SKSpriteNode(texture: UIArt.dot(), size: CGSize(width: 26, height: 26))
        s.color = Palette.goldLight
        s.colorBlendFactor = 1
        s.blendMode = .add
        s.position = offset
        s.zPosition = 3
        s.alpha = 0
        s.name = "sparkle"
        node.addChild(s)
        s.run(.repeatForever(.sequence([.wait(forDuration: 1.2), .group([.fadeAlpha(to: 0.9, duration: 0.3), .scale(to: 1.3, duration: 0.3)]),
                                        .group([.fadeAlpha(to: 0, duration: 0.5), .scale(to: 0.6, duration: 0.5)])])))
    }
}

/// Close-up of an inventory item.
final class ItemOverlay: InspectionOverlay {
    init(item: ItemID, screenSize: CGSize, insets: UIEdgeInsets, host: InspectionHost?) {
        super.init(screenSize: screenSize, insets: insets, title: item.title, caption: item.details, host: host)
        let size = ItemArt.largeSize(item, maxWidth: artArea.width - 30)
        addBackGlow(at: artArea.center, size: size.width * 1.8, alpha: 0.18)
        let n = SKSpriteNode(texture: ItemArt.large(item, size: size), size: size)
        n.position = artArea.center
        n.zPosition = 2
        panel.addChild(n)
        n.run(.repeatForever(.sequence([.moveBy(x: 0, y: 4, duration: 1.6).eased(), .moveBy(x: 0, y: -4, duration: 1.6).eased()])))
        AudioManager.shared.play(.paper, volume: 0.6)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }
}
