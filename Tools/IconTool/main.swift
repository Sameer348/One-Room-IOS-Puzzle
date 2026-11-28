import CoreGraphics
import ImageIO
import Foundation
import UniformTypeIdentifiers

// Renders the App Icon from the same EmblemArt code the game uses.
// Usage: swiftc -o /tmp/icontool OneRoom/Art/EmblemArt.swift Tools/IconTool/main.swift && /tmp/icontool <out.png>
let size = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon-1024.png"
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { fatalError("context") }
ctx.setFillColor(CGColor(srgbRed: 0.04, green: 0.06, blue: 0.12, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))
EmblemArt.draw(ctx, size: CGFloat(size), framed: false)
let img = ctx.makeImage()!
let url = URL(fileURLWithPath: out) as CFURL
let dest = CGImageDestinationCreateWithURL(url, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, img, nil)
CGImageDestinationFinalize(dest)
print("wrote \(out)")
