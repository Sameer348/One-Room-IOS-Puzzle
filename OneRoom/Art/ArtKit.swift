import UIKit

/// Shared procedural painting routines: wood, brass, bevels and the symbol language.
enum Wood {
    /// Fills `path` with wood: base tone, soft cross-gradient and seeded grain lines.
    static func fill(_ c: CGContext, _ path: CGPath, base: UIColor, seed: UInt64, vertical: Bool = true, grain: CGFloat = 1) {
        let r = path.boundingBox
        c.clipped(path) {
            let s = vertical ? CGPoint(x: r.minX, y: r.midY) : CGPoint(x: r.midX, y: r.minY)
            let e = vertical ? CGPoint(x: r.maxX, y: r.midY) : CGPoint(x: r.midX, y: r.maxY)
            c.drawLinear([base.lighter(0.07), base, base.darker(0.12), base.lighter(0.03), base.darker(0.08)], s, e)
            var rng = SeededRandom(seed)
            let across = vertical ? r.width : r.height
            let along = vertical ? r.height : r.width
            let n = max(5, Int(across / 2.6))
            let step = max(3, along / 70)
            for _ in 0..<n {
                let pos = rng.range(-2, across + 2)
                let amp = rng.range(0.3, 2.4)
                let freq = rng.range(0.004, 0.02)
                let ph = rng.range(0, 6.28)
                let p = CGMutablePath()
                var t: CGFloat = -step
                var first = true
                while t <= along + step {
                    let off = pos + sin(t * freq + ph) * amp + sin(t * freq * 2.7 + ph * 1.3) * amp * 0.4
                    let pt = vertical ? CGPoint(x: r.minX + off, y: r.minY + t) : CGPoint(x: r.minX + t, y: r.minY + off)
                    if first { p.move(to: pt); first = false } else { p.addLine(to: pt) }
                    t += step
                }
                let dark = rng.chance(0.72)
                let col = dark ? base.darker(0.5).a(rng.range(0.10, 0.30) * grain)
                               : base.lighter(0.35).a(rng.range(0.05, 0.14) * grain)
                c.stroke(p, col, rng.range(0.35, 1.4))
            }
            // A soft knot now and then.
            if along > 90 && rng.chance(0.55) {
                let kc = vertical ? CGPoint(x: r.minX + rng.range(0.2, 0.8) * r.width, y: r.minY + rng.range(0.2, 0.8) * r.height)
                                  : CGPoint(x: r.minX + rng.range(0.2, 0.8) * r.width, y: r.minY + rng.range(0.2, 0.8) * r.height)
                for i in 0..<4 {
                    let w = CGFloat(4 + i * 3), h = CGFloat(2 + i * 2)
                    let er = vertical ? CGRect(x: kc.x - h, y: kc.y - w, width: 2 * h, height: 2 * w)
                                      : CGRect(x: kc.x - w, y: kc.y - h, width: 2 * w, height: 2 * h)
                    c.stroke(ellipsePath(er), base.darker(0.5).a(0.22 - CGFloat(i) * 0.04), 0.8)
                }
            }
        }
    }

    /// A raised, bevelled wooden panel (doors, drawers).
    static func raisedPanel(_ c: CGContext, _ rect: CGRect, base: UIColor, seed: UInt64, bevel: CGFloat, vertical: Bool = true) {
        c.fill(rectPath(rect), base.darker(0.55))
        let o = rect.inset(max(1, bevel * 0.18))
        fill(c, rectPath(o), base: base, seed: seed, vertical: vertical)
        let i = o.inset(bevel)
        c.fill(polyPath([o.p(0, 0), o.p(1, 0), CGPoint(x: i.maxX, y: i.minY), CGPoint(x: i.minX, y: i.minY)]), UIColor.white.a(0.13))
        c.fill(polyPath([o.p(0, 0), CGPoint(x: i.minX, y: i.minY), CGPoint(x: i.minX, y: i.maxY), o.p(0, 1)]), UIColor.white.a(0.06))
        c.fill(polyPath([o.p(0, 1), CGPoint(x: i.minX, y: i.maxY), CGPoint(x: i.maxX, y: i.maxY), o.p(1, 1)]), UIColor.black.a(0.32))
        c.fill(polyPath([o.p(1, 0), o.p(1, 1), CGPoint(x: i.maxX, y: i.maxY), CGPoint(x: i.maxX, y: i.minY)]), UIColor.black.a(0.2))
        fill(c, rectPath(i), base: base.lighter(0.04), seed: seed &+ 7, vertical: vertical)
        c.stroke(polyPath([CGPoint(x: i.minX, y: i.maxY), CGPoint(x: i.minX, y: i.minY), CGPoint(x: i.maxX, y: i.minY)], close: false),
                 UIColor.white.a(0.1), max(0.6, bevel * 0.08))
    }
}

