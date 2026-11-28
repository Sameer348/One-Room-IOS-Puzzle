import UIKit
import SpriteKit

// MARK: - Display

enum Display {
    /// Pixel density of the device screen. Set once by GameViewController.
    static var scale: CGFloat = 3
    /// Uniform interface scale (1 on iPhone, ~1.4 on iPad).
    static var uiScale: CGFloat = 1
}

// MARK: - Z layers

enum Z {
    static let room: CGFloat = 0
    static let lighting: CGFloat = 80
    static let hud: CGFloat = 100
    static let toast: CGFloat = 150
    static let overlay: CGFloat = 200
    static let dialog: CGFloat = 400
}

// MARK: - Palette & fonts (matched to the reference sheet)

enum Palette {
    static let navyDeep = UIColor(hex: 0x0A0F1E)
    static let navy = UIColor(hex: 0x141C33)
    static let navyPanel = UIColor(hex: 0x182140)
    static let navyLight = UIColor(hex: 0x2A3762)
    static let gold = UIColor(hex: 0xE3B866)
    static let goldLight = UIColor(hex: 0xFBE3A4)
    static let goldDark = UIColor(hex: 0x9A6B2C)
    static let goldDeep = UIColor(hex: 0x5E3E14)
    static let cream = UIColor(hex: 0xF4E7C9)
    static let creamDim = UIColor(hex: 0xC8B994)
    static let woodDeep = UIColor(hex: 0x2B160B)
    static let woodDark = UIColor(hex: 0x4A250F)
    static let wood = UIColor(hex: 0x6F3818)
    static let woodLight = UIColor(hex: 0x9C5726)
    static let lamp = UIColor(hex: 0xFFC567)
    static let lampHot = UIColor(hex: 0xFFF1C9)
    static let ink = UIColor(hex: 0x2A1C10)
    static let red = UIColor(hex: 0xC0392F)
    static let green = UIColor(hex: 0x5DBB5B)
}

enum Fonts {
    static let title = "Baskerville-SemiBold"
    static let bold = "Baskerville-Bold"
    static let body = "Baskerville"
    static let italic = "Baskerville-Italic"
    static let semiItalic = "Baskerville-SemiBoldItalic"

    static func font(_ name: String, _ size: CGFloat) -> UIFont {
        UIFont(name: name, size: size) ?? UIFont.systemFont(ofSize: size)
    }
}

// MARK: - Color helpers

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }

    func mix(_ other: UIColor, _ t: CGFloat) -> UIColor {
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        other.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return UIColor(red: r1 + (r2 - r1) * t, green: g1 + (g2 - g1) * t,
                       blue: b1 + (b2 - b1) * t, alpha: a1 + (a2 - a1) * t)
    }

    func lighter(_ t: CGFloat) -> UIColor { mix(UIColor(white: 1, alpha: cgColor.alpha), t) }
    func darker(_ t: CGFloat) -> UIColor { mix(UIColor(white: 0, alpha: cgColor.alpha), t) }
    func a(_ alpha: CGFloat) -> UIColor { withAlphaComponent(alpha) }
}

// MARK: - Geometry helpers

extension CGRect {
    var center: CGPoint { CGPoint(x: midX, y: midY) }
    func inset(_ d: CGFloat) -> CGRect { insetBy(dx: d, dy: d) }
    /// Point at fractional coordinates within the rect (y-down drawing space).
    func p(_ fx: CGFloat, _ fy: CGFloat) -> CGPoint { CGPoint(x: minX + fx * width, y: minY + fy * height) }
    func sub(_ fx0: CGFloat, _ fy0: CGFloat, _ fx1: CGFloat, _ fy1: CGFloat) -> CGRect {
        CGRect(x: minX + fx0 * width, y: minY + fy0 * height, width: (fx1 - fx0) * width, height: (fy1 - fy0) * height)
    }
}

func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
func - (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x - b.x, y: a.y - b.y) }
func * (a: CGPoint, s: CGFloat) -> CGPoint { CGPoint(x: a.x * s, y: a.y * s) }
func * (a: CGSize, s: CGFloat) -> CGSize { CGSize(width: a.width * s, height: a.height * s) }
func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint { CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t) }
func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat { a + (b - a) * t }

func rrPath(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
    let r = max(0, min(radius, rect.width / 2 - 0.01, rect.height / 2 - 0.01))
    return CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
}

func rectPath(_ rect: CGRect) -> CGPath { CGPath(rect: rect, transform: nil) }
func ellipsePath(_ rect: CGRect) -> CGPath { CGPath(ellipseIn: rect, transform: nil) }
func circlePath(_ c: CGPoint, _ r: CGFloat) -> CGPath { CGPath(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r), transform: nil) }
func polyPath(_ pts: [CGPoint], close: Bool = true) -> CGPath {
    let p = CGMutablePath()
    guard let first = pts.first else { return p }
    p.move(to: first)
    for q in pts.dropFirst() { p.addLine(to: q) }
    if close { p.closeSubpath() }
    return p
}

