import UIKit
import SpriteKit

/// World layout of the room in y-up "room units" (1000 × 1500). The camera fits this to any iPhone.
enum RoomLayout {
    static let size = CGSize(width: 1000, height: 1500)
    static let margin = CGSize(width: 140, height: 120)
    static var canvas: CGSize { CGSize(width: size.width + margin.width * 2, height: size.height + margin.height * 2) }
    static let floorLine: CGFloat = 400

    static let bookshelf = CGRect(x: 22, y: 392, width: 272, height: 790)
    static let shelfPlant = CGRect(x: 34, y: 960, width: 230, height: 430)
    static let painting = CGRect(x: 330, y: 1050, width: 300, height: 236)
    static let sconce = CGRect(x: 643, y: 1110, width: 40, height: 120)
    static let clock = CGRect(x: 744, y: 1092, width: 184, height: 184)
    static let doorLeaf = CGRect(x: 712, y: 400, width: 226, height: 600)
    static let keypad = CGRect(x: 640, y: 680, width: 40, height: 84)
    static let desk = CGRect(x: 298, y: 392, width: 336, height: 252)
    static let drawer = CGRect(x: 416, y: 574, width: 100, height: 44)
    static let lamp = CGRect(x: 322, y: 638, width: 120, height: 270)
    static let box = CGRect(x: 514, y: 640, width: 112, height: 84)
    static let pencilCup = CGRect(x: 468, y: 640, width: 30, height: 62)
    static let rug = CGRect(x: 130, y: 60, width: 740, height: 280)
    static let floorPlant = CGRect(x: 826, y: 6, width: 184, height: 420)

    static var lampLight: CGPoint { CGPoint(x: lamp.midX, y: lamp.minY + lamp.height * 0.72) }

    /// World (y-up) rect → background canvas (y-down) rect.
    static func cv(_ r: CGRect) -> CGRect {
        CGRect(x: r.minX + margin.width, y: margin.height + size.height - r.maxY, width: r.width, height: r.height)
    }
    static func cv(_ p: CGPoint) -> CGPoint {
        CGPoint(x: p.x + margin.width, y: margin.height + size.height - p.y)
    }
}

enum RoomArt {
    // MARK: Background (wall, wainscot, floor, door casing, baked light and shadows)

    static func background(scale: CGFloat) -> SKTexture {
        TextureFactory.make("room.bg", size: RoomLayout.canvas, scale: scale) { c, r in drawBackground(c, r) }
    }

