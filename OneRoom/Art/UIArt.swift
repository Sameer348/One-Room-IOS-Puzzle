import UIKit
import SpriteKit

enum ButtonStyle: String {
    case outline, gold, red, brown, icon
}

enum IconKind: String, CaseIterable {
    case back, bag, bulb, gear, close, magnifier, puzzle, box, key, door, speaker, music, phone, note, eye, home
}

/// Custom UI art in the reference's style: navy panels, thin gold borders, warm gold buttons.
enum UIArt {
    // MARK: Panels

    static let panelPad: CGFloat = 16

    static func panel(_ size: CGSize, radius: CGFloat = 18) -> SKTexture {
        let pad = panelPad
        let full = CGSize(width: size.width + pad * 2, height: size.height + pad * 2)
        return TextureFactory.make("ui.panel.\(radius)", size: full) { c, r in
            let rect = r.inset(pad)
            let path = rrPath(rect, radius)
            c.shadowed(CGSize(width: 0, height: 6), 14, UIColor.black.a(0.75)) { c.fill(path, Palette.navy) }
            c.vgrad(path, [UIColor(hex: 0x1F2A4E), UIColor(hex: 0x161E3A), UIColor(hex: 0x0F1529)])
            c.radial(CGPoint(x: rect.midX, y: rect.minY), rect.width * 0.75, [UIColor(hex: 0x34467E).a(0.35), UIColor.clear], clip: path)
            // Fine diagonal texture.
            c.clipped(path) {
                var x = rect.minX - rect.height
                while x < rect.maxX {
                    c.stroke(polyPath([CGPoint(x: x, y: rect.maxY), CGPoint(x: x + rect.height, y: rect.minY)], close: false), UIColor.white.a(0.012), 1)
                    x += 6
                }
            }
            goldBorder(c, path, width: 2.2)
            c.stroke(rrPath(rect.inset(6), max(4, radius - 5)), Palette.goldDark.a(0.55), 0.8)
            for p in [rect.p(0, 0), rect.p(1, 0), rect.p(0, 1), rect.p(1, 1)] {
                let q = CGPoint(x: p.x == rect.minX ? p.x + 6 : p.x - 6, y: p.y == rect.minY ? p.y + 6 : p.y - 6)
                c.fill(polyPath([CGPoint(x: q.x, y: q.y - 3.5), CGPoint(x: q.x + 3.5, y: q.y), CGPoint(x: q.x, y: q.y + 3.5), CGPoint(x: q.x - 3.5, y: q.y)]), Palette.gold)
            }
        }
    }

    static func goldBorder(_ c: CGContext, _ path: CGPath, width: CGFloat) {
        let stroke = path.copy(strokingWithWidth: width, lineCap: .round, lineJoin: .round, miterLimit: 10)
        let b = path.boundingBox
        c.linear(stroke, [Palette.goldLight, Palette.gold, Palette.goldDark, Palette.gold, Palette.goldLight],
                 CGPoint(x: b.minX, y: b.minY), CGPoint(x: b.maxX, y: b.maxY))
    }

    /// Ornamental divider: fading gold lines with a diamond (or keyhole) in the middle.
    static func divider(width: CGFloat, keyhole: Bool = false) -> SKTexture {
        let h: CGFloat = keyhole ? 30 : 14
        return TextureFactory.make("ui.divider.\(keyhole)", size: CGSize(width: width, height: h)) { c, r in
            let mid = r.center
            let gap: CGFloat = keyhole ? 16 : 9
            c.linear(rectPath(CGRect(x: 0, y: mid.y - 0.6, width: mid.x - gap, height: 1.2)), [Palette.gold.a(0), Palette.gold], CGPoint(x: 0, y: 0), CGPoint(x: mid.x - gap, y: 0))
            c.linear(rectPath(CGRect(x: mid.x + gap, y: mid.y - 0.6, width: mid.x - gap, height: 1.2)), [Palette.gold, Palette.gold.a(0)], CGPoint(x: mid.x + gap, y: 0), CGPoint(x: r.maxX, y: 0))
            for s in [-1, 1] as [CGFloat] {
                let x = mid.x + s * (gap + 14)
                c.fill(polyPath([CGPoint(x: x, y: mid.y - 3), CGPoint(x: x + 4, y: mid.y), CGPoint(x: x, y: mid.y + 3), CGPoint(x: x - 4, y: mid.y)]), Palette.gold)
            }
            if keyhole {
                let kr = CGRect(x: mid.x - 7, y: mid.y - 12, width: 14, height: 24)
                c.saveGState()
                c.setShadow(offset: .zero, blur: 6, color: Palette.lamp.cgColor)
                Brass.keyhole(c, kr, color: Palette.gold)
                c.restoreGState()
            } else {
                c.fill(polyPath([CGPoint(x: mid.x, y: mid.y - 5), CGPoint(x: mid.x + 5, y: mid.y), CGPoint(x: mid.x, y: mid.y + 5), CGPoint(x: mid.x - 5, y: mid.y)]), Palette.goldLight)
            }
        }
    }

