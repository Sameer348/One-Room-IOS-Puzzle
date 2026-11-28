import UIKit
import SpriteKit

/// Drawings of individual interactive objects. Each routine draws to fit any rect, so the same
/// art is reused in the room (small) and in inspection close-ups (large).
enum ObjectArt {
    // MARK: Lamp

    static func drawLamp(_ c: CGContext, _ r: CGRect, plate: Bool, carving: Bool = false) {
        // Stem.
        let stem = r.sub(0.465, 0.38, 0.535, 0.62)
        Brass.fillH(c, rectPath(stem))
        // Shade.
        let shade = CGMutablePath()
        shade.move(to: r.p(0.27, 0.05))
        shade.addLine(to: r.p(0.73, 0.05))
        shade.addLine(to: r.p(0.985, 0.39))
        shade.addQuadCurve(to: r.p(0.015, 0.39), control: r.p(0.5, 0.425))
        shade.closeSubpath()
        c.hgrad(shade, [UIColor(hex: 0xD98E3E), UIColor(hex: 0xF8D594), UIColor(hex: 0xFFF4D6), UIColor(hex: 0xF8D594), UIColor(hex: 0xC97A30)],
                [0, 0.25, 0.5, 0.78, 1])
        c.clipped(shade) {
            c.vgrad(rectPath(r.sub(0, 0.05, 1, 0.42)), [UIColor(hex: 0x8A4A18).a(0.35), UIColor.clear, UIColor(hex: 0xFFF2CC).a(0.35)])
            for i in 0..<11 {
                let t = CGFloat(i) / 10
                let top = lerp(r.p(0.27, 0.05), r.p(0.73, 0.05), t)
                let bot = lerp(r.p(0.015, 0.4), r.p(0.985, 0.4), t)
                c.stroke(polyPath([top, bot], close: false), UIColor(hex: 0x9A5A22).a(0.12), max(0.5, r.width * 0.008))
            }
        }
        let topRim = CGRect(x: r.minX + r.width * 0.26, y: r.minY + r.height * 0.043, width: r.width * 0.48, height: r.height * 0.018)
        Brass.fillV(c, rrPath(topRim, topRim.height / 2))
        let rim = CGMutablePath()
        rim.move(to: r.p(0.015, 0.39))
        rim.addQuadCurve(to: r.p(0.985, 0.39), control: r.p(0.5, 0.425))
        c.stroke(rim, Palette.gold, max(1, r.height * 0.012))
        // Finial.
        Brass.knob(c, r.p(0.5, 0.03), r.width * 0.035)
        // Glow spilling below the shade.
        c.saveGState()
        c.setBlendMode(.screen)
        c.ellipticalRadial(r.p(0.5, 0.41), r.width * 0.42, r.height * 0.05, [Palette.lampHot.a(0.95), Palette.lamp.a(0.4), UIColor.clear])
        c.restoreGState()
        // Collar & urn body.
        Brass.fillH(c, rrPath(r.sub(0.42, 0.565, 0.58, 0.605), r.width * 0.02))
        let urn = CGMutablePath()
        urn.move(to: r.p(0.40, 0.6))
        urn.addCurve(to: r.p(0.26, 0.71), control1: r.p(0.32, 0.62), control2: r.p(0.24, 0.66))
        urn.addCurve(to: r.p(0.38, 0.8), control1: r.p(0.28, 0.76), control2: r.p(0.33, 0.79))
        urn.addLine(to: r.p(0.62, 0.8))
        urn.addCurve(to: r.p(0.74, 0.71), control1: r.p(0.67, 0.79), control2: r.p(0.72, 0.76))
        urn.addCurve(to: r.p(0.6, 0.6), control1: r.p(0.76, 0.66), control2: r.p(0.68, 0.62))
        urn.closeSubpath()
        Brass.fillH(c, urn)
        c.clipped(urn) {
            c.radial(r.p(0.4, 0.66), r.width * 0.22, [UIColor.white.a(0.45), UIColor.clear])
            c.fill(rectPath(r.sub(0, 0.655, 1, 0.662)), Palette.goldDeep.a(0.6))
            c.fill(rectPath(r.sub(0, 0.765, 1, 0.772)), Palette.goldDeep.a(0.6))
        }
        // Stepped base.
        Brass.fillH(c, rrPath(r.sub(0.24, 0.795, 0.76, 0.83), r.width * 0.02))
        let baseR = r.sub(0.13, 0.83, 0.87, 1.0)
        c.shadowed(CGSize(width: 0, height: r.height * 0.01), r.height * 0.02, UIColor.black.a(0.6)) {
            c.fill(rrPath(baseR, r.width * 0.03), Palette.goldDark)
        }
        c.hgrad(rrPath(baseR, r.width * 0.03), [Palette.goldDeep, Palette.goldDark, Palette.gold, Palette.goldDark, Palette.goldDeep])
        c.fill(rectPath(CGRect(x: baseR.minX, y: baseR.minY, width: baseR.width, height: max(1, r.height * 0.006))), Palette.goldLight.a(0.7))
        let recess = plateRect(r)
        if carving {
            c.fill(rrPath(recess, recess.height * 0.12), UIColor(hex: 0x3A2610))
            c.clipped(rrPath(recess, recess.height * 0.12)) {
                c.vgrad(rectPath(recess), [UIColor.black.a(0.6), UIColor.black.a(0.1)])
            }
            let gs = recess.height * 0.78
            let g = CGRect(x: recess.minX + recess.width * 0.27 - gs / 2, y: recess.midY - gs / 2, width: gs, height: gs)
            GlyphArt.engrave(c, .sun, in: g, dark: UIColor(hex: 0x120A04), light: Palette.gold.a(0.6))
            // Down arrow.
            let ax = recess.minX + recess.width * 0.7
            let arrow = CGMutablePath()
            arrow.move(to: CGPoint(x: ax, y: recess.minY + recess.height * 0.15))
            arrow.addLine(to: CGPoint(x: ax, y: recess.maxY - recess.height * 0.18))
            arrow.move(to: CGPoint(x: ax - recess.height * 0.22, y: recess.maxY - recess.height * 0.4))
            arrow.addLine(to: CGPoint(x: ax, y: recess.maxY - recess.height * 0.18))
            arrow.addLine(to: CGPoint(x: ax + recess.height * 0.22, y: recess.maxY - recess.height * 0.4))
            c.stroke(arrow.copy(using: nil) ?? arrow, Palette.gold.a(0.6), recess.height * 0.07)
            c.stroke(arrow, UIColor(hex: 0x120A04), recess.height * 0.06)
        }
        if plate { drawLampPlate(c, recess) }
    }