    static func drawBackground(_ c: CGContext, _ r: CGRect) {
        let L = RoomLayout.self
        let floorY = L.cv(CGPoint(x: 0, y: L.floorLine)).y          // canvas y of wall/floor line
        let wall = CGRect(x: 0, y: 0, width: r.width, height: floorY)

        // Wall: deep navy, slightly lighter around the middle.
        c.vgrad(rectPath(wall), [UIColor(hex: 0x0C1224), UIColor(hex: 0x18223F), UIColor(hex: 0x223058), UIColor(hex: 0x1B2546)],
                [0, 0.25, 0.62, 1])

        // Wallpaper: faint vertical stripes and a small diamond lattice.
        var rng = SeededRandom(11)
        var x: CGFloat = 0
        while x < r.width {
            c.fill(rectPath(CGRect(x: x, y: 0, width: 14, height: floorY)), UIColor.white.a(0.018))
            c.fill(rectPath(CGRect(x: x + 17, y: 0, width: 1.2, height: floorY)), UIColor.black.a(0.12))
            x += 38
        }
        let lattice = CGMutablePath()
        var ly: CGFloat = 60
        var row = 0
        while ly < floorY - 260 {
            var lx: CGFloat = row % 2 == 0 ? 0 : 38
            while lx < r.width {
                lattice.addLines(between: [CGPoint(x: lx, y: ly - 7), CGPoint(x: lx + 5, y: ly), CGPoint(x: lx, y: ly + 7), CGPoint(x: lx - 5, y: ly)])
                lattice.closeSubpath()
                lx += 76
            }
            ly += 48
            row += 1
        }
        c.fill(lattice, UIColor(hex: 0x3A4A7A).a(0.16))
        for _ in 0..<2600 {
            let px = rng.range(0, r.width), py = rng.range(0, floorY)
            c.fill(rectPath(CGRect(x: px, y: py, width: 1.6, height: 1.6)), (rng.chance(0.5) ? UIColor.white : UIColor.black).a(rng.range(0.02, 0.05)))
        }

        // Ceiling shadow + crown moulding.
        c.vgrad(rectPath(CGRect(x: 0, y: 0, width: r.width, height: 90)), [UIColor(hex: 0x05080F), UIColor(hex: 0x0C1224).a(0)])
        let crown = CGRect(x: 0, y: 60, width: r.width, height: 30)
        c.vgrad(rectPath(crown), [UIColor(hex: 0x10162C), UIColor(hex: 0x26315A), UIColor(hex: 0x141B33)])
        c.fill(rectPath(CGRect(x: 0, y: crown.maxY, width: r.width, height: 2)), Palette.goldDark.a(0.45))
        c.fill(rectPath(CGRect(x: 0, y: crown.minY + 8, width: r.width, height: 1.2)), Palette.gold.a(0.18))

        // Wainscot panels + chair rail.
        let railTop = L.cv(CGPoint(x: 0, y: 662)).y
        let wainTop = railTop + 16
        let baseTop = L.cv(CGPoint(x: 0, y: 432)).y
        c.vgrad(rectPath(CGRect(x: 0, y: railTop, width: r.width, height: baseTop - railTop)),
                [UIColor(hex: 0x141C36), UIColor(hex: 0x10172D)])
        var px: CGFloat = 8
        while px < r.width {
            let pr = CGRect(x: px, y: wainTop + 16, width: 132, height: baseTop - wainTop - 32)
            c.fill(rectPath(pr.inset(-3)), UIColor.black.a(0.25))
            c.vgrad(rectPath(pr), [UIColor(hex: 0x1B2546), UIColor(hex: 0x141C37)])
            c.stroke(rectPath(pr.inset(5)), UIColor.white.a(0.05), 1.4)
            c.stroke(polyPath([CGPoint(x: pr.minX, y: pr.maxY), CGPoint(x: pr.maxX, y: pr.maxY), CGPoint(x: pr.maxX, y: pr.minY)], close: false), UIColor.white.a(0.06), 1.5)
            px += 148
        }
        c.vgrad(rectPath(CGRect(x: 0, y: railTop, width: r.width, height: 16)),
                [UIColor(hex: 0x2D3A66), UIColor(hex: 0x1A2342), UIColor(hex: 0x0E1428)])
        c.fill(rectPath(CGRect(x: 0, y: railTop + 2, width: r.width, height: 1.4)), Palette.gold.a(0.22))

        // Baseboard.
        let base = CGRect(x: 0, y: baseTop, width: r.width, height: floorY - baseTop)
        Wood.fill(c, rectPath(base), base: UIColor(hex: 0x3A1D0D), seed: 21, vertical: false)
        c.fill(rectPath(CGRect(x: 0, y: baseTop, width: r.width, height: 3)), UIColor(hex: 0x7A4422).a(0.7))
        c.vgrad(rectPath(base), [UIColor.black.a(0), UIColor.black.a(0.35)])

        drawFloor(c, r, floorY: floorY)
        drawDoorCasing(c)
        drawShadows(c)
        drawLightPools(c, r, floorY: floorY)

        // Corner vignette baked in (a dynamic one sits on top as well).
        c.radial(CGPoint(x: r.midX, y: r.midY * 0.95), max(r.width, r.height) * 0.75,
                 [UIColor.black.a(0), UIColor.black.a(0), UIColor.black.a(0.55)], [0, 0.55, 1])
    }