// MARK: - Deterministic random (art must be stable between launches)

struct SeededRandom {
    private var state: UInt64
    init(_ seed: UInt64) {
        state = seed ^ 0x9E37_79B9_7F4A_7C15
        _ = next()
    }
    mutating func next() -> CGFloat {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return CGFloat((state >> 33) % 1_000_000) / 1_000_000
    }
    mutating func range(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + next() * (b - a) }
    mutating func chance(_ p: CGFloat) -> Bool { next() < p }
    mutating func int(_ n: Int) -> Int { min(n - 1, Int(next() * CGFloat(n))) }
}

// MARK: - CGContext drawing helpers (all art is drawn in UIKit y-down space)

func makeGradient(_ colors: [UIColor], _ locations: [CGFloat]? = nil) -> CGGradient? {
    CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors.map { $0.cgColor } as CFArray, locations: locations)
}

extension CGContext {
    func fill(_ path: CGPath, _ color: UIColor, evenOdd: Bool = false) {
        saveGState()
        setFillColor(color.cgColor)
        addPath(path)
        fillPath(using: evenOdd ? .evenOdd : .winding)
        restoreGState()
    }

    func stroke(_ path: CGPath, _ color: UIColor, _ width: CGFloat, cap: CGLineCap = .round, join: CGLineJoin = .round) {
        saveGState()
        setStrokeColor(color.cgColor)
        setLineWidth(width)
        setLineCap(cap)
        setLineJoin(join)
        addPath(path)
        strokePath()
        restoreGState()
    }