    static func plateRect(_ lampRect: CGRect) -> CGRect { lampRect.sub(0.27, 0.86, 0.73, 0.975) }

    static func drawLampPlate(_ c: CGContext, _ r: CGRect) {
        let p = rrPath(r, r.height * 0.12)
        c.shadowed(CGSize(width: 0, height: r.height * 0.05), r.height * 0.1, UIColor.black.a(0.5)) { c.fill(p, Palette.gold) }
        c.vgrad(p, [Palette.goldLight, Palette.gold, Palette.goldDark])
        c.stroke(rrPath(r.inset(r.height * 0.12), r.height * 0.08), Palette.goldDeep.a(0.6), max(0.6, r.height * 0.03))
        for (fx, fy) in [(0.07, 0.25), (0.93, 0.25), (0.07, 0.75), (0.93, 0.75)] as [(CGFloat, CGFloat)] {
            c.fill(circlePath(r.p(fx, fy), r.height * 0.055), Palette.goldDeep)
            c.fill(circlePath(r.p(fx, fy) - CGPoint(x: r.height * 0.015, y: r.height * 0.015), r.height * 0.025), Palette.goldLight)
        }
        c.radial(r.p(0.3, 0.2), r.width * 0.4, [UIColor.white.a(0.35), UIColor.clear], clip: p)
    }

    // MARK: Decorative box

    static func drawBox(_ c: CGContext, _ r: CGRect, open: Bool) {
        // Box body occupies the lower part of the rect; the lid sits on top or swings open behind.
        let body = r.sub(0.04, 0.42, 0.96, 0.9)
        let bodyWood = UIColor(hex: 0x6E2C13)
        if open {
            // Inside of the lid, tilted back.
            let lid = CGMutablePath()
            lid.move(to: r.p(0.06, 0.42))
            lid.addLine(to: r.p(0.0, 0.08))
            lid.addQuadCurve(to: r.p(1.0, 0.08), control: r.p(0.5, -0.06))
            lid.addLine(to: r.p(0.94, 0.42))
            lid.closeSubpath()
            Wood.fill(c, lid, base: bodyWood.darker(0.2), seed: 201, vertical: false)
            let velvet = CGMutablePath()
            velvet.move(to: r.p(0.12, 0.4))
            velvet.addLine(to: r.p(0.08, 0.12))
            velvet.addQuadCurve(to: r.p(0.92, 0.12), control: r.p(0.5, 0.01))
            velvet.addLine(to: r.p(0.88, 0.4))
            velvet.closeSubpath()
            c.vgrad(velvet, [UIColor(hex: 0x4A0E16), UIColor(hex: 0x7A1A24), UIColor(hex: 0x3A0A10)])
            c.stroke(velvet, Palette.gold.a(0.8), max(1, r.width * 0.01))
            // Opening with warm glow.
            let mouth = r.sub(0.06, 0.38, 0.94, 0.47)
            c.fill(ellipsePath(mouth), UIColor(hex: 0x2A060A))
            c.saveGState()
            c.setBlendMode(.screen)
            c.ellipticalRadial(mouth.center, mouth.width * 0.5, mouth.height * 1.4, [Palette.lamp.a(0.7), Palette.lamp.a(0)])
            c.restoreGState()
        }
        // Body.
        c.shadowed(CGSize(width: 0, height: r.height * 0.02), r.height * 0.05, UIColor.black.a(0.6)) {
            c.fill(rrPath(body, r.width * 0.02), bodyWood)
        }
        Wood.fill(c, rrPath(body, r.width * 0.02), base: bodyWood, seed: 202, vertical: false)
        c.vgrad(rrPath(body, r.width * 0.02), [UIColor.white.a(0.08), UIColor.clear, UIColor.black.a(0.35)])
        filigree(c, body.sub(0.06, 0.18, 0.4, 0.82), mirrored: false)
        filigree(c, body.sub(0.6, 0.18, 0.94, 0.82), mirrored: true)
        // Brass bands.
        Brass.fillV(c, rectPath(r.sub(0.03, 0.86, 0.97, 0.91)))
        // Corner brackets.
        for fx in [0.04, 0.88] as [CGFloat] {
            Brass.fillV(c, rectPath(r.sub(fx, 0.42, fx + 0.08, 0.9)))
        }
        // Feet.
        for fx in [0.1, 0.9] as [CGFloat] {
            Brass.knob(c, r.p(fx, 0.94), r.width * 0.04)
        }
        if !open {
            // Domed lid.
            let lid = CGMutablePath()
            lid.move(to: r.p(0.03, 0.44))
            lid.addLine(to: r.p(0.03, 0.24))
            lid.addQuadCurve(to: r.p(0.97, 0.24), control: r.p(0.5, -0.05))
            lid.addLine(to: r.p(0.97, 0.44))
            lid.closeSubpath()
            Wood.fill(c, lid, base: bodyWood.lighter(0.04), seed: 203, vertical: false)
            c.clipped(lid) {
                c.vgrad(rectPath(r.sub(0, 0, 1, 0.44)), [UIColor(hex: 0xE09A5A).a(0.35), UIColor.clear, UIColor.black.a(0.3)])
            }
            filigree(c, r.sub(0.12, 0.17, 0.45, 0.38), mirrored: false)
            filigree(c, r.sub(0.55, 0.17, 0.88, 0.38), mirrored: true)
            let arc = CGMutablePath()
            arc.move(to: r.p(0.03, 0.24))
            arc.addQuadCurve(to: r.p(0.97, 0.24), control: r.p(0.5, -0.05))
            c.stroke(arc, Palette.gold, max(1, r.height * 0.025))
            Brass.fillV(c, rectPath(r.sub(0.02, 0.41, 0.98, 0.46)))
            // Escutcheon with keyhole.
            let esc = r.sub(0.42, 0.4, 0.58, 0.66)
            c.shadowed(CGSize(width: 0, height: 1), 2, UIColor.black.a(0.5)) { Brass.fillV(c, rrPath(esc, esc.width * 0.2)) }
            Brass.keyhole(c, esc.sub(0.3, 0.2, 0.7, 0.85))
        } else {
            Brass.fillV(c, rectPath(r.sub(0.03, 0.42, 0.97, 0.46)))
        }
    }