    private static func drawFloor(_ c: CGContext, _ r: CGRect, floorY: CGFloat) {
        let floor = CGRect(x: 0, y: floorY, width: r.width, height: r.height - floorY)
        c.fill(rectPath(floor), UIColor(hex: 0x3B1F0E))
        let vp = CGPoint(x: r.midX, y: floorY - 1100)
        let ratio = (floorY - vp.y) / (r.height - vp.y)
        var rng = SeededRandom(33)
        let plankW: CGFloat = 92
        for i in -16...16 {
            let bx0 = r.midX + CGFloat(i) * plankW - plankW / 2
            let bx1 = bx0 + plankW
            let tx0 = vp.x + (bx0 - vp.x) * ratio
            let tx1 = vp.x + (bx1 - vp.x) * ratio
            let tone = UIColor(hex: 0x5A2F15).mix(UIColor(hex: rng.chance(0.5) ? 0x6E3A1A : 0x46240F), rng.range(0.2, 0.7))
            let plank = polyPath([CGPoint(x: tx0, y: floorY), CGPoint(x: tx1, y: floorY), CGPoint(x: bx1, y: r.height), CGPoint(x: bx0, y: r.height)])
            c.fill(plank, tone)
            c.clipped(plank) {
                for _ in 0..<7 {
                    let f = rng.range(0.05, 0.95)
                    let g = polyPath([CGPoint(x: lerp(tx0, tx1, f), y: floorY), CGPoint(x: lerp(bx0, bx1, f + rng.range(-0.04, 0.04)), y: r.height)], close: false)
                    c.stroke(g, tone.darker(0.5).a(rng.range(0.12, 0.3)), rng.range(0.5, 1.3))
                }
                // Staggered butt joints.
                var y = floorY + rng.range(20, 140)
                while y < r.height {
                    let t = (y - floorY) / (r.height - floorY)
                    let xa = lerp(tx0, bx0, t), xb = lerp(tx1, bx1, t)
                    c.stroke(polyPath([CGPoint(x: xa, y: y), CGPoint(x: xb, y: y)], close: false), UIColor.black.a(0.45), 1.2 + t)
                    y += rng.range(150, 320) * (0.4 + t)
                }
            }
            c.stroke(polyPath([CGPoint(x: tx0, y: floorY), CGPoint(x: bx0, y: r.height)], close: false), UIColor.black.a(0.55), 1.6)
        }
        // Darker where the floor meets the wall, gloss toward the front.
        c.vgrad(rectPath(floor), [UIColor.black.a(0.55), UIColor.black.a(0.15), UIColor.black.a(0.0), UIColor.black.a(0.35)], [0, 0.25, 0.6, 1])
    }

    private static func drawDoorCasing(_ c: CGContext) {
        let L = RoomLayout.self
        let leaf = L.cv(L.doorLeaf)
        // Doorway (hidden behind the door until it opens).
        c.fill(rectPath(leaf.inset(-2)), UIColor(hex: 0x080504))
        let casingW: CGFloat = 26
        let outer = CGRect(x: leaf.minX - casingW, y: leaf.minY - casingW, width: leaf.width + casingW * 2, height: leaf.height + casingW)
        c.shadowed(CGSize(width: 6, height: 10), 22, UIColor.black.a(0.7)) {
            c.fill(rectPath(outer), UIColor(hex: 0x3A1C0C))
        }
        let left = CGRect(x: outer.minX, y: outer.minY, width: casingW, height: outer.height)
        let right = CGRect(x: leaf.maxX, y: outer.minY, width: casingW, height: outer.height)
        Wood.fill(c, rectPath(left), base: UIColor(hex: 0x5C2E14), seed: 41)
        Wood.fill(c, rectPath(right), base: UIColor(hex: 0x4A250F), seed: 42)
        let top = CGRect(x: outer.minX, y: outer.minY, width: outer.width, height: casingW)
        Wood.fill(c, rectPath(top), base: UIColor(hex: 0x5A2D13), seed: 43, vertical: false)
        for rr in [left, right] {
            c.stroke(rectPath(rr.inset(5)), UIColor.black.a(0.3), 1.5)
            c.fill(rectPath(CGRect(x: rr.minX + 2, y: rr.minY, width: 2, height: rr.height)), UIColor.white.a(0.1))
        }
        // Lintel cap.
        let cap = CGRect(x: outer.minX - 12, y: outer.minY - 22, width: outer.width + 24, height: 22)
        Wood.fill(c, rectPath(cap), base: UIColor(hex: 0x66341A), seed: 44, vertical: false)
        c.fill(rectPath(CGRect(x: cap.minX, y: cap.minY, width: cap.width, height: 3)), UIColor.white.a(0.12))
        c.fill(rectPath(CGRect(x: cap.minX, y: cap.maxY - 4, width: cap.width, height: 4)), UIColor.black.a(0.35))
        // Inner reveal shadow.
        c.stroke(rectPath(leaf.inset(-1)), UIColor.black.a(0.6), 3)
        // Door threshold.
        let sill = CGRect(x: outer.minX - 4, y: leaf.maxY - 4, width: outer.width + 8, height: 10)
        c.vgrad(rectPath(sill), [UIColor(hex: 0x7A4826), UIColor(hex: 0x3A1D0C)])
    }

