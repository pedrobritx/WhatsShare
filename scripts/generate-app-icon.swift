// Run from the repository root: swift scripts/generate-app-icon.swift
// Original WhatsShare artwork: a share arrow, distinct from WhatsApp's phone logo.
import AppKit

let output = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    .appendingPathComponent("WhatsShare/WhatsShare/Assets.xcassets/AppIcon.appiconset")
var entries: [[String: String]] = []

for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = size * scale
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels,
            pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
            isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let context = NSGraphicsContext(bitmapImageRep: bitmap) else {
            fatalError("Could not create icon canvas")
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        let transform = NSAffineTransform()
        transform.scale(by: CGFloat(pixels) / 1024)
        transform.concat()

        let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824),
                                xRadius: 184, yRadius: 184)
        NSColor(srgbRed: 0.02, green: 0.46, blue: 0.38, alpha: 1).setFill()
        tile.fill()

        NSColor.white.setStroke()
        let arrow = NSBezierPath()
        arrow.lineWidth = 66
        arrow.lineCapStyle = .round
        arrow.lineJoinStyle = .round
        arrow.move(to: NSPoint(x: 512, y: 360))
        arrow.line(to: NSPoint(x: 512, y: 730))
        arrow.move(to: NSPoint(x: 370, y: 588))
        arrow.line(to: NSPoint(x: 512, y: 730))
        arrow.line(to: NSPoint(x: 654, y: 588))
        arrow.move(to: NSPoint(x: 310, y: 455))
        arrow.line(to: NSPoint(x: 310, y: 290))
        arrow.line(to: NSPoint(x: 714, y: 290))
        arrow.line(to: NSPoint(x: 714, y: 455))
        arrow.stroke()
        NSGraphicsContext.restoreGraphicsState()

        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            fatalError("Could not render app icon")
        }
        let name = "icon-\(size)@\(scale)x.png"
        try png.write(to: output.appendingPathComponent(name))
        entries.append(["idiom": "mac", "size": "\(size)x\(size)",
                        "scale": "\(scale)x", "filename": name])
    }
}
let catalog: [String: Any] = ["images": entries, "info": ["author": "xcode", "version": 1]]
try JSONSerialization.data(withJSONObject: catalog, options: [.prettyPrinted, .sortedKeys])
    .write(to: output.appendingPathComponent("Contents.json"))