    // MARK: Buttons

    static func button(_ size: CGSize, style: ButtonStyle, pressed: Bool) -> SKTexture {
        let pad: CGFloat = 6
        let full = CGSize(width: size.width + pad * 2, height: size.height + pad * 2)
        return TextureFactory.make("ui.btn.\(style.rawValue).\(pressed)", size: full) { c, r in
            let rect = r.inset(pad)
            let radius = style == .icon ? 14 : rect.height * 0.42
            let path = rrPath(rect, radius)
            c.shadowed(CGSize(width: 0, height: pressed ? 1 : 3), pressed ? 3 : 6, UIColor.black.a(0.7)) { c.fill(path, Palette.navy) }
            switch style {
            case .outline, .icon:
                c.vgrad(path, pressed ? [UIColor(hex: 0x2C3A66), UIColor(hex: 0x1A2342)] : [UIColor(hex: 0x1F2A4C), UIColor(hex: 0x0F1529)])
                c.radial(CGPoint(x: rect.midX, y: rect.minY), rect.width * 0.6, [UIColor(hex: 0x3A4C88).a(pressed ? 0.5 : 0.3), UIColor.clear], clip: path)
                goldBorder(c, path, width: pressed ? 2.6 : 2)
                c.stroke(rrPath(rect.inset(4.5), max(3, radius - 4)), Palette.goldDark.a(0.5), 0.8)
            case .gold:
                c.vgrad(path, pressed ? [UIColor(hex: 0xE4B460), UIColor(hex: 0xC48D3C), UIColor(hex: 0x9A6A28)]
                                      : [UIColor(hex: 0xFBDB95), UIColor(hex: 0xE8B45A), UIColor(hex: 0xB47E30)])
                c.clipped(path) {
                    c.vgrad(rectPath(rect.sub(0, 0, 1, 0.45)), [UIColor.white.a(pressed ? 0.15 : 0.35), UIColor.white.a(0)])
                }
                c.stroke(path, UIColor(hex: 0x6A4416), 1.4)
                c.stroke(rrPath(rect.inset(2.5), max(3, radius - 2)), Palette.goldLight.a(0.6), 0.8)
            case .red:
                c.vgrad(path, pressed ? [UIColor(hex: 0xB43A30), UIColor(hex: 0x7C1A14)] : [UIColor(hex: 0xD8493D), UIColor(hex: 0xA32A21), UIColor(hex: 0x7C1A14)])
                c.clipped(path) { c.vgrad(rectPath(rect.sub(0, 0, 1, 0.45)), [UIColor.white.a(0.22), UIColor.white.a(0)]) }
                goldBorder(c, path, width: 1.6)
            case .brown:
                c.vgrad(path, pressed ? [UIColor(hex: 0x76594A), UIColor(hex: 0x4A3328)] : [UIColor(hex: 0x927160), UIColor(hex: 0x6A4E3F), UIColor(hex: 0x4E372B)])
                c.clipped(path) { c.vgrad(rectPath(rect.sub(0, 0, 1, 0.45)), [UIColor.white.a(0.18), UIColor.white.a(0)]) }
                goldBorder(c, path, width: 1.6)
            }
        }
    }

    static func textColor(for style: ButtonStyle) -> UIColor {
        switch style {
        case .gold: return UIColor(hex: 0x3A2410)
        case .outline, .icon: return Palette.cream
        case .red, .brown: return Palette.cream
        }
    }

    // MARK: Icons (gold line art)