    /// Soft contact/drop shadows behind furniture so objects sit in the room.
    private static func drawShadows(_ c: CGContext) {
        let L = RoomLayout.self
        func drop(_ r: CGRect, _ off: CGSize, _ blur: CGFloat, _ alpha: CGFloat, round: Bool = false) {
            c.shadowed(off, blur, UIColor.black.a(alpha)) {
                c.fill(round ? ellipsePath(r) : rectPath(r), UIColor(hex: 0x05070D))
            }
        }
        drop(L.cv(L.bookshelf).insetBy(dx: 6, dy: 4), CGSize(width: -10, height: 8), 26, 0.75)
        drop(L.cv(L.painting).inset(6), CGSize(width: 6, height: 12), 18, 0.7)
        drop(L.cv(L.clock).inset(10), CGSize(width: 8, height: 10), 16, 0.7, round: true)
        drop(L.cv(L.desk).insetBy(dx: 10, dy: 30), CGSize(width: 0, height: 6), 24, 0.6)
        drop(L.cv(L.keypad).inset(3), CGSize(width: 3, height: 5), 6, 0.7)
        // Floor contact shadows.
        let deskFloor = L.cv(CGRect(x: L.desk.minX - 10, y: L.desk.minY - 30, width: L.desk.width + 20, height: 40))
        c.ellipticalRadial(deskFloor.center, deskFloor.width * 0.55, deskFloor.height * 0.6, [UIColor.black.a(0.6), UIColor.black.a(0)])
        let shelfFloor = L.cv(CGRect(x: L.bookshelf.minX - 10, y: L.bookshelf.minY - 30, width: L.bookshelf.width + 20, height: 40))
        c.ellipticalRadial(shelfFloor.center, shelfFloor.width * 0.55, shelfFloor.height * 0.6, [UIColor.black.a(0.6), UIColor.black.a(0)])
    }

    /// Warm lamp + sconce light baked into the wall and floor.
    private static func drawLightPools(_ c: CGContext, _ r: CGRect, floorY: CGFloat) {
        let L = RoomLayout.self
        let lamp = L.cv(L.lampLight)
        c.saveGState()
        c.setBlendMode(.screen)
        c.radial(lamp, 620, [Palette.lamp.a(0.42), UIColor(hex: 0xFFA850).a(0.2), UIColor(hex: 0xFF9A40).a(0.07), UIColor.clear], [0, 0.25, 0.6, 1])
        let sconce = L.cv(CGPoint(x: L.sconce.midX, y: L.sconce.maxY - 20))
        c.radial(sconce, 260, [Palette.lamp.a(0.35), Palette.lamp.a(0.1), UIColor.clear], [0, 0.35, 1])
        c.ellipticalRadial(CGPoint(x: lamp.x + 60, y: floorY + 160), 480, 170, [Palette.lamp.a(0.22), Palette.lamp.a(0)])
        c.restoreGState()
    }

    // MARK: Bookshelf (room version)

    static func bookshelf(scale: CGFloat) -> SKTexture {
        TextureFactory.make("room.bookshelf", size: RoomLayout.bookshelf.size, scale: scale) { c, r in drawBookshelf(c, r) }
    }

