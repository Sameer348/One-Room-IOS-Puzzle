import SpriteKit

enum RoomObjectID: String {
    case lamp, painting, bookshelf, drawer, box, door, keypad, desk, clock, rug, plant, shelfPlant, sconce, pencils
}

/// A tappable piece of the room. The scene does the hit-testing (so decorative light layers
/// drawn on top never swallow taps); the object provides its hit area, feedback and accessibility.
class InteractiveObject: SKSpriteNode {
    let objectID: RoomObjectID
    /// Optional tighter hit area in the node's own coordinate space.
    var hitRect: CGRect?

    init(id: RoomObjectID, texture: SKTexture?, size: CGSize, label: String, hint: String) {
        objectID = id
        super.init(texture: texture, color: .clear, size: size)
        isUserInteractionEnabled = false
        isAccessibilityElement = true
        accessibilityLabel = label
        accessibilityHint = hint
        accessibilityTraits = .button
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    var isTappable = true

    /// `p` is in this node's parent's coordinate space.
    func hit(_ p: CGPoint) -> Bool {
        guard isTappable, !isHidden, let parent = parent else { return false }
        let local = convert(p, from: parent)
        if let r = hitRect { return r.contains(local) }
        return CGRect(x: -size.width * anchorPoint.x, y: -size.height * anchorPoint.y, width: size.width, height: size.height).contains(local)
    }

    func pressFeedback(_ down: Bool) {
        removeAction(forKey: "press")
        run(down ? .colorize(with: .white, colorBlendFactor: 0.14, duration: 0.06) : .colorize(withColorBlendFactor: 0, duration: 0.15), withKey: "press")
    }
}

/// Inventory item artwork (icons and close-ups).
enum ItemArt {
    static func icon(_ item: ItemID, size: CGFloat) -> SKTexture {
        TextureFactory.make("item.icon.\(item.rawValue)", size: CGSize(width: size, height: size)) { c, r in
            switch item {
            case .ornateKey:
                c.saveGState()
                c.translateBy(x: r.midX, y: r.midY)
                c.rotate(by: -.pi / 4)
                ObjectArt.drawKey(c, CGRect(x: -r.width * 0.5, y: -r.height * 0.2, width: r.width, height: r.height * 0.4))
                c.restoreGState()
            case .clueNote:
                c.saveGState()
                c.translateBy(x: r.midX, y: r.midY)
                c.rotate(by: -0.12)
                ObjectArt.drawNote(c, CGRect(x: -r.width * 0.36, y: -r.height * 0.44, width: r.width * 0.72, height: r.height * 0.88), withText: false)
                c.restoreGState()
            case .symbolCard:
                c.saveGState()
                c.translateBy(x: r.midX, y: r.midY)
                c.rotate(by: -0.1)
                ObjectArt.drawCard(c, CGRect(x: -r.width * 0.48, y: -r.height * 0.24, width: r.width * 0.96, height: r.height * 0.48))
                c.restoreGState()
            }
        }
    }

    static func large(_ item: ItemID, size: CGSize) -> SKTexture {
        TextureFactory.make("item.large.\(item.rawValue)", size: size) { c, r in
            switch item {
            case .ornateKey: ObjectArt.drawKey(c, r.inset(min(r.width, r.height) * 0.06))
            case .clueNote: ObjectArt.drawNote(c, r.inset(6), withText: true)
            case .symbolCard: ObjectArt.drawCard(c, r.inset(6))
            }
        }
    }

    static func largeSize(_ item: ItemID, maxWidth: CGFloat) -> CGSize {
        switch item {
        case .ornateKey: return CGSize(width: min(260, maxWidth), height: min(260, maxWidth) * 0.38)
        case .clueNote: return CGSize(width: min(210, maxWidth), height: min(210, maxWidth) * 1.18)
        case .symbolCard: return CGSize(width: min(280, maxWidth), height: min(280, maxWidth) * 0.5)
        }
    }
}