    static func icon(_ kind: IconKind, size: CGFloat, color: UIColor = Palette.gold) -> SKTexture {
        let key = "ui.icon.\(kind.rawValue).\(color.hashValue)"
        return TextureFactory.make(key, size: CGSize(width: size, height: size)) { c, r in
            c.saveGState()
            c.setShadow(offset: CGSize(width: 0, height: 1), blur: 2, color: UIColor.black.a(0.6).cgColor)
            drawIcon(c, kind, r.inset(size * 0.08), color: color)
            c.restoreGState()
        }
    }

    static func drawIcon(_ c: CGContext, _ kind: IconKind, _ r: CGRect, color: UIColor) {
        let s = r.width
        let lw = s * 0.085
        let fillGrad: (CGPath) -> Void = { p in
            c.vgrad(p, [color.lighter(0.35), color, color.darker(0.3)])
        }
        switch kind {
        case .back:
            let p = CGMutablePath()
            p.addLines(between: [r.p(0.08, 0.5), r.p(0.45, 0.18), r.p(0.45, 0.36), r.p(0.92, 0.36), r.p(0.92, 0.64), r.p(0.45, 0.64), r.p(0.45, 0.82)])
            p.closeSubpath()
            fillGrad(p)
        case .bag:
            c.stroke(rrPath(r.sub(0.34, 0.1, 0.66, 0.36), s * 0.06), color, lw)
            let body = rrPath(r.sub(0.08, 0.28, 0.92, 0.88), s * 0.08)
            fillGrad(body)
            c.fill(rectPath(r.sub(0.08, 0.5, 0.92, 0.55)), UIColor.black.a(0.35))
            c.fill(rrPath(r.sub(0.42, 0.45, 0.58, 0.6), s * 0.03), color.lighter(0.4))
        case .bulb:
            let p = CGMutablePath()
            p.addEllipse(in: r.sub(0.24, 0.06, 0.76, 0.58))
            p.addRect(r.sub(0.36, 0.5, 0.64, 0.72))
            fillGrad(p)
            c.fill(rrPath(r.sub(0.37, 0.74, 0.63, 0.8), s * 0.02), color.darker(0.2))
            c.fill(rrPath(r.sub(0.4, 0.82, 0.6, 0.9), s * 0.03), color.darker(0.3))
            c.stroke(polyPath([r.p(0.42, 0.5), r.p(0.42, 0.36), r.p(0.58, 0.36), r.p(0.58, 0.5)], close: false), color.lighter(0.6).a(0.8), s * 0.03)
        case .gear:
            let p = CGMutablePath()
            let ctr = r.center
            for i in 0..<16 {
                let a = CGFloat(i) * .pi / 8
                let rad = i % 2 == 0 ? s * 0.46 : s * 0.36
                let a0 = a - .pi / 18, a1 = a + .pi / 18
                let p0 = CGPoint(x: ctr.x + cos(a0) * rad, y: ctr.y + sin(a0) * rad)
                let p1 = CGPoint(x: ctr.x + cos(a1) * rad, y: ctr.y + sin(a1) * rad)
                if i == 0 { p.move(to: p0) } else { p.addLine(to: p0) }
                p.addLine(to: p1)
            }
            p.closeSubpath()
            p.addEllipse(in: CGRect(x: ctr.x - s * 0.15, y: ctr.y - s * 0.15, width: s * 0.3, height: s * 0.3))
            c.saveGState()
            c.addPath(p)
            c.clip(using: .evenOdd)
            c.drawLinear([color.lighter(0.35), color, color.darker(0.3)], r.p(0.5, 0), r.p(0.5, 1))
            c.restoreGState()
        case .close:
            let p = CGMutablePath()
            p.move(to: r.p(0.22, 0.22)); p.addLine(to: r.p(0.78, 0.78))
            p.move(to: r.p(0.78, 0.22)); p.addLine(to: r.p(0.22, 0.78))
            c.stroke(p, color, s * 0.12)
        case .magnifier:
            c.stroke(circlePath(r.p(0.42, 0.42), s * 0.27), color, lw * 1.2)
            c.stroke(polyPath([r.p(0.62, 0.62), r.p(0.9, 0.9)], close: false), color, lw * 1.8)
            c.fill(circlePath(r.p(0.36, 0.34), s * 0.06), color.lighter(0.5).a(0.6))
        case .puzzle:
            let p = CGMutablePath()
            p.addRect(r.sub(0.14, 0.3, 0.74, 0.9))
            p.addEllipse(in: r.sub(0.33, 0.1, 0.55, 0.34))
            p.addEllipse(in: r.sub(0.68, 0.48, 0.92, 0.72))
            fillGrad(p)
        case .box:
            let lid = polyPath([r.p(0.06, 0.3), r.p(0.5, 0.1), r.p(0.94, 0.3), r.p(0.5, 0.48)])
            fillGrad(lid)
            let front = polyPath([r.p(0.1, 0.38), r.p(0.5, 0.56), r.p(0.5, 0.92), r.p(0.1, 0.74)])
            c.fill(front, color.darker(0.25))
            let side = polyPath([r.p(0.9, 0.38), r.p(0.5, 0.56), r.p(0.5, 0.92), r.p(0.9, 0.74)])
            c.fill(side, color.darker(0.05))
        case .key:
            c.saveGState()
            c.translateBy(x: r.midX, y: r.midY)
            c.rotate(by: -.pi / 4)
            c.translateBy(x: -r.midX, y: -r.midY)
            drawKeyGlyph(c, r, color: color)
            c.restoreGState()
        case .door:
            fillGrad(rrPath(r.sub(0.24, 0.06, 0.76, 0.94), s * 0.03))
            c.stroke(rectPath(r.sub(0.32, 0.14, 0.68, 0.46)), color.darker(0.4), s * 0.03)
            c.stroke(rectPath(r.sub(0.32, 0.54, 0.68, 0.86)), color.darker(0.4), s * 0.03)
            c.fill(circlePath(r.p(0.36, 0.5), s * 0.04), color.darker(0.5))
        case .speaker:
            fillGrad(polyPath([r.p(0.1, 0.38), r.p(0.3, 0.38), r.p(0.52, 0.16), r.p(0.52, 0.84), r.p(0.3, 0.62), r.p(0.1, 0.62)]))
            for (i, rad) in [0.18, 0.32].enumerated() {
                let p = CGMutablePath()
                p.addArc(center: r.p(0.52, 0.5), radius: s * CGFloat(rad), startAngle: -.pi / 4, endAngle: .pi / 4, clockwise: false)
                c.stroke(p, color.a(i == 0 ? 1 : 0.8), lw)
            }
        case .music:
            let p = CGMutablePath()
            p.addEllipse(in: r.sub(0.1, 0.66, 0.38, 0.88))
            p.addEllipse(in: r.sub(0.56, 0.58, 0.84, 0.8))
            p.addRect(r.sub(0.3, 0.16, 0.37, 0.78))
            p.addRect(r.sub(0.76, 0.08, 0.83, 0.7))
            p.addLines(between: [r.p(0.3, 0.16), r.p(0.83, 0.06), r.p(0.83, 0.2), r.p(0.3, 0.3)])
            p.closeSubpath()
            fillGrad(p)
        case .phone:
            c.stroke(rrPath(r.sub(0.32, 0.1, 0.68, 0.9), s * 0.08), color, lw)
            c.fill(rectPath(r.sub(0.44, 0.78, 0.56, 0.81)), color)
            for sgn in [-1, 1] as [CGFloat] {
                let x0: CGFloat = sgn < 0 ? 0.2 : 0.8
                c.stroke(polyPath([r.p(x0, 0.36), r.p(x0 + sgn * 0.06, 0.44), r.p(x0, 0.52), r.p(x0 + sgn * 0.06, 0.6)], close: false), color.a(0.8), s * 0.05)
            }
        case .note:
            fillGrad(polyPath([r.p(0.16, 0.08), r.p(0.84, 0.08), r.p(0.84, 0.92), r.p(0.16, 0.92)]))
            for fy in [0.3, 0.45, 0.6, 0.75] as [CGFloat] {
                c.fill(rectPath(r.sub(0.26, fy, 0.74, fy + 0.04)), color.darker(0.5))
            }
        case .eye:
            GlyphArt.draw(c, .eye, in: r, color: color, width: lw)
        case .home:
            fillGrad(polyPath([r.p(0.5, 0.1), r.p(0.92, 0.48), r.p(0.8, 0.48), r.p(0.8, 0.9), r.p(0.2, 0.9), r.p(0.2, 0.48), r.p(0.08, 0.48)]))
            c.fill(rectPath(r.sub(0.42, 0.62, 0.58, 0.9)), color.darker(0.5))
        }
    }