    private static func filigree(_ c: CGContext, _ r: CGRect, mirrored: Bool) {
        c.saveGState()
        if mirrored {
            c.translateBy(x: r.midX, y: 0)
            c.scaleBy(x: -1, y: 1)
            c.translateBy(x: -r.midX, y: 0)
        }
        let p = CGMutablePath()
        p.move(to: r.p(0.05, 0.5))
        p.addCurve(to: r.p(0.6, 0.15), control1: r.p(0.2, 0.05), control2: r.p(0.45, 0.0))
        p.addCurve(to: r.p(0.55, 0.55), control1: r.p(0.8, 0.3), control2: r.p(0.75, 0.6))
        p.addCurve(to: r.p(0.42, 0.38), control1: r.p(0.42, 0.55), control2: r.p(0.38, 0.45))
        p.move(to: r.p(0.05, 0.5))
        p.addCurve(to: r.p(0.65, 0.85), control1: r.p(0.2, 0.95), control2: r.p(0.5, 1.0))
        p.addCurve(to: r.p(0.95, 0.5), control1: r.p(0.85, 0.75), control2: r.p(0.95, 0.65))
        p.move(to: r.p(0.65, 0.85))
        p.addCurve(to: r.p(0.5, 0.68), control1: r.p(0.55, 0.85), control2: r.p(0.48, 0.76))
        let w = max(0.8, min(r.width, r.height) * 0.07)
        c.stroke(p, Palette.goldDeep.a(0.8), w * 1.4)
        c.stroke(p, Palette.gold, w)
        c.fill(circlePath(r.p(0.95, 0.5), w * 1.1), Palette.goldLight)
        c.restoreGState()
    }

    // MARK: Drawer

    static func drawDrawerFront(_ c: CGContext, _ r: CGRect, detailed: Bool) {
        Wood.raisedPanel(c, r, base: UIColor(hex: 0x74391A), seed: 301, bevel: max(3, r.height * 0.12), vertical: false)
        // Lock plate with three dial windows.
        let plate = r.sub(0.3, 0.18, 0.7, 0.62)
        c.shadowed(CGSize(width: 0, height: 1), 2, UIColor.black.a(0.6)) { Brass.fillV(c, rrPath(plate, plate.height * 0.2)) }
        if !detailed {
            for i in 0..<3 {
                let wr = plate.sub(0.12 + CGFloat(i) * 0.27, 0.25, 0.32 + CGFloat(i) * 0.27, 0.75)
                c.fill(rectPath(wr), UIColor(hex: 0x1A1008))
            }
        } else {
            GlyphArt.engrave(c, .eye, in: plate.sub(0.4, 0.06, 0.6, 0.36), dark: Palette.goldDeep, light: Palette.goldLight)
        }
        // Bail pull.
        let pull = r.sub(0.4, 0.72, 0.6, 0.86)
        c.fill(rrPath(pull.offsetBy(dx: 0, dy: 2), pull.height / 2), UIColor.black.a(0.4))
        Brass.fillV(c, rrPath(pull, pull.height / 2))
        Brass.knob(c, CGPoint(x: pull.minX, y: pull.midY), pull.height * 0.55)
        Brass.knob(c, CGPoint(x: pull.maxX, y: pull.midY), pull.height * 0.55)
    }

    /// Opened drawer seen from slightly above: interior lined with velvet.
    static func drawDrawerOpen(_ c: CGContext, _ r: CGRect) {
        let front = r.sub(0, 0.62, 1, 1)
        let interior = CGMutablePath()
        interior.move(to: r.p(0.08, 0.0))
        interior.addLine(to: r.p(0.92, 0.0))
        interior.addLine(to: r.p(1.0, 0.62))
        interior.addLine(to: r.p(0.0, 0.62))
        interior.closeSubpath()
        Wood.fill(c, interior, base: UIColor(hex: 0x4E2410), seed: 311, vertical: false)
        let velvet = CGMutablePath()
        velvet.move(to: r.p(0.14, 0.06))
        velvet.addLine(to: r.p(0.86, 0.06))
        velvet.addLine(to: r.p(0.93, 0.58))
        velvet.addLine(to: r.p(0.07, 0.58))
        velvet.closeSubpath()
        c.vgrad(velvet, [UIColor(hex: 0x22060A), UIColor(hex: 0x5E121C), UIColor(hex: 0x7A1A26)])
        c.radial(r.p(0.5, 0.4), r.width * 0.5, [Palette.lamp.a(0.18), UIColor.clear], clip: velvet)
        drawDrawerFront(c, front, detailed: false)
    }

    // MARK: Door

    static func drawDoor(_ c: CGContext, _ r: CGRect) {
        let base = UIColor(hex: 0x64321A)
        Wood.fill(c, rectPath(r), base: base, seed: 401)
        let upper = r.sub(0.24, 0.05, 0.88, 0.46)
        let lower = r.sub(0.24, 0.55, 0.88, 0.95)
        Wood.raisedPanel(c, upper, base: base, seed: 402, bevel: r.width * 0.06)
        Wood.raisedPanel(c, lower, base: base, seed: 403, bevel: r.width * 0.06)
        // Mid rail moulding.
        c.fill(rectPath(r.sub(0.22, 0.495, 0.9, 0.5)), UIColor.black.a(0.3))
        c.fill(rectPath(r.sub(0.22, 0.5, 0.9, 0.504)), UIColor.white.a(0.08))
        // Lock backplate (the lever is a separate sprite).
        let plate = r.sub(0.065, 0.47, 0.155, 0.63)
        c.shadowed(CGSize(width: 1, height: 2), 3, UIColor.black.a(0.6)) { Brass.fillV(c, rrPath(plate, plate.width * 0.4)) }
        Brass.keyhole(c, plate.sub(0.25, 0.62, 0.75, 0.9))
        // Hinges on the right.
        for fy in [0.12, 0.84] as [CGFloat] {
            Brass.fillH(c, rectPath(r.sub(0.965, fy, 1.0, fy + 0.06)))
        }
        // Edge light: the lamp is to the left.
        c.fill(rectPath(r.sub(0, 0, 0.012, 1)), UIColor.white.a(0.14))
        c.hgrad(rectPath(r), [UIColor(hex: 0xFFB060).a(0.12), UIColor.clear, UIColor.black.a(0.3)])
        c.vgrad(rectPath(r), [UIColor.black.a(0.25), UIColor.clear, UIColor.black.a(0.3)])
    }