    static func drawBookshelf(_ c: CGContext, _ r: CGRect) {
        let woodBase = UIColor(hex: 0x6A3417)
        let crownH: CGFloat = 34, plinth: CGFloat = 40, side: CGFloat = 16
        let inner = CGRect(x: side, y: crownH, width: r.width - side * 2, height: r.height - crownH - plinth)
        // Back panel.
        c.vgrad(rectPath(inner), [UIColor(hex: 0x1A0D06), UIColor(hex: 0x2E170B), UIColor(hex: 0x23120A)])
        Wood.fill(c, rectPath(inner), base: UIColor(hex: 0x2E170B), seed: 51, grain: 0.6)
        // Shelves & books.
        let shelfYs: [CGFloat] = [crownH, 178, 322, 466, 610, r.height - plinth]
        var rng = SeededRandom(77)
        let colors: [UInt32] = [0x7A1F1A, 0x2E5A3A, 0x23365E, 0x9A6A28, 0x5A3420, 0x1F4E55, 0x5C1A2A, 0xA8936A, 0x3B2A5A, 0x8A3B1C]
        for i in 0..<(shelfYs.count - 1) {
            let top = shelfYs[i] + (i == 0 ? 0 : 12)
            let bottom = shelfYs[i + 1]
            let compH = bottom - top
            // Interior shadow at the top of each compartment.
            c.vgrad(rectPath(CGRect(x: inner.minX, y: top, width: inner.width, height: 30)), [UIColor.black.a(0.55), UIColor.black.a(0)])
            var x = inner.minX + 4
            let specialEnd = inner.maxX - (i == 2 ? 80 : (i == 4 ? 60 : 4))
            while x < specialEnd - 12 {
                if rng.chance(0.07) { x += rng.range(6, 16); continue }
                let w = rng.range(14, 25)
                if x + w > specialEnd { break }
                let h = compH * rng.range(0.66, 0.92)
                let col = UIColor(hex: colors[rng.int(colors.count)])
                let lean = rng.chance(0.06) && x > inner.minX + 30
                let br = CGRect(x: x, y: bottom - h, width: w, height: h)
                c.saveGState()
                if lean {
                    c.translateBy(x: br.maxX, y: br.maxY)
                    c.rotate(by: -0.18)
                    c.translateBy(x: -br.maxX, y: -br.maxY)
                }
                drawSpine(c, br, col, glyph: rng.chance(0.15) ? .diamond : nil, seed: UInt64(rng.int(9999)), tiny: true)
                c.restoreGState()
                x += w + (lean ? 8 : 0.5)
            }
            // Decorative extras.
            if i == 2 {
                // A stack of books lying flat + a small brass globe.
                var sy = bottom
                for k in 0..<3 {
                    let bh: CGFloat = 13
                    let bw: CGFloat = 70 - CGFloat(k) * 6
                    let br = CGRect(x: inner.maxX - 76 + CGFloat(k) * 3, y: sy - bh, width: bw, height: bh)
                    c.hgrad(rectPath(br), [UIColor(hex: colors[(k * 3) % colors.count]).darker(0.2), UIColor(hex: colors[(k * 3) % colors.count]).lighter(0.08), UIColor(hex: colors[(k * 3) % colors.count]).darker(0.3)])
                    c.fill(rectPath(CGRect(x: br.minX, y: br.minY + 2, width: br.width, height: 1)), Palette.gold.a(0.5))
                    sy -= bh
                }
                Brass.knob(c, CGPoint(x: inner.maxX - 42, y: sy - 18), 15)
                c.fill(rectPath(CGRect(x: inner.maxX - 46, y: sy - 4, width: 8, height: 4)), Palette.goldDark)
            }
            if i == 4 {
                // A small wooden box.
                let bx = CGRect(x: inner.maxX - 56, y: bottom - 36, width: 50, height: 36)
                Wood.fill(c, rectPath(bx), base: UIColor(hex: 0x5A2A12), seed: 61, vertical: false)
                c.fill(rectPath(CGRect(x: bx.minX, y: bx.minY + 9, width: bx.width, height: 2)), Palette.gold.a(0.6))
                c.stroke(rectPath(bx), UIColor.black.a(0.4), 1)
            }
            // Shelf board.
            if i < shelfYs.count - 2 {
                let board = CGRect(x: inner.minX - 2, y: bottom, width: inner.width + 4, height: 12)
                Wood.fill(c, rectPath(board), base: woodBase, seed: UInt64(80 + i), vertical: false)
                c.fill(rectPath(CGRect(x: board.minX, y: board.minY, width: board.width, height: 2)), UIColor.white.a(0.16))
                c.fill(rectPath(CGRect(x: board.minX, y: board.maxY - 2, width: board.width, height: 2)), UIColor.black.a(0.4))
            }
        }
        // Sides.
        for (k, sr) in [CGRect(x: 0, y: crownH - 4, width: side, height: r.height - crownH - plinth + 8),
                        CGRect(x: r.width - side, y: crownH - 4, width: side, height: r.height - crownH - plinth + 8)].enumerated() {
            Wood.fill(c, rectPath(sr), base: woodBase, seed: UInt64(90 + k))
            c.fill(rectPath(CGRect(x: sr.minX + (k == 0 ? 11 : 1), y: sr.minY, width: 3, height: sr.height)), UIColor.black.a(0.3))
            c.fill(rectPath(CGRect(x: sr.minX + (k == 0 ? 1 : 12), y: sr.minY, width: 2, height: sr.height)), UIColor.white.a(k == 0 ? 0.08 : 0.15))
        }
        // Crown.
        let crown = CGRect(x: 0, y: 0, width: r.width, height: crownH)
        Wood.fill(c, rectPath(crown), base: woodBase.lighter(0.05), seed: 95, vertical: false)
        c.fill(rectPath(CGRect(x: 0, y: 0, width: r.width, height: 4)), UIColor.white.a(0.15))
        c.fill(rectPath(CGRect(x: 4, y: 16, width: r.width - 8, height: 2)), UIColor.black.a(0.35))
        c.fill(rectPath(CGRect(x: 4, y: crownH - 4, width: r.width - 8, height: 4)), UIColor.black.a(0.45))
        // Plinth.
        let pl = CGRect(x: 0, y: r.height - plinth, width: r.width, height: plinth)
        Wood.fill(c, rectPath(pl), base: woodBase.darker(0.1), seed: 96, vertical: false)
        c.fill(rectPath(CGRect(x: 0, y: pl.minY, width: r.width, height: 3)), UIColor.white.a(0.14))
        c.stroke(rectPath(pl.insetBy(dx: 10, dy: 9)), UIColor.black.a(0.35), 1.5)
        // Light falls from the right (the lamp) — darken the left side slightly.
        c.hgrad(rectPath(r), [UIColor.black.a(0.35), UIColor.black.a(0.05), UIColor.black.a(0)])
    }