enum Brass {
    static let tones: [UIColor] = [Palette.goldDeep, Palette.goldDark, Palette.gold, Palette.goldLight, Palette.gold, Palette.goldDark, Palette.goldDeep]

    static func fillH(_ c: CGContext, _ path: CGPath) { c.hgrad(path, tones) }
    static func fillV(_ c: CGContext, _ path: CGPath) {
        c.vgrad(path, [Palette.goldLight, Palette.gold, Palette.goldDark, Palette.gold.darker(0.1), Palette.goldDeep], [0, 0.25, 0.6, 0.8, 1])
    }

    static func knob(_ c: CGContext, _ center: CGPoint, _ r: CGFloat) {
        c.fill(circlePath(center + CGPoint(x: r * 0.15, y: r * 0.25), r * 1.05), UIColor.black.a(0.35))
        c.radial(center - CGPoint(x: r * 0.35, y: r * 0.35), r * 1.6,
                 [Palette.goldLight, Palette.gold, Palette.goldDark, Palette.goldDeep], [0, 0.3, 0.7, 1],
                 clip: circlePath(center, r))
        c.fill(circlePath(center - CGPoint(x: r * 0.35, y: r * 0.4), r * 0.22), UIColor.white.a(0.55))
    }

    /// A keyhole silhouette centred in `r`.
    static func keyhole(_ c: CGContext, _ r: CGRect, color: UIColor = Palette.ink) {
        let cr = r.width * 0.28
        let ctr = CGPoint(x: r.midX, y: r.minY + r.height * 0.32)
        let p = CGMutablePath()
        p.addEllipse(in: CGRect(x: ctr.x - cr, y: ctr.y - cr, width: cr * 2, height: cr * 2))
        p.addLines(between: [CGPoint(x: ctr.x - cr * 0.45, y: ctr.y), CGPoint(x: ctr.x + cr * 0.45, y: ctr.y),
                             CGPoint(x: r.midX + r.width * 0.22, y: r.maxY), CGPoint(x: r.midX - r.width * 0.22, y: r.maxY)])
        p.closeSubpath()
        c.fill(p, color)
    }
}