    static func drawHandle(_ c: CGContext, _ r: CGRect) {
        // Pivot (rose) on the left, lever pointing right.
        let rose = CGPoint(x: r.minX + r.height * 0.5, y: r.midY)
        let lever = rrPath(CGRect(x: rose.x, y: r.midY - r.height * 0.2, width: r.width - r.height * 0.5, height: r.height * 0.4), r.height * 0.2)
        c.shadowed(CGSize(width: 1, height: 2), 2, UIColor.black.a(0.6)) { Brass.fillV(c, lever) }
        Brass.knob(c, rose, r.height * 0.42)
    }

    // MARK: Keypad (room-sized)

    static func drawKeypad(_ c: CGContext, _ r: CGRect) {
        let plate = rrPath(r, r.width * 0.15)
        c.vgrad(plate, [UIColor(hex: 0x3A3E48), UIColor(hex: 0x23262E), UIColor(hex: 0x15171C)])
        c.stroke(rrPath(r.inset(1), r.width * 0.14), Palette.goldDark, max(1, r.width * 0.04))
        let screen = r.sub(0.18, 0.08, 0.82, 0.22)
        c.fill(rrPath(screen, 2), UIColor(hex: 0x0A0C10))
        for row in 0..<4 {
            for col in 0..<3 {
                let b = r.sub(0.16 + CGFloat(col) * 0.24, 0.3 + CGFloat(row) * 0.16, 0.34 + CGFloat(col) * 0.24, 0.42 + CGFloat(row) * 0.16)
                c.vgrad(rrPath(b, 1.5), [UIColor(hex: 0xD8DBE0), UIColor(hex: 0x9EA2AA)])
            }
        }
    }

    // MARK: Clock

    static func drawClock(_ c: CGContext, _ r: CGRect, hands: Bool = true) {
        let ctr = r.center
        let R = min(r.width, r.height) / 2
        c.radial(ctr, R, [UIColor(hex: 0x3A2414), UIColor(hex: 0x24150B), UIColor(hex: 0x120A05)], [0, 0.85, 1], clip: circlePath(ctr, R))
        c.stroke(circlePath(ctr, R * 0.9), Palette.gold, R * 0.035)
        c.radial(ctr - CGPoint(x: R * 0.1, y: R * 0.1), R * 0.9, [UIColor(hex: 0xF8EFD9), UIColor(hex: 0xE6D7B2), UIColor(hex: 0xC4AE84)], [0, 0.7, 1],
                 clip: circlePath(ctr, R * 0.87))
        for i in 0..<60 {
            let a = CGFloat(i) * .pi / 30
            let major = i % 5 == 0
            let r0 = R * (major ? 0.74 : 0.79), r1 = R * 0.83
            c.stroke(polyPath([CGPoint(x: ctr.x + cos(a) * r0, y: ctr.y + sin(a) * r0), CGPoint(x: ctr.x + cos(a) * r1, y: ctr.y + sin(a) * r1)], close: false),
                     Palette.ink, major ? R * 0.02 : R * 0.008)
        }
        let numerals = ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
        let f = Fonts.font(Fonts.title, R * 0.16)
        for (i, n) in numerals.enumerated() {
            let a = CGFloat(i) * .pi / 6 - .pi / 2
            let p = CGPoint(x: ctr.x + cos(a) * R * 0.6, y: ctr.y + sin(a) * R * 0.6)
            let s = n as NSString
            let attrs: [NSAttributedString.Key: Any] = [.font: f, .foregroundColor: Palette.ink, .kern: -0.5]
            let sz = s.size(withAttributes: attrs)
            c.saveGState()
            c.translateBy(x: p.x, y: p.y)
            c.rotate(by: a + .pi / 2)
            s.draw(at: CGPoint(x: -sz.width / 2, y: -sz.height / 2), withAttributes: attrs)
            c.restoreGState()
        }
        if hands {
            hand(c, ctr, angle: -.pi / 2 - .pi / 3 + 0.08, length: R * 0.42, width: R * 0.07)   // hour ~10
            hand(c, ctr, angle: -.pi / 2 + .pi / 3, length: R * 0.66, width: R * 0.05)          // minute ~10
        }
        Brass.knob(c, ctr, R * 0.06)
        // Glass reflection.
        c.saveGState()
        c.setBlendMode(.screen)
        c.radial(ctr - CGPoint(x: R * 0.35, y: R * 0.45), R * 0.6, [UIColor.white.a(0.22), UIColor.clear], clip: circlePath(ctr, R * 0.87))
        c.restoreGState()
    }

    private static func hand(_ c: CGContext, _ ctr: CGPoint, angle: CGFloat, length: CGFloat, width: CGFloat) {
        c.saveGState()
        c.translateBy(x: ctr.x, y: ctr.y)
        c.rotate(by: angle)
        let p = CGMutablePath()
        p.move(to: CGPoint(x: -length * 0.15, y: 0))
        p.addLine(to: CGPoint(x: length * 0.55, y: -width * 0.5))
        p.addQuadCurve(to: CGPoint(x: length * 0.75, y: 0), control: CGPoint(x: length * 0.72, y: -width * 1.4))
        p.addQuadCurve(to: CGPoint(x: length * 0.55, y: width * 0.5), control: CGPoint(x: length * 0.72, y: width * 1.4))
        p.closeSubpath()
        p.move(to: CGPoint(x: length * 0.75, y: -width * 0.15))
        p.addLine(to: CGPoint(x: length, y: 0))
        p.addLine(to: CGPoint(x: length * 0.75, y: width * 0.15))
        c.fill(p, Palette.ink)
        c.restoreGState()
    }

    // MARK: Painting

    struct PaintingMarks {
        static let sun = CGPoint(x: 0.8, y: 0.15)
        static let peak = CGPoint(x: 0.6, y: 0.36)
        static let water = CGPoint(x: 0.32, y: 0.73)
    }

    static func paintingCanvasRect(_ r: CGRect) -> CGRect {
        r.inset(min(r.width, r.height) * 0.085)
    }