    private static func drawKeyGlyph(_ c: CGContext, _ r: CGRect, color: UIColor) {
        let p = CGMutablePath()
        p.addEllipse(in: r.sub(0.02, 0.3, 0.42, 0.7))
        p.addRect(r.sub(0.38, 0.45, 0.96, 0.55))
        p.addRect(r.sub(0.74, 0.55, 0.82, 0.72))
        p.addRect(r.sub(0.86, 0.55, 0.94, 0.68))
        c.saveGState()
        c.addPath(p)
        c.clip()
        c.drawLinear([color.lighter(0.35), color, color.darker(0.3)], r.p(0.5, 0.3), r.p(0.5, 0.7))
        c.restoreGState()
        c.fill(circlePath(r.p(0.22, 0.5), r.width * 0.08), Palette.navy)
    }

    // MARK: Inventory slot, toggles, glows

    static func slot(_ size: CGSize, selected: Bool) -> SKTexture {
        TextureFactory.make("ui.slot.\(selected)", size: size) { c, r in
            let rect = r.inset(3)
            let p = rrPath(rect, 12)
            if selected {
                c.saveGState()
                c.setShadow(offset: .zero, blur: 8, color: Palette.lamp.cgColor)
                c.fill(p, Palette.navy)
                c.restoreGState()
            }
            c.vgrad(p, [UIColor(hex: 0x0E1426), UIColor(hex: 0x1A2344)])
            c.vgrad(rrPath(rect.inset(3), 9), [UIColor.black.a(0.35), UIColor.clear])
            goldBorder(c, p, width: selected ? 2.6 : 1.5)
            c.stroke(rrPath(rect.inset(4), 9), Palette.goldDark.a(0.45), 0.8)
        }
    }

