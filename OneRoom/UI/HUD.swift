import SpriteKit

/// Inventory strip at the bottom of the game screen (dark navy panel, gold-bordered slots).
final class InventoryPanel: SKNode {
    static let height: CGFloat = 96
    static let slotCount = 4

    var onSelect: ((ItemID) -> Void)?
    var onInspect: ((ItemID) -> Void)?
    private(set) var selected: ItemID?

    private var slots: [TouchSprite] = []
    private var icons: [SKSpriteNode?] = []
    private var items: [ItemID] = []
    private let slotSize: CGFloat
    private let bg = SKSpriteNode()

    init(width: CGFloat) {
        let w = width
        slotSize = min(60, (w - 60) / CGFloat(InventoryPanel.slotCount) - 8)
        super.init()
        let contentH = InventoryPanel.height - 8
        bg.texture = UIArt.panel(CGSize(width: w, height: contentH), radius: 14)
        bg.size = CGSize(width: w + UIArt.panelPad * 2, height: contentH + UIArt.panelPad * 2)
        addChild(bg)
        let title = StyledLabel("INVENTORY", font: Fonts.title, size: 13, color: Palette.gold, kern: 2)
        title.horizontalAlignmentMode = .left
        title.position = CGPoint(x: -w / 2 + 16, y: contentH / 2 - 13)
        title.zPosition = 1
        addChild(title)
        let spacing = slotSize + 12
        let startX = -spacing * CGFloat(InventoryPanel.slotCount - 1) / 2
        for i in 0..<InventoryPanel.slotCount {
            let s = TouchSprite(texture: UIArt.slot(CGSize(width: slotSize, height: slotSize), selected: false), color: .clear,
                                size: CGSize(width: slotSize, height: slotSize))
            s.position = CGPoint(x: startX + CGFloat(i) * spacing, y: -9)
            s.zPosition = 1
            s.onTap = { [weak self] in self?.tapSlot(i) }
            s.isAccessibilityElement = true
            s.accessibilityLabel = "Empty inventory slot"
            addChild(s)
            slots.append(s)
            icons.append(nil)
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    func refresh(_ newItems: [ItemID], highlight newItem: ItemID? = nil) {
        items = Array(newItems.prefix(InventoryPanel.slotCount))
        if let s = selected, !items.contains(s) { selected = nil }
        for i in 0..<slots.count {
            icons[i]?.removeFromParent()
            icons[i] = nil
            let slot = slots[i]
            if i < items.count {
                let item = items[i]
                let n = SKSpriteNode(texture: ItemArt.icon(item, size: slotSize * 0.78), size: CGSize(width: slotSize * 0.78, height: slotSize * 0.78))
                n.zPosition = 1
                slot.addChild(n)
                icons[i] = n
                slot.accessibilityLabel = item.title
                slot.accessibilityHint = "Tap to select. Tap again to inspect."
                if item == newItem {
                    n.setScale(0.2)
                    n.run(.sequence([.scale(to: 1.25, duration: 0.22).eased(.easeOut), .scale(to: 1, duration: 0.15)]))
                    let g = Particles.burst(count: 16, speed: 50)
                    g.zPosition = 3
                    slot.addChild(g)
                }
            } else {
                slot.accessibilityLabel = "Empty inventory slot"
                slot.accessibilityHint = nil
            }
            slot.texture = UIArt.slot(CGSize(width: slotSize, height: slotSize), selected: i < items.count && items[i] == selected)
        }
    }

    func clearSelection() {
        selected = nil
        refresh(items)
    }

    private func tapSlot(_ i: Int) {
        guard i < items.count else { return }
        let item = items[i]
        HapticManager.tapLight()
        AudioManager.shared.play(.click, volume: 0.6)
        if selected == item {
            onInspect?(item)
        } else {
            selected = item
            refresh(items)
            onSelect?(item)
        }
    }

    func slotPosition(_ item: ItemID) -> CGPoint? {
        guard let i = items.firstIndex(of: item) else { return slots.last.map { $0.position } }
        return slots[i].position
    }

    var nextFreeSlotPosition: CGPoint {
        let i = min(items.count, slots.count - 1)
        return slots[i].position
    }
}

/// Top bar (back / hint / settings) + inventory, laid out within the safe area.
final class HUDNode: SKNode {
    let back = GameButton(title: nil, icon: .back, style: .icon, size: CGSize(width: 48, height: 48), accessibility: "Main menu")
    let hint = GameButton(title: nil, icon: .bulb, style: .icon, size: CGSize(width: 48, height: 48), accessibility: "Hint")
    let settings = GameButton(title: nil, icon: .gear, style: .icon, size: CGSize(width: 48, height: 48), accessibility: "Settings")
    private(set) var inventory: InventoryPanel!
    let toast: ToastNode

    init(screenSize: CGSize, insets: UIEdgeInsets) {
        let w = min(screenSize.width - 20, 420)
        toast = ToastNode(width: min(screenSize.width - 40, 380))
        super.init()
        inventory = InventoryPanel(width: w)
        hint.accessibilityHint = "Shows a hint for the next step."
        [back, hint, settings].forEach { addChild($0) }
        addChild(inventory)
        toast.zPosition = Z.toast - Z.hud
        addChild(toast)
        layout(screenSize: screenSize, insets: insets)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    static let topBarHeight: CGFloat = 64

    func layout(screenSize: CGSize, insets: UIEdgeInsets) {
        let W = screenSize.width, H = screenSize.height
        let topY = H / 2 - max(insets.top, 12) - 30
        back.position = CGPoint(x: -W / 2 + 40, y: topY)
        settings.position = CGPoint(x: W / 2 - 40, y: topY)
        hint.position = CGPoint(x: W / 2 - 100, y: topY)
        let invY = -H / 2 + max(insets.bottom, 10) + InventoryPanel.height / 2 + 2
        inventory.position = CGPoint(x: 0, y: invY)
        toast.position = CGPoint(x: 0, y: invY + InventoryPanel.height / 2 + 44)
    }

    func setVisible(_ v: Bool, animated: Bool = true) {
        let a: CGFloat = v ? 1 : 0
        for n in [back, hint, settings, inventory as SKNode] {
            if animated { n.run(.fadeAlpha(to: a, duration: 0.4)) } else { n.alpha = a }
        }
    }
}