    static func drawPainting(_ c: CGContext, _ r: CGRect) {
        let f = min(r.width, r.height) * 0.085
        let canvas = r.inset(f)
        // Frame.
        c.vgrad(rectPath(r), [Palette.goldLight, Palette.gold, Palette.goldDark, Palette.goldDeep])
        c.stroke(rectPath(r.inset(f * 0.12)), Palette.goldDeep.a(0.8), f * 0.08)
        c.stroke(rectPath(r.inset(f * 0.38)), Palette.goldLight.a(0.9), f * 0.18)
        c.stroke(rectPath(r.inset(f * 0.62)), Palette.goldDeep.a(0.7), f * 0.12)
        // Bead ornament.
        let beads = CGMutablePath()
        let br = f * 0.09
        var t: CGFloat = 0
        let inner = r.inset(f * 0.25)
        while t < 1 {
            for p in [lerp(inner.p(0, 0), inner.p(1, 0), t), lerp(inner.p(0, 1), inner.p(1, 1), t)] { beads.addEllipse(in: CGRect(x: p.x - br, y: p.y - br, width: br * 2, height: br * 2)) }
            t += 0.025
        }
        t = 0
        while t < 1 {
            for p in [lerp(inner.p(0, 0), inner.p(0, 1), t), lerp(inner.p(1, 0), inner.p(1, 1), t)] { beads.addEllipse(in: CGRect(x: p.x - br, y: p.y - br, width: br * 2, height: br * 2)) }
            t += 0.03
        }
        c.fill(beads, Palette.goldLight.a(0.55))
        for p in [r.p(0, 0), r.p(1, 0), r.p(0, 1), r.p(1, 1)] {
            let q = CGPoint(x: p.x == r.minX ? p.x + f * 0.5 : p.x - f * 0.5, y: p.y == r.minY ? p.y + f * 0.5 : p.y - f * 0.5)
            Brass.knob(c, q, f * 0.32)
        }
        c.fill(rectPath(canvas.inset(-2)), Palette.goldDeep)
        drawLandscape(c, canvas)
    }

    static func drawLandscape(_ c: CGContext, _ k: CGRect) {
        c.clipped(rectPath(k)) {
            let horizon: CGFloat = 0.6
            c.vgrad(rectPath(k.sub(0, 0, 1, horizon)), [UIColor(hex: 0x1C2C52), UIColor(hex: 0x36507E), UIColor(hex: 0x9C8A88), UIColor(hex: 0xE2AE72)], [0, 0.45, 0.8, 1])
            // Sun & glow.
            let sun = k.p(ObjectArt.PaintingMarks.sun.x, ObjectArt.PaintingMarks.sun.y)
            let su = min(k.width, k.height)
            c.radial(sun, su * 0.35, [UIColor(hex: 0xFFE9B8).a(0.7), UIColor(hex: 0xFFC77A).a(0.2), UIColor.clear])
            c.fill(circlePath(sun, su * 0.06), UIColor(hex: 0xFFF3D6))
            // Clouds.
            for (fx, fy, w) in [(0.2, 0.18, 0.28), (0.45, 0.1, 0.2), (0.62, 0.24, 0.22)] as [(CGFloat, CGFloat, CGFloat)] {
                c.fill(ellipsePath(CGRect(x: k.minX + (fx - w / 2) * k.width, y: k.minY + fy * k.height, width: w * k.width, height: 0.04 * k.height)), UIColor.white.a(0.12))
            }
            // Far mountains.
            let peak = ObjectArt.PaintingMarks.peak
            let far = polyPath([k.p(0, 0.5), k.p(0.1, 0.43), k.p(0.2, 0.47), k.p(0.34, 0.4), k.p(0.46, 0.47), k.p(peak.x, peak.y - 0.04),
                                k.p(0.73, 0.46), k.p(0.86, 0.41), k.p(1, 0.48), k.p(1, horizon), k.p(0, horizon)])
            c.vgrad(far, [UIColor(hex: 0x7686AE), UIColor(hex: 0x4A5A82), UIColor(hex: 0x37466C)])
            let snow = polyPath([k.p(peak.x, peak.y - 0.04), k.p(peak.x + 0.04, peak.y + 0.02), k.p(peak.x + 0.015, peak.y + 0.01),
                                 k.p(peak.x - 0.01, peak.y + 0.03), k.p(peak.x - 0.035, peak.y + 0.015)])
            c.fill(snow, UIColor(hex: 0xE8ECF4).a(0.85))
            // Mid hills.
            let mid = polyPath([k.p(0, 0.55), k.p(0.15, 0.5), k.p(0.3, 0.54), k.p(0.5, 0.52), k.p(0.7, 0.55), k.p(0.9, 0.51), k.p(1, 0.54), k.p(1, horizon), k.p(0, horizon)])
            c.fill(mid, UIColor(hex: 0x2A3A4E))
            // Lake.
            let lake = k.sub(0, horizon, 1, 0.88)
            c.vgrad(rectPath(lake), [UIColor(hex: 0xC9A27A), UIColor(hex: 0x5A6E8E), UIColor(hex: 0x263A5E)])
            c.saveGState()
            c.translateBy(x: 0, y: k.minY + horizon * k.height * 2)
            c.scaleBy(x: 1, y: -1)
            c.fill(far, UIColor(hex: 0x3A4A70).a(0.35))
            c.restoreGState()
            var rng = SeededRandom(501)
            for _ in 0..<26 {
                let y = k.minY + k.height * rng.range(horizon + 0.02, 0.86)
                let x = k.minX + k.width * rng.range(0.02, 0.85)
                c.stroke(polyPath([CGPoint(x: x, y: y), CGPoint(x: x + k.width * rng.range(0.05, 0.15), y: y)], close: false), UIColor.white.a(0.14), max(0.5, k.height * 0.004))
            }
            c.fill(rectPath(CGRect(x: sun.x - su * 0.03, y: k.minY + k.height * (horizon + 0.01), width: su * 0.06, height: k.height * 0.22)), UIColor(hex: 0xFFE4B0).a(0.25))
            // Pines.
            func pine(_ fx: CGFloat, _ fy: CGFloat, _ h: CGFloat, _ col: UIColor) {
                let base = k.p(fx, fy)
                let hh = h * k.height, ww = hh * 0.36
                let p = CGMutablePath()
                for tier in 0..<4 {
                    let tt = CGFloat(tier) / 4
                    let ty = base.y - hh * tt * 0.85
                    let tw = ww * (1 - tt * 0.7)
                    p.addLines(between: [CGPoint(x: base.x - tw / 2, y: ty), CGPoint(x: base.x, y: ty - hh * 0.4), CGPoint(x: base.x + tw / 2, y: ty)])
                    p.closeSubpath()
                }
                c.fill(p, col)
            }
            for (fx, h) in [(0.03, 0.3), (0.09, 0.22), (0.15, 0.26), (0.21, 0.17)] as [(CGFloat, CGFloat)] { pine(fx, 0.64, h, UIColor(hex: 0x14281E)) }
            for (fx, h) in [(0.86, 0.2), (0.92, 0.3), (0.97, 0.24)] as [(CGFloat, CGFloat)] { pine(fx, 0.64, h, UIColor(hex: 0x173022)) }
            // Shore & reeds.
            let shore = CGMutablePath()
            shore.move(to: k.p(0, 0.84))
            shore.addQuadCurve(to: k.p(1, 0.88), control: k.p(0.5, 0.8))
            shore.addLine(to: k.p(1, 1))
            shore.addLine(to: k.p(0, 1))
            shore.closeSubpath()
            c.vgrad(shore, [UIColor(hex: 0x2C3A22), UIColor(hex: 0x172012)])
            for _ in 0..<30 {
                let x = k.minX + k.width * rng.range(0, 1)
                let y = k.minY + k.height * rng.range(0.88, 0.98)
                c.stroke(polyPath([CGPoint(x: x, y: y), CGPoint(x: x + rng.range(-3, 3), y: y - k.height * rng.range(0.04, 0.09))], close: false), UIColor(hex: 0x3E5228).a(0.8), max(0.5, k.width * 0.004))
            }
            // Varnish warmth + inner shadow.
            c.fill(rectPath(k), UIColor(hex: 0xFFB060).a(0.06))
            c.radial(k.center, max(k.width, k.height) * 0.75, [UIColor.clear, UIColor.clear, UIColor.black.a(0.35)], [0, 0.6, 1])
        }
    }