/// The fictional symbol language.
enum GlyphArt {
    static func path(_ g: Glyph, in r: CGRect) -> CGPath {
        let u = min(r.width, r.height)
        let c = r.center
        let p = CGMutablePath()
        switch g {
        case .sun:
            p.addEllipse(in: CGRect(x: c.x - 0.25 * u, y: c.y - 0.25 * u, width: 0.5 * u, height: 0.5 * u))
            for i in 0..<8 {
                let a = CGFloat(i) * .pi / 4
                p.move(to: CGPoint(x: c.x + cos(a) * 0.35 * u, y: c.y + sin(a) * 0.35 * u))
                p.addLine(to: CGPoint(x: c.x + cos(a) * 0.47 * u, y: c.y + sin(a) * 0.47 * u))
            }
        case .mountain:
            p.addLines(between: [CGPoint(x: c.x - 0.44 * u, y: c.y + 0.32 * u), CGPoint(x: c.x, y: c.y - 0.38 * u),
                                 CGPoint(x: c.x + 0.44 * u, y: c.y + 0.32 * u)])
            p.closeSubpath()
            p.addLines(between: [CGPoint(x: c.x - 0.17 * u, y: c.y - 0.11 * u), CGPoint(x: c.x - 0.06 * u, y: c.y - 0.02 * u),
                                 CGPoint(x: c.x + 0.05 * u, y: c.y - 0.1 * u), CGPoint(x: c.x + 0.17 * u, y: c.y - 0.11 * u)])
        case .water:
            for k in -1...1 {
                let y = c.y + CGFloat(k) * 0.22 * u
                p.move(to: CGPoint(x: c.x - 0.44 * u, y: y))
                p.addQuadCurve(to: CGPoint(x: c.x - 0.22 * u, y: y), control: CGPoint(x: c.x - 0.33 * u, y: y - 0.12 * u))
                p.addQuadCurve(to: CGPoint(x: c.x, y: y), control: CGPoint(x: c.x - 0.11 * u, y: y + 0.12 * u))
                p.addQuadCurve(to: CGPoint(x: c.x + 0.22 * u, y: y), control: CGPoint(x: c.x + 0.11 * u, y: y - 0.12 * u))
                p.addQuadCurve(to: CGPoint(x: c.x + 0.44 * u, y: y), control: CGPoint(x: c.x + 0.33 * u, y: y + 0.12 * u))
            }
        case .moon:
            let R = 0.4 * u
            var pts: [CGPoint] = []
            var a: CGFloat = -60
            while a >= -300 { pts.append(CGPoint(x: c.x + R * cos(a * .pi / 180), y: c.y + R * sin(a * .pi / 180))); a -= 6 }
            let c2 = CGPoint(x: c.x + 0.2 * R, y: c.y)
            let r2 = 0.9165 * R
            var b: CGFloat = 70.9
            while b <= 289.1 { pts.append(CGPoint(x: c2.x + r2 * cos(b * .pi / 180), y: c2.y + r2 * sin(b * .pi / 180))); b += 6 }
            p.addLines(between: pts)
            p.closeSubpath()
        case .star:
            var pts: [CGPoint] = []
            for i in 0..<8 {
                let a = CGFloat(i) * .pi / 4 - .pi / 2
                let rad = i % 2 == 0 ? 0.46 * u : 0.13 * u
                pts.append(CGPoint(x: c.x + cos(a) * rad, y: c.y + sin(a) * rad))
            }
            p.addLines(between: pts)
            p.closeSubpath()
        case .diamond:
            p.addLines(between: [CGPoint(x: c.x, y: c.y - 0.46 * u), CGPoint(x: c.x + 0.34 * u, y: c.y),
                                 CGPoint(x: c.x, y: c.y + 0.46 * u), CGPoint(x: c.x - 0.34 * u, y: c.y)])
            p.closeSubpath()
            p.addLines(between: [CGPoint(x: c.x, y: c.y - 0.17 * u), CGPoint(x: c.x + 0.12 * u, y: c.y),
                                 CGPoint(x: c.x, y: c.y + 0.17 * u), CGPoint(x: c.x - 0.12 * u, y: c.y)])
            p.closeSubpath()
        case .tree:
            p.move(to: CGPoint(x: c.x, y: c.y + 0.44 * u))
            p.addLine(to: CGPoint(x: c.x, y: c.y - 0.44 * u))
            for k in 0..<3 {
                let y = c.y - 0.3 * u + CGFloat(k) * 0.22 * u
                p.move(to: CGPoint(x: c.x - 0.28 * u, y: y + 0.18 * u))
                p.addLine(to: CGPoint(x: c.x, y: y))
                p.addLine(to: CGPoint(x: c.x + 0.28 * u, y: y + 0.18 * u))
            }
        case .eye:
            p.move(to: CGPoint(x: c.x - 0.46 * u, y: c.y))
            p.addQuadCurve(to: CGPoint(x: c.x + 0.46 * u, y: c.y), control: CGPoint(x: c.x, y: c.y - 0.42 * u))
            p.addQuadCurve(to: CGPoint(x: c.x - 0.46 * u, y: c.y), control: CGPoint(x: c.x, y: c.y + 0.42 * u))
            p.addEllipse(in: CGRect(x: c.x - 0.13 * u, y: c.y - 0.13 * u, width: 0.26 * u, height: 0.26 * u))
        }
        return p
    }

    static func draw(_ c: CGContext, _ g: Glyph, in r: CGRect, color: UIColor, width: CGFloat? = nil) {
        let u = min(r.width, r.height)
        c.stroke(path(g, in: r), color, width ?? max(0.8, u * 0.075))
        if g == .sun || g == .eye {
            c.fill(circlePath(r.center, u * 0.07), color)
        }
    }

    /// Engraved look: a dark groove plus a light lower edge.
    static func engrave(_ c: CGContext, _ g: Glyph, in r: CGRect, dark: UIColor, light: UIColor) {
        let u = min(r.width, r.height)
        draw(c, g, in: r.offsetBy(dx: 0, dy: u * 0.03), color: light, width: u * 0.08)
        draw(c, g, in: r, color: dark, width: u * 0.08)
    }

    /// Gold leaf look with a soft glow.
    static func gilded(_ c: CGContext, _ g: Glyph, in r: CGRect, glow: Bool = true) {
        let u = min(r.width, r.height)
        if glow {
            c.saveGState()
            c.setShadow(offset: .zero, blur: u * 0.25, color: Palette.lamp.a(0.85).cgColor)
            draw(c, g, in: r, color: Palette.gold, width: u * 0.085)
            c.restoreGState()
        }
        draw(c, g, in: r.offsetBy(dx: 0, dy: u * 0.02), color: Palette.goldDeep.a(0.7), width: u * 0.085)
        draw(c, g, in: r, color: Palette.goldLight, width: u * 0.07)
    }
}