    func drawLinear(_ colors: [UIColor], _ start: CGPoint, _ end: CGPoint, _ locations: [CGFloat]? = nil) {
        guard let g = makeGradient(colors, locations) else { return }
        drawLinearGradient(g, start: start, end: end, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    func linear(_ path: CGPath, _ colors: [UIColor], _ start: CGPoint, _ end: CGPoint, _ locations: [CGFloat]? = nil, evenOdd: Bool = false) {
        saveGState()
        addPath(path)
        clip(using: evenOdd ? .evenOdd : .winding)
        drawLinear(colors, start, end, locations)
        restoreGState()
    }

    /// Vertical gradient across the path's bounding box.
    func vgrad(_ path: CGPath, _ colors: [UIColor], _ locations: [CGFloat]? = nil) {
        let b = path.boundingBox
        linear(path, colors, CGPoint(x: b.midX, y: b.minY), CGPoint(x: b.midX, y: b.maxY), locations)
    }

    /// Horizontal gradient across the path's bounding box.
    func hgrad(_ path: CGPath, _ colors: [UIColor], _ locations: [CGFloat]? = nil) {
        let b = path.boundingBox
        linear(path, colors, CGPoint(x: b.minX, y: b.midY), CGPoint(x: b.maxX, y: b.midY), locations)
    }

    func radial(_ center: CGPoint, _ radius: CGFloat, _ colors: [UIColor], _ locations: [CGFloat]? = nil, clip path: CGPath? = nil) {
        guard let g = makeGradient(colors, locations) else { return }
        saveGState()
        if let path = path { addPath(path); clip() }
        drawRadialGradient(g, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
        restoreGState()
    }

    /// Radial gradient squashed vertically (useful for floor light pools).
    func ellipticalRadial(_ center: CGPoint, _ rx: CGFloat, _ ry: CGFloat, _ colors: [UIColor], _ locations: [CGFloat]? = nil) {
        guard rx > 0, ry > 0, let g = makeGradient(colors, locations) else { return }
        saveGState()
        translateBy(x: center.x, y: center.y)
        scaleBy(x: 1, y: ry / rx)
        drawRadialGradient(g, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: rx, options: [])
        restoreGState()
    }

    func shadowed(_ offset: CGSize, _ blur: CGFloat, _ color: UIColor, _ body: () -> Void) {
        saveGState()
        setShadow(offset: offset, blur: blur, color: color.cgColor)
        beginTransparencyLayer(auxiliaryInfo: nil)
        body()
        endTransparencyLayer()
        restoreGState()
    }

    func clipped(_ path: CGPath, evenOdd: Bool = false, _ body: () -> Void) {
        saveGState()
        addPath(path)
        clip(using: evenOdd ? .evenOdd : .winding)
        body()
        restoreGState()
    }
}

// MARK: - Texture factory

enum TextureFactory {
    private static var cache: [String: SKTexture] = [:]

    static func image(size: CGSize, scale: CGFloat = Display.scale, draw: (CGContext, CGRect) -> Void) -> UIImage {
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = max(0.25, scale)
        fmt.opaque = false
        fmt.preferredRange = .standard
        let safe = CGSize(width: max(1, size.width), height: max(1, size.height))
        return UIGraphicsImageRenderer(size: safe, format: fmt).image { c in
            draw(c.cgContext, CGRect(origin: .zero, size: safe))
        }
    }

    /// Renders (and caches) a texture. `key` must uniquely describe the drawing.
    static func make(_ key: String, size: CGSize, scale: CGFloat = Display.scale, draw: (CGContext, CGRect) -> Void) -> SKTexture {
        let k = "\(key)|\(Int(size.width * 10))x\(Int(size.height * 10))|\(Int(scale * 100))"
        if let t = cache[k] { return t }
        let t = SKTexture(image: image(size: size, scale: scale, draw: draw))
        t.filteringMode = .linear
        cache[k] = t
        return t
    }

    static func purge() { cache.removeAll() }
}

// MARK: - Styled label (attributed text with kerning)

final class StyledLabel: SKLabelNode {
    private var uiFont: UIFont
    private var textColor: UIColor
    private var kerning: CGFloat
    private var align: NSTextAlignment
    private var lineGap: CGFloat

    var string: String { didSet { rebuild() } }

    init(_ text: String, font: String = Fonts.body, size: CGFloat, color: UIColor = Palette.cream,
         kern: CGFloat = 0, width: CGFloat? = nil, align: NSTextAlignment = .center, lineGap: CGFloat = 3) {
        uiFont = Fonts.font(font, size)
        textColor = color
        kerning = kern
        self.align = align
        self.lineGap = lineGap
        string = text
        super.init()
        if let w = width {
            numberOfLines = 0
            preferredMaxLayoutWidth = w
            lineBreakMode = .byWordWrapping
        }
        verticalAlignmentMode = .center
        switch align {
        case .left: horizontalAlignmentMode = .left
        case .right: horizontalAlignmentMode = .right
        default: horizontalAlignmentMode = .center
        }
        rebuild()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    func setColor(_ c: UIColor) { textColor = c; rebuild() }

    private func rebuild() {
        let ps = NSMutableParagraphStyle()
        ps.alignment = align
        ps.lineSpacing = lineGap
        attributedText = NSAttributedString(string: string, attributes: [
            .font: uiFont, .foregroundColor: textColor, .kern: kerning, .paragraphStyle: ps,
        ])
    }

    /// Adds a soft dark drop shadow copy behind the label.
    @discardableResult
    func withShadow(offset: CGFloat = 1.5, alpha: CGFloat = 0.65) -> StyledLabel {
        let s = StyledLabel(string, font: uiFont.fontName, size: uiFont.pointSize, color: UIColor.black.a(alpha),
                            kern: kerning, width: numberOfLines == 0 ? preferredMaxLayoutWidth : nil, align: align, lineGap: lineGap)
        s.position = CGPoint(x: 0, y: -offset)
        s.zPosition = -0.5
        s.name = "shadow"
        addChild(s)
        return self
    }

    func update(_ text: String) {
        string = text
        (childNode(withName: "shadow") as? StyledLabel)?.string = text
    }
}

// MARK: - Touch sprite (basic tappable sprite)

class TouchSprite: SKSpriteNode {
    var onTap: (() -> Void)?
    var onDown: (() -> Void)?

    override init(texture: SKTexture?, color: UIColor, size: CGSize) {
        super.init(texture: texture, color: color, size: size)
        isUserInteractionEnabled = true
    }

    convenience init(size: CGSize, color: UIColor = .clear) {
        self.init(texture: nil, color: color, size: size)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { onDown?() }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let parent = parent else { return }
        if contains(t.location(in: parent)) { onTap?() }
    }
}

// MARK: - Small SKAction helpers

extension SKAction {
    static func shake(amount: CGFloat = 8, count: Int = 4, duration: TimeInterval = 0.32) -> SKAction {
        let d = duration / Double(count * 2)
        var seq: [SKAction] = []
        for i in 0..<count {
            let a = amount * CGFloat(count - i) / CGFloat(count)
            seq.append(.moveBy(x: a, y: 0, duration: d))
            seq.append(.moveBy(x: -a, y: 0, duration: d))
        }
        return .sequence(seq)
    }

    static func pulse(scale: CGFloat = 1.06, duration: TimeInterval = 0.9) -> SKAction {
        let up = SKAction.scale(to: scale, duration: duration / 2)
        up.timingMode = .easeInEaseOut
        let down = SKAction.scale(to: 1, duration: duration / 2)
        down.timingMode = .easeInEaseOut
        return .repeatForever(.sequence([up, down]))
    }

    func eased(_ mode: SKActionTimingMode = .easeInEaseOut) -> SKAction {
        timingMode = mode
        return self
    }
}