    /// The hidden marks revealed by the brighter lamp: three glyphs joined by a sunbeam.
    static func drawPaintingMarks(_ c: CGContext, _ r: CGRect) {
        let k = paintingCanvasRect(r)
        let u = min(k.width, k.height)
        let s = k.p(PaintingMarks.sun.x, PaintingMarks.sun.y)
        let m = k.p(PaintingMarks.peak.x, PaintingMarks.peak.y + 0.04)
        let w = k.p(PaintingMarks.water.x, PaintingMarks.water.y)
        c.saveGState()
        c.setBlendMode(.screen)
        let beam = CGMutablePath()
        beam.move(to: s)
        beam.addLine(to: w)
        c.setShadow(offset: .zero, blur: u * 0.06, color: Palette.lamp.cgColor)
        c.stroke(beam, Palette.goldLight.a(0.35), u * 0.025)
        c.restoreGState()
        for (g, p, sz) in [(Glyph.sun, s, 0.2), (.mountain, m, 0.15), (.water, w, 0.16)] as [(Glyph, CGPoint, CGFloat)] {
            let gr = CGRect(x: p.x - u * sz / 2, y: p.y - u * sz / 2, width: u * sz, height: u * sz)
            GlyphArt.gilded(c, g, in: gr)
        }
    }

    // MARK: Small room decor

    static func drawSconce(_ c: CGContext, _ r: CGRect) {
        let plate = r.sub(0.3, 0.45, 0.7, 0.95)
        Brass.fillH(c, rrPath(plate, plate.width / 2))
        let arm = CGMutablePath()
        arm.move(to: r.p(0.5, 0.7))
        arm.addQuadCurve(to: r.p(0.5, 0.4), control: r.p(0.95, 0.6))
        c.stroke(arm, Palette.goldDark, r.width * 0.1)
        c.stroke(arm, Palette.gold, r.width * 0.05)
        let shade = polyPath([r.p(0.22, 0.05), r.p(0.78, 0.05), r.p(0.95, 0.4), r.p(0.05, 0.4)])
        c.hgrad(shade, [UIColor(hex: 0xD98E3E), UIColor(hex: 0xFFF0C8), UIColor(hex: 0xD98E3E)])
        c.stroke(shade, Palette.goldDark, 1)
    }

    static func drawPencilCup(_ c: CGContext, _ r: CGRect) {
        let colors: [UInt32] = [0x2E5A9A, 0xB8862E, 0x7A1F1A, 0x2E5A3A]
        for (i, col) in colors.enumerated() {
            let x = r.minX + r.width * (0.25 + CGFloat(i) * 0.16)
            let p = polyPath([CGPoint(x: x - 1.5, y: r.minY + r.height * 0.45), CGPoint(x: x + 1.5 + CGFloat(i - 1) * 2, y: r.minY + CGFloat(i % 2) * 6),
                              CGPoint(x: x + 3 + CGFloat(i - 1) * 2, y: r.minY + 2 + CGFloat(i % 2) * 6), CGPoint(x: x + 1.5, y: r.minY + r.height * 0.45)])
            c.fill(p, UIColor(hex: col))
        }
        let cup = r.sub(0.05, 0.42, 0.95, 1)
        c.hgrad(rrPath(cup, 3), [UIColor(hex: 0x1C2440), UIColor(hex: 0x3A4A7A), UIColor(hex: 0x141A30)])
        c.fill(rectPath(cup.sub(0, 0, 1, 0.08)), Palette.gold.a(0.7))
        c.fill(rectPath(cup.sub(0, 0.9, 1, 0.96)), Palette.gold.a(0.5))
    }