    /// A single book spine. Used by the room shelf and the inspection close-up.
    static func drawSpine(_ c: CGContext, _ r: CGRect, _ base: UIColor, glyph: Glyph?, seed: UInt64, tiny: Bool, number: Int? = nil) {
        let path = rrPath(r, min(r.width * 0.12, 3))
        c.hgrad(path, [base.darker(0.45), base.lighter(0.12), base, base.darker(0.15), base.darker(0.5)], [0, 0.25, 0.5, 0.8, 1])
        // Leather texture.
        var rng = SeededRandom(seed)
        c.clipped(path) {
            for _ in 0..<Int(r.height / 3) {
                let p = CGPoint(x: r.minX + rng.range(0, r.width), y: r.minY + rng.range(0, r.height))
                c.fill(rectPath(CGRect(x: p.x, y: p.y, width: 1, height: 1)), UIColor.black.a(0.15))
            }
        }
        let band = max(1, r.width * 0.07)
        for fy in [0.07, 0.11, 0.89, 0.93] as [CGFloat] {
            c.fill(rectPath(CGRect(x: r.minX + 1, y: r.minY + r.height * fy, width: r.width - 2, height: band)), Palette.gold.a(tiny ? 0.55 : 0.85))
        }
        if !tiny || glyph != nil {
            let plate = CGRect(x: r.minX + r.width * 0.14, y: r.minY + r.height * 0.2, width: r.width * 0.72, height: r.height * 0.22)
            if !tiny {
                c.fill(rectPath(plate), base.darker(0.35))
                c.stroke(rectPath(plate), Palette.gold.a(0.7), max(0.6, r.width * 0.03))
            }
            if let g = glyph {
                let gs = r.width * 0.62
                let gr = CGRect(x: r.midX - gs / 2, y: plate.midY - gs / 2, width: gs, height: gs)
                if tiny { GlyphArt.draw(c, g, in: gr, color: Palette.gold.a(0.8)) } else { GlyphArt.gilded(c, g, in: gr, glow: false) }
            }
        }
        if let n = number, !tiny {
            let s = "\(n)" as NSString
            let f = Fonts.font(Fonts.bold, r.width * 0.5)
            let attrs: [NSAttributedString.Key: Any] = [.font: f, .foregroundColor: Palette.goldLight]
            let sz = s.size(withAttributes: attrs)
            s.draw(at: CGPoint(x: r.midX - sz.width / 2, y: r.minY + r.height * 0.5), withAttributes: attrs)
        }
        c.stroke(path, UIColor.black.a(0.35), 0.8)
    }

    // MARK: Desk

    static func desk(scale: CGFloat) -> SKTexture {
        TextureFactory.make("room.desk", size: RoomLayout.desk.size, scale: scale) { c, r in drawDesk(c, r) }
    }

