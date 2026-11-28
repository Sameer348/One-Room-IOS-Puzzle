import CoreGraphics

/// The "warm light through an opening door" emblem, used for the App Icon and the menu.
/// Pure CoreGraphics (y-up) so the same code also runs in Tools/make_icon.swift on macOS.
enum EmblemArt {
    private static func col(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
        CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: a)
    }

    private static func grad(_ colors: [CGColor], _ locs: [CGFloat]) -> CGGradient {
        CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors as CFArray, locations: locs)!
    }

    private static func poly(_ pts: [CGPoint]) -> CGPath {
        let p = CGMutablePath()
        p.addLines(between: pts)
        p.closeSubpath()
        return p
    }

    /// Draws into a square of side `s` with origin at bottom-left (CoreGraphics native space).
    /// `framed` adds the gold rounded border used in-game; the App Icon is unframed (iOS masks it).
    static func draw(_ c: CGContext, size s: CGFloat, framed: Bool) {
        func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }
        let full = CGRect(x: 0, y: 0, width: s, height: s)
        let corner = s * 0.2
        c.saveGState()
        if framed {
            c.addPath(CGPath(roundedRect: full.insetBy(dx: s * 0.02, dy: s * 0.02), cornerWidth: corner, cornerHeight: corner, transform: nil))
            c.clip()
        }
        // Background: dark navy room.
        c.drawRadialGradient(grad([col(0x26345E), col(0x141C36), col(0x070A14)], [0, 0.55, 1]),
                             startCenter: P(0.5, 0.55), startRadius: 0, endCenter: P(0.5, 0.55), endRadius: s * 0.78, options: [.drawsAfterEndLocation])
        // Floor.
        c.addRect(CGRect(x: 0, y: 0, width: s, height: s * 0.16))
        c.setFillColor(col(0x1A0F08))
        c.fillPath()

        let frame = CGRect(x: s * 0.27, y: s * 0.16, width: s * 0.46, height: s * 0.7)
        let opening = frame.insetBy(dx: s * 0.035, dy: 0).offsetBy(dx: 0, dy: -s * 0.0)
        let openRect = CGRect(x: opening.minX, y: frame.minY, width: opening.width, height: frame.height - s * 0.035)

        // Light spilling onto the floor.
        c.saveGState()
        c.addPath(poly([P(0.44, 0.16), P(0.70, 0.16), P(0.98, 0.0), P(0.30, 0.0)]))
        c.clip()
        c.drawLinearGradient(grad([col(0xFFD27A, 0.75), col(0xFFB04A, 0.0)], [0, 1]), start: P(0.5, 0.16), end: P(0.6, 0.0), options: [])
        c.restoreGState()

        // Halo behind the doorway.
        c.drawRadialGradient(grad([col(0xFFC56A, 0.55), col(0xFF9A3A, 0.0)], [0, 1]),
                             startCenter: P(0.56, 0.5), startRadius: 0, endCenter: P(0.56, 0.5), endRadius: s * 0.5, options: [])

        // Door frame (casing).
        c.addRect(frame)
        c.setFillColor(col(0x3E1E0C))
        c.fillPath()
        c.saveGState()
        c.addRect(frame)
        c.clip()
        c.drawLinearGradient(grad([col(0x7A4220), col(0x4A240F), col(0x2E1608)], [0, 0.5, 1]), start: P(0.27, 0.5), end: P(0.73, 0.5), options: [])
        c.restoreGState()

        // Bright opening.
        c.saveGState()
        c.addRect(openRect)
        c.clip()
        c.drawRadialGradient(grad([col(0xFFFBEA), col(0xFFE2A0), col(0xFFB24A), col(0xD9701E)], [0, 0.3, 0.7, 1]),
                             startCenter: P(0.6, 0.45), startRadius: 0, endCenter: P(0.6, 0.45), endRadius: s * 0.5, options: [.drawsAfterEndLocation])
        c.restoreGState()

        // Door leaf swung inward (toward the viewer's left), seen in perspective.
        let hingeX = openRect.minX
        let leaf = poly([CGPoint(x: hingeX, y: openRect.minY), CGPoint(x: hingeX, y: openRect.maxY),
                         P(0.5, openRect.maxY / s + 0.03), P(0.5, openRect.minY / s - 0.035)])
        c.saveGState()
        c.setShadow(offset: CGSize(width: s * 0.015, height: 0), blur: s * 0.03, color: col(0x000000, 0.6))
        c.addPath(leaf)
        c.setFillColor(col(0x5A2C12))
        c.fillPath()
        c.restoreGState()
        c.saveGState()
        c.addPath(leaf)
        c.clip()
        c.drawLinearGradient(grad([col(0x3A1A0A), col(0x7A4220), col(0xB06A34)], [0, 0.7, 1]), start: CGPoint(x: hingeX, y: 0), end: P(0.5, 0), options: [])
        // Panels on the leaf.
        for (y0, y1) in [(0.5, 0.78), (0.22, 0.44)] as [(CGFloat, CGFloat)] {
            let panel = poly([P(0.345, y0), P(0.345, y1), P(0.47, y1 + 0.012), P(0.47, y0 - 0.012)])
            c.addPath(panel)
            c.setStrokeColor(col(0x2A1206, 0.7))
            c.setLineWidth(s * 0.008)
            c.strokePath()
        }
        c.restoreGState()
        // Light edge on the leaf.
        c.move(to: P(0.5, openRect.minY / s - 0.035))
        c.addLine(to: P(0.5, openRect.maxY / s + 0.03))
        c.setStrokeColor(col(0xFFD58A, 0.9))
        c.setLineWidth(s * 0.008)
        c.strokePath()

        // Keyhole in the door leaf with light shining through it.
        let kc = P(0.405, 0.5)
        let kr = s * 0.032
        c.saveGState()
        c.setShadow(offset: .zero, blur: s * 0.03, color: col(0xFFD27A, 0.95))
        c.setFillColor(col(0xFFF0C4))
        c.addEllipse(in: CGRect(x: kc.x - kr, y: kc.y - kr, width: kr * 2, height: kr * 2))
        c.fillPath()
        c.addPath(poly([CGPoint(x: kc.x - kr * 0.45, y: kc.y), CGPoint(x: kc.x + kr * 0.45, y: kc.y),
                        CGPoint(x: kc.x + kr * 0.8, y: kc.y - kr * 2.8), CGPoint(x: kc.x - kr * 0.8, y: kc.y - kr * 2.8)]))
        c.fillPath()
        c.restoreGState()

        // Lintel highlight.
        c.addRect(CGRect(x: frame.minX - s * 0.02, y: frame.maxY, width: frame.width + s * 0.04, height: s * 0.03))
        c.setFillColor(col(0x6A361A))
        c.fillPath()

        c.restoreGState()

        if framed {
            let border = CGPath(roundedRect: full.insetBy(dx: s * 0.025, dy: s * 0.025), cornerWidth: corner, cornerHeight: corner, transform: nil)
            let stroke = border.copy(strokingWithWidth: s * 0.03, lineCap: .round, lineJoin: .round, miterLimit: 10)
            c.saveGState()
            c.setShadow(offset: .zero, blur: s * 0.05, color: col(0xFFC567, 0.6))
            c.addPath(stroke)
            c.clip()
            c.drawLinearGradient(grad([col(0xFBE3A4), col(0xE3B866), col(0x9A6B2C), col(0xE3B866), col(0xFBE3A4)], [0, 0.3, 0.5, 0.7, 1]),
                                 start: P(0, 1), end: P(1, 0), options: [])
            c.restoreGState()
        }
    }
}