    static func toggle(on: Bool) -> SKTexture {
        TextureFactory.make("ui.toggle.\(on)", size: CGSize(width: 58, height: 34)) { c, r in
            let track = rrPath(r.inset(3), 14)
            if on {
                c.vgrad(track, [UIColor(hex: 0x7ED36E), UIColor(hex: 0x4FA846), UIColor(hex: 0x3A8A36)])
            } else {
                c.vgrad(track, [UIColor(hex: 0x2A3150), UIColor(hex: 0x1A1F36)])
            }
            c.vgrad(rrPath(r.inset(4), 13), [UIColor.black.a(0.25), UIColor.clear])
            goldBorder(c, track, width: 1.2)
            let kx: CGFloat = on ? r.maxX - 17 : r.minX + 17
            c.shadowed(CGSize(width: 0, height: 1.5), 3, UIColor.black.a(0.6)) {
                c.fill(circlePath(CGPoint(x: kx, y: r.midY), 11.5), Palette.cream)
            }
            c.radial(CGPoint(x: kx - 3, y: r.midY - 4), 14, [UIColor.white, Palette.cream, UIColor(hex: 0xC9B48A)], clip: circlePath(CGPoint(x: kx, y: r.midY), 11.5))
        }
    }

    /// Soft white radial glow, tinted by the sprite's color and usually blended additively.
    static func glow(_ size: CGFloat = 256) -> SKTexture {
        TextureFactory.make("ui.glow", size: CGSize(width: size, height: size), scale: 1) { c, r in
            c.radial(r.center, size / 2, [UIColor.white, UIColor.white.a(0.55), UIColor.white.a(0.18), UIColor.white.a(0.05), UIColor.white.a(0)],
                     [0, 0.18, 0.45, 0.75, 1])
        }
    }

    static func dot() -> SKTexture {
        TextureFactory.make("ui.dot", size: CGSize(width: 32, height: 32), scale: 1) { c, r in
            c.radial(r.center, 16, [UIColor.white, UIColor.white.a(0.5), UIColor.white.a(0)], [0, 0.35, 1])
        }
    }

    static func vignette(_ size: CGSize) -> SKTexture {
        TextureFactory.make("ui.vignette", size: size, scale: 1) { c, r in
            c.ellipticalRadial(r.center, r.width * 0.85, r.height * 0.7, [UIColor.black.a(0), UIColor.black.a(0), UIColor.black.a(0.55)], [0, 0.55, 1])
        }
    }

    // MARK: Completion art