    static func drawShelfPlant(_ c: CGContext, _ r: CGRect) {
        // Pot sits at local y 148…208 (the bookshelf top); vines trail down the shelf's left side.
        let potTop: CGFloat = 150, potBottom: CGFloat = 208
        let pot = polyPath([CGPoint(x: r.minX + 70, y: potTop), CGPoint(x: r.minX + 160, y: potTop), CGPoint(x: r.minX + 150, y: potBottom), CGPoint(x: r.minX + 80, y: potBottom)])
        var rng = SeededRandom(611)
        func leaf(_ p: CGPoint, _ len: CGFloat, _ ang: CGFloat, _ shade: CGFloat) {
            c.saveGState()
            c.translateBy(x: p.x, y: p.y)
            c.rotate(by: ang)
            let l = CGMutablePath()
            l.move(to: .zero)
            l.addQuadCurve(to: CGPoint(x: len, y: 0), control: CGPoint(x: len * 0.45, y: -len * 0.5))
            l.addQuadCurve(to: .zero, control: CGPoint(x: len * 0.45, y: len * 0.5))
            let col = UIColor(hex: 0x2F6B33).mix(UIColor(hex: 0x173A1C), shade)
            c.hgrad(l, [col.darker(0.2), col.lighter(0.15), col])
            c.stroke(polyPath([CGPoint(x: len * 0.05, y: 0), CGPoint(x: len * 0.85, y: 0)], close: false), UIColor(hex: 0x9CC98A).a(0.35), max(0.6, len * 0.04))
            c.restoreGState()
        }
        // Trailing vines.
        for v in 0..<3 {
            let start = CGPoint(x: r.minX + 80 + CGFloat(v) * 10, y: potTop + 20)
            let vine = CGMutablePath()
            vine.move(to: start)
            let end = CGPoint(x: r.minX + 20 + CGFloat(v) * 16, y: r.maxY - CGFloat(v) * 60)
            vine.addCurve(to: end, control1: CGPoint(x: start.x - 60, y: start.y + 20), control2: CGPoint(x: end.x + 20, y: end.y - 120))
            c.stroke(vine, UIColor(hex: 0x24461F), 2)
            var t: CGFloat = 0.1
            while t < 1 {
                let p = CGPoint(x: lerp(start.x, end.x, t) - sin(t * 3) * 30, y: lerp(start.y, end.y, t))
                leaf(p, rng.range(16, 24), rng.range(0.6, 2.6), rng.range(0, 0.8))
                t += 0.11
            }
        }
        c.shadowed(CGSize(width: 0, height: 3), 5, UIColor.black.a(0.6)) { c.hgrad(pot, [UIColor(hex: 0x4A2A16), UIColor(hex: 0x8A5230), UIColor(hex: 0x3A2010)]) }
        c.fill(rectPath(CGRect(x: r.minX + 66, y: potTop - 4, width: 98, height: 10)), UIColor(hex: 0x6A3A1E))
        // Bushy top.
        for _ in 0..<34 {
            let p = CGPoint(x: r.minX + rng.range(70, 160), y: rng.range(potTop - 30, potTop + 2))
            leaf(p, rng.range(26, 46), rng.range(-2.9, -0.2), rng.range(0, 1))
        }
    }

    static func drawFloorPlant(_ c: CGContext, _ r: CGRect) {
        let pot = r.sub(0.22, 0.66, 0.84, 1.0)
        var rng = SeededRandom(621)
        // Big leaves.
        for i in 0..<14 {
            let base = r.p(0.53, 0.68)
            let ang = -CGFloat.pi / 2 + rng.range(-1.25, 1.25)
            let len = r.height * rng.range(0.32, 0.6)
            let tip = CGPoint(x: base.x + cos(ang) * len, y: base.y + sin(ang) * len)
            let stem = CGMutablePath()
            stem.move(to: base)
            stem.addQuadCurve(to: tip, control: CGPoint(x: base.x + cos(ang) * len * 0.3, y: base.y - len * 0.6))
            c.stroke(stem, UIColor(hex: 0x2A4A1E), 3)
            c.saveGState()
            c.translateBy(x: tip.x, y: tip.y)
            c.rotate(by: ang + rng.range(-0.5, 0.5))
            let l = r.width * rng.range(0.28, 0.4)
            let leaf = CGMutablePath()
            leaf.move(to: CGPoint(x: -l * 0.2, y: 0))
            leaf.addCurve(to: CGPoint(x: l, y: 0), control1: CGPoint(x: l * 0.1, y: -l * 0.45), control2: CGPoint(x: l * 0.7, y: -l * 0.25))
            leaf.addCurve(to: CGPoint(x: -l * 0.2, y: 0), control1: CGPoint(x: l * 0.7, y: l * 0.25), control2: CGPoint(x: l * 0.1, y: l * 0.45))
            let col = UIColor(hex: 0x2E6A2E).mix(UIColor(hex: 0x123A18), CGFloat(i % 3) * 0.3 + rng.range(0, 0.2))
            c.linear(leaf, [col.lighter(0.18), col, col.darker(0.35)], CGPoint(x: 0, y: -l * 0.4), CGPoint(x: 0, y: l * 0.4))
            c.stroke(polyPath([CGPoint(x: -l * 0.1, y: 0), CGPoint(x: l * 0.9, y: 0)], close: false), UIColor(hex: 0xA6D08C).a(0.4), 1.4)
            c.restoreGState()
        }
        // Stone pot.
        let potPath = CGMutablePath()
        potPath.move(to: pot.p(0, 0.08))
        potPath.addLine(to: pot.p(1, 0.08))
        potPath.addLine(to: pot.p(0.86, 1))
        potPath.addLine(to: pot.p(0.14, 1))
        potPath.closeSubpath()
        c.shadowed(CGSize(width: -6, height: 6), 14, UIColor.black.a(0.7)) {
            c.hgrad(potPath, [UIColor(hex: 0x4A4C52), UIColor(hex: 0x9A9CA2), UIColor(hex: 0x6A6C72), UIColor(hex: 0x2A2C30)], [0, 0.3, 0.6, 1])
        }
        c.hgrad(rrPath(pot.sub(-0.03, 0, 1.03, 0.12), 4), [UIColor(hex: 0x5A5C62), UIColor(hex: 0xB0B2B8), UIColor(hex: 0x3A3C40)])
        c.radial(pot.p(0.2, 0.3), pot.width * 0.6, [Palette.lamp.a(0.2), UIColor.clear], clip: potPath)
    }

    // MARK: Inventory items