    static func drawDesk(_ c: CGContext, _ r: CGRect) {
        let base = UIColor(hex: 0x6C3517)
        let w = r.width, h = r.height
        // Body.
        let body = CGRect(x: 8, y: 22, width: w - 16, height: h - 36)
        Wood.fill(c, rectPath(body), base: base.darker(0.08), seed: 101)
        // Knee space.
        let knee = CGRect(x: 120, y: 74, width: w - 240, height: h - 88)
        c.vgrad(rectPath(knee), [UIColor(hex: 0x1A0E07), UIColor(hex: 0x0D0704)])
        c.fill(rectPath(CGRect(x: knee.minX, y: knee.minY, width: 8, height: knee.height)), UIColor.black.a(0.5))
        c.fill(rectPath(CGRect(x: knee.maxX - 8, y: knee.minY, width: 8, height: knee.height)), UIColor.black.a(0.4))
        // Centre drawer slot (the drawer sprite sits here).
        let slot = CGRect(x: 116, y: 24, width: 104, height: 48)
        c.fill(rectPath(slot), UIColor(hex: 0x120904))
        // Pedestal drawers.
        let rows: [(CGFloat, CGFloat)] = [(28, 96), (100, 168), (172, 234)]
        for (k, pedX) in [CGFloat(14), w - 112].enumerated() {
            for (j, row) in rows.enumerated() {
                let dr = CGRect(x: pedX, y: row.0, width: 98, height: row.1 - row.0)
                Wood.raisedPanel(c, dr, base: base, seed: UInt64(110 + k * 10 + j), bevel: 7, vertical: false)
                let pull = CGRect(x: dr.midX - 16, y: dr.midY - 4, width: 32, height: 8)
                c.fill(rrPath(pull.offsetBy(dx: 1, dy: 2), 4), UIColor.black.a(0.4))
                Brass.fillV(c, rrPath(pull, 4))
                Brass.knob(c, CGPoint(x: pull.minX, y: pull.midY), 4.5)
                Brass.knob(c, CGPoint(x: pull.maxX, y: pull.midY), 4.5)
            }
        }
        // Top slab with a lit top edge.
        let top = CGRect(x: 0, y: 0, width: w, height: 24)
        Wood.fill(c, rectPath(top), base: base.lighter(0.08), seed: 130, vertical: false)
        c.vgrad(rectPath(CGRect(x: 0, y: 0, width: w, height: 9)), [UIColor(hex: 0xC98A4E).a(0.55), UIColor(hex: 0x8A4A22).a(0.1)])
        c.fill(rectPath(CGRect(x: 0, y: 9, width: w, height: 1.5)), UIColor.white.a(0.2))
        c.fill(rectPath(CGRect(x: 0, y: 21, width: w, height: 3)), UIColor.black.a(0.45))
        // Plinth & feet.
        for fx in [CGFloat(10), w - 40] {
            let foot = CGRect(x: fx, y: h - 16, width: 30, height: 16)
            Wood.fill(c, rrPath(foot, 4), base: base.darker(0.25), seed: 140, vertical: false)
        }
        c.fill(rectPath(CGRect(x: 8, y: h - 18, width: w - 16, height: 4)), UIColor.black.a(0.5))
        // Lamp light from the upper left.
        c.radial(CGPoint(x: 70, y: -20), 330, [UIColor(hex: 0xFFB060).a(0.18), UIColor.clear])
        c.vgrad(rectPath(CGRect(x: 0, y: 24, width: w, height: h - 24)), [UIColor.black.a(0), UIColor.black.a(0.35)])
    }

    // MARK: Rug

    static func rug(scale: CGFloat) -> SKTexture {
        TextureFactory.make("room.rug", size: RoomLayout.rug.size, scale: scale) { c, r in drawRug(c, r) }
    }