    static func star(_ size: CGFloat) -> SKTexture {
        TextureFactory.make("ui.star", size: CGSize(width: size, height: size)) { c, r in
            let p = CGMutablePath()
            let ctr = r.center
            for i in 0..<10 {
                let a = CGFloat(i) * .pi / 5 - .pi / 2
                let rad = i % 2 == 0 ? size * 0.46 : size * 0.2
                let pt = CGPoint(x: ctr.x + cos(a) * rad, y: ctr.y + sin(a) * rad + size * 0.03)
                if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
            }
            p.closeSubpath()
            c.saveGState()
            c.setShadow(offset: .zero, blur: size * 0.18, color: Palette.lamp.cgColor)
            c.fill(p, Palette.gold)
            c.restoreGState()
            c.vgrad(p, [Palette.goldLight, Palette.gold, UIColor(hex: 0xC98A30)])
            c.stroke(p, Palette.goldDeep, size * 0.025)
            c.fill(circlePath(ctr - CGPoint(x: size * 0.08, y: size * 0.1), size * 0.05), UIColor.white.a(0.8))
        }
    }

    static func laurel(_ size: CGSize) -> SKTexture {
        TextureFactory.make("ui.laurel", size: size) { c, r in
            let stem = CGMutablePath()
            stem.move(to: r.p(0.75, 0.98))
            stem.addQuadCurve(to: r.p(0.55, 0.05), control: r.p(-0.1, 0.6))
            c.saveGState()
            c.setShadow(offset: .zero, blur: 6, color: Palette.lamp.a(0.6).cgColor)
            c.stroke(stem, Palette.gold, r.width * 0.05)
            for i in 0..<9 {
                let t = CGFloat(i) / 9 + 0.04
                let a = r.p(0.75, 0.98), ctl = r.p(-0.1, 0.6), b = r.p(0.55, 0.05)
                let pt = CGPoint(x: (1 - t) * (1 - t) * a.x + 2 * (1 - t) * t * ctl.x + t * t * b.x,
                                 y: (1 - t) * (1 - t) * a.y + 2 * (1 - t) * t * ctl.y + t * t * b.y)
                for side in [-1, 1] as [CGFloat] {
                    c.saveGState()
                    c.translateBy(x: pt.x, y: pt.y)
                    c.rotate(by: -0.9 + side * 0.75 + t * 0.4)
                    let l = r.width * 0.34
                    let leaf = CGMutablePath()
                    leaf.move(to: .zero)
                    leaf.addQuadCurve(to: CGPoint(x: l, y: 0), control: CGPoint(x: l * 0.5, y: -l * 0.4))
                    leaf.addQuadCurve(to: .zero, control: CGPoint(x: l * 0.5, y: l * 0.4))
                    c.vgrad(leaf, [Palette.goldLight, Palette.gold, Palette.goldDark])
                    c.restoreGState()
                }
            }
            c.restoreGState()
        }
    }

    // MARK: Gold title text

    static func goldText(_ s: String, font: String, size: CGFloat, kern: CGFloat) -> SKTexture {
        let f = Fonts.font(font, size)
        let measure = (s as NSString).size(withAttributes: [.font: f, .kern: kern])
        let pad = size * 0.35
        let full = CGSize(width: ceil(measure.width + pad * 2), height: ceil(measure.height + pad * 2))
        return TextureFactory.make("ui.goldtext.\(s).\(font).\(size).\(kern)", size: full) { c, r in
            let grad = TextureFactory.image(size: full) { gc, gr in
                gc.drawLinear([Palette.goldLight, UIColor(hex: 0xF3CF83), Palette.gold, UIColor(hex: 0xB9822F), UIColor(hex: 0xF0C878)],
                              CGPoint(x: 0, y: pad), CGPoint(x: 0, y: gr.height - pad), [0, 0.3, 0.55, 0.8, 1])
            }
            let origin = CGPoint(x: pad, y: pad)
            c.saveGState()
            c.setShadow(offset: .zero, blur: size * 0.35, color: Palette.lamp.a(0.55).cgColor)
            (s as NSString).draw(at: origin, withAttributes: [.font: f, .kern: kern, .foregroundColor: Palette.gold.a(0.6)])
            c.restoreGState()
            c.saveGState()
            c.setShadow(offset: CGSize(width: 0, height: size * 0.04), blur: size * 0.05, color: UIColor.black.a(0.8).cgColor)
            (s as NSString).draw(at: origin, withAttributes: [.font: f, .kern: kern, .foregroundColor: UIColor(patternImage: grad)])
            c.restoreGState()
        }
    }
}