    static func drawKey(_ c: CGContext, _ r: CGRect) {
        // Horizontal key: clover bow on the left, bit on the right.
        let h = r.height
        let bowC = CGPoint(x: r.minX + h * 0.42, y: r.midY)
        let ring = CGMutablePath()
        for (dx, dy) in [(0.0, -0.2), (0.0, 0.2), (-0.2, 0.0)] as [(CGFloat, CGFloat)] {
            ring.addEllipse(in: CGRect(x: bowC.x + dx * h - h * 0.2, y: bowC.y + dy * h - h * 0.2, width: h * 0.4, height: h * 0.4))
        }
        ring.addEllipse(in: CGRect(x: bowC.x - h * 0.22, y: bowC.y - h * 0.22, width: h * 0.44, height: h * 0.44))
        let shaft = rrPath(CGRect(x: bowC.x + h * 0.15, y: r.midY - h * 0.06, width: r.width - h * 0.75, height: h * 0.12), h * 0.05)
        let bit = CGMutablePath()
        let bx = r.maxX - h * 0.42
        bit.addRect(CGRect(x: bx, y: r.midY, width: h * 0.1, height: h * 0.32))
        bit.addRect(CGRect(x: bx + h * 0.16, y: r.midY, width: h * 0.1, height: h * 0.24))
        bit.addRect(CGRect(x: bx, y: r.midY + h * 0.22, width: h * 0.26, height: h * 0.1))
        let collar = CGMutablePath()
        collar.addRect(CGRect(x: bowC.x + h * 0.3, y: r.midY - h * 0.11, width: h * 0.06, height: h * 0.22))
        collar.addRect(CGRect(x: bowC.x + h * 0.42, y: r.midY - h * 0.09, width: h * 0.05, height: h * 0.18))
        let all = CGMutablePath()
        all.addPath(ring); all.addPath(shaft); all.addPath(bit); all.addPath(collar)
        c.shadowed(CGSize(width: 0, height: h * 0.04), h * 0.06, UIColor.black.a(0.6)) { c.fill(all, Palette.goldDark) }
        c.vgrad(all, [Palette.goldLight, Palette.gold, Palette.goldDark, Palette.goldDeep])
        c.stroke(all, Palette.goldDeep.a(0.8), max(0.6, h * 0.018))
        c.fill(circlePath(bowC, h * 0.09), Palette.goldDeep)
        c.fill(circlePath(bowC - CGPoint(x: h * 0.08, y: h * 0.12), h * 0.035), UIColor.white.a(0.7))
    }

    static func drawNote(_ c: CGContext, _ r: CGRect, withText: Bool) {
        let p = polyPath([r.p(0.04, 0.03), r.p(0.97, 0.0), r.p(0.95, 0.97), r.p(0.02, 1.0)])
        c.shadowed(CGSize(width: 0, height: r.height * 0.02), r.height * 0.04, UIColor.black.a(0.55)) { c.fill(p, UIColor(hex: 0xE6D2A2)) }
        c.radial(r.center, max(r.width, r.height) * 0.7, [UIColor(hex: 0xF2E2BA), UIColor(hex: 0xDCC290), UIColor(hex: 0xB8955C)], [0, 0.6, 1], clip: p)
        c.stroke(polyPath([r.p(0.03, 0.5), r.p(0.96, 0.48)], close: false), UIColor(hex: 0x8A6A3A).a(0.3), max(0.6, r.height * 0.008))
        let u = min(r.width, r.height)
        let g = CGRect(x: r.midX - u * 0.2, y: r.minY + r.height * (withText ? 0.14 : 0.18), width: u * 0.4, height: u * 0.4)
        GlyphArt.draw(c, .sun, in: g, color: Palette.ink.a(0.85), width: u * 0.035)
        let ax = r.midX, ay0 = g.maxY + u * 0.06, ay1 = ay0 + u * (withText ? 0.16 : 0.22)
        let arrow = CGMutablePath()
        arrow.move(to: CGPoint(x: ax, y: ay0)); arrow.addLine(to: CGPoint(x: ax, y: ay1))
        arrow.move(to: CGPoint(x: ax - u * 0.07, y: ay1 - u * 0.07)); arrow.addLine(to: CGPoint(x: ax, y: ay1)); arrow.addLine(to: CGPoint(x: ax + u * 0.07, y: ay1 - u * 0.07))
        c.stroke(arrow, Palette.ink.a(0.85), u * 0.03)
        if withText {
            let s = "As the light falls." as NSString
            let ps = NSMutableParagraphStyle(); ps.alignment = .center
            let attrs: [NSAttributedString.Key: Any] = [.font: Fonts.font(Fonts.italic, u * 0.1), .foregroundColor: Palette.ink.a(0.85), .paragraphStyle: ps]
            s.draw(in: CGRect(x: r.minX + r.width * 0.06, y: ay1 + u * 0.05, width: r.width * 0.88, height: u * 0.2), withAttributes: attrs)
        }
    }

    static func drawCard(_ c: CGContext, _ r: CGRect) {
        let p = rrPath(r, min(r.width, r.height) * 0.06)
        c.shadowed(CGSize(width: 0, height: r.height * 0.03), r.height * 0.06, UIColor.black.a(0.6)) { c.fill(p, Palette.navy) }
        c.vgrad(p, [UIColor(hex: 0x24305A), UIColor(hex: 0x141B34)])
        c.stroke(rrPath(r.inset(r.height * 0.05), min(r.width, r.height) * 0.04), Palette.gold, max(0.8, r.height * 0.02))
        c.stroke(rrPath(r.inset(r.height * 0.09), min(r.width, r.height) * 0.03), Palette.goldDark.a(0.7), max(0.5, r.height * 0.008))
        let n = PuzzleData.cardGlyphs.count
        let cell = (r.width * 0.84) / CGFloat(n)
        let gs = min(cell * 0.78, r.height * 0.5)
        for (i, g) in PuzzleData.cardGlyphs.enumerated() {
            let cx = r.minX + r.width * 0.08 + cell * (CGFloat(i) + 0.5)
            GlyphArt.gilded(c, g, in: CGRect(x: cx - gs / 2, y: r.midY - gs / 2, width: gs, height: gs), glow: false)
        }
    }

    // MARK: Inspection shelf backdrop

    static func drawShelfBackdrop(_ c: CGContext, _ r: CGRect, boardYs: [CGFloat], boardH: CGFloat) {
        Wood.fill(c, rectPath(r), base: UIColor(hex: 0x2A150A), seed: 701)
        c.vgrad(rectPath(r), [UIColor.black.a(0.5), UIColor.black.a(0.1), UIColor.black.a(0.4)])
        for (i, y) in boardYs.enumerated() {
            let board = CGRect(x: r.minX, y: y, width: r.width, height: boardH)
            c.vgrad(rectPath(CGRect(x: r.minX, y: y - 26, width: r.width, height: 26)), [UIColor.clear, UIColor.black.a(0.35)])
            Wood.fill(c, rectPath(board), base: UIColor(hex: 0x6A3417), seed: UInt64(710 + i), vertical: false)
            c.fill(rectPath(CGRect(x: r.minX, y: y, width: r.width, height: 2)), UIColor.white.a(0.18))
            c.fill(rectPath(CGRect(x: r.minX, y: board.maxY - 3, width: r.width, height: 3)), UIColor.black.a(0.45))
        }
        c.radial(r.p(0.85, 0.2), r.width * 0.9, [Palette.lamp.a(0.12), UIColor.clear])
    }
}