    static func drawRug(_ c: CGContext, _ r: CGRect) {
        let fringe: CGFloat = 12
        let body = CGRect(x: 0, y: 0, width: r.width, height: r.height - fringe)
        func trap(_ inset: CGFloat) -> CGPath {
            let t = inset / body.height
            let topIn = body.width * 0.14 + inset * 1.15
            let botIn = inset * 1.15
            _ = t
            return polyPath([CGPoint(x: body.minX + topIn, y: body.minY + inset), CGPoint(x: body.maxX - topIn, y: body.minY + inset),
                             CGPoint(x: body.maxX - botIn, y: body.maxY - inset), CGPoint(x: body.minX + botIn, y: body.maxY - inset)])
        }
        // Fringe.
        var fx: CGFloat = 4
        while fx < r.width - 4 {
            c.stroke(polyPath([CGPoint(x: fx, y: body.maxY - 2), CGPoint(x: fx + 1, y: r.height)], close: false), Palette.creamDim.a(0.7), 1.6)
            fx += 6
        }
        c.shadowed(CGSize(width: 0, height: 6), 12, UIColor.black.a(0.6)) { c.fill(trap(0), UIColor(hex: 0x1A2550)) }
        c.vgrad(trap(0), [UIColor(hex: 0x1A2550), UIColor(hex: 0x24346A)])
        c.fill(trap(8), UIColor(hex: 0xB89458))
        c.fill(trap(14), UIColor(hex: 0x172146))
        c.fill(trap(30), UIColor(hex: 0x8C6A3A))
        c.fill(trap(34), UIColor(hex: 0x203070))
        c.vgrad(trap(34), [UIColor(hex: 0x1C2A5E), UIColor(hex: 0x2A3C80)])
        // Border motifs.
        var rng = SeededRandom(5)
        _ = rng.next()
        let border = CGMutablePath()
        for k in 0..<34 {
            let t = CGFloat(k) / 33
            let yTop = body.minY + 22
            let xTop = lerp(body.width * 0.14 + 30, body.width * 0.86 - 30, t)
            border.addEllipse(in: CGRect(x: xTop - 3, y: yTop - 2, width: 6, height: 4))
            let yBot = body.maxY - 22
            let xBot = lerp(30, body.width - 30, t)
            border.addLines(between: [CGPoint(x: xBot, y: yBot - 5), CGPoint(x: xBot + 5, y: yBot), CGPoint(x: xBot, y: yBot + 5), CGPoint(x: xBot - 5, y: yBot)])
            border.closeSubpath()
        }
        c.fill(border, Palette.cream.a(0.55))
        // Central medallion (flattened by perspective).
        let ctr = CGPoint(x: body.midX, y: body.midY + 6)
        for (i, col) in [UIColor(hex: 0xB89458), UIColor(hex: 0x172146), UIColor(hex: 0x6E2A28), UIColor(hex: 0xD8BC84), UIColor(hex: 0x1A2550)].enumerated() {
            let rx = 150 - CGFloat(i) * 26, ry = 62 - CGFloat(i) * 11
            c.fill(ellipsePath(CGRect(x: ctr.x - rx, y: ctr.y - ry, width: rx * 2, height: ry * 2)), col)
        }
        let star = CGMutablePath()
        for i in 0..<16 {
            let a = CGFloat(i) * .pi / 8
            let rad: CGFloat = i % 2 == 0 ? 1 : 0.55
            let pt = CGPoint(x: ctr.x + cos(a) * 205 * rad, y: ctr.y + sin(a) * 84 * rad)
            if i == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
        }
        star.closeSubpath()
        c.stroke(star, Palette.gold.a(0.45), 2)
        // Corner flourishes.
        for (fx2, fy2) in [(0.25, 0.3), (0.75, 0.3), (0.2, 0.72), (0.8, 0.72)] as [(CGFloat, CGFloat)] {
            let p = body.p(fx2, fy2)
            c.fill(polyPath([CGPoint(x: p.x, y: p.y - 14), CGPoint(x: p.x + 24, y: p.y), CGPoint(x: p.x, y: p.y + 14), CGPoint(x: p.x - 24, y: p.y)]), UIColor(hex: 0x6E2A28).a(0.8))
            c.stroke(polyPath([CGPoint(x: p.x, y: p.y - 14), CGPoint(x: p.x + 24, y: p.y), CGPoint(x: p.x, y: p.y + 14), CGPoint(x: p.x - 24, y: p.y)]), Palette.cream.a(0.5), 1.5)
        }
        // Pile texture + warm light + depth falloff.
        c.clipped(trap(0)) {
            for _ in 0..<1800 {
                let p = CGPoint(x: rng.range(0, r.width), y: rng.range(0, body.height))
                c.fill(rectPath(CGRect(x: p.x, y: p.y, width: 1.5, height: 1.5)), (rng.chance(0.5) ? UIColor.white : UIColor.black).a(0.06))
            }
            c.vgrad(trap(0), [UIColor.black.a(0.45), UIColor.black.a(0.05), UIColor.black.a(0.2)])
            c.radial(CGPoint(x: body.width * 0.38, y: body.minY), 420, [Palette.lamp.a(0.2), UIColor.clear])
        }
    }
}
