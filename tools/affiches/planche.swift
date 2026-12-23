// Planche contact : planche sortie.jpg colonnes largeur image…
import AppKit
let a = CommandLine.arguments, n = Int(a[2])!, w = CGFloat(Int(a[3])!), f = Array(a[4...]); let h = w * 1.25, L = (f.count + n - 1) / n
let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(w) * n, pixelsHigh: Int(h) * L, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r)
for (i, p) in f.enumerated() { guard let m = NSImage(contentsOfFile: p) else { continue }; let k = min(w / m.size.width, h / m.size.height), s = NSSize(width: m.size.width * k, height: m.size.height * k); m.draw(in: NSRect(x: CGFloat(i % n) * w, y: CGFloat(L - 1 - i / n) * h, width: s.width - 6, height: s.height - 6)); ((p as NSString).lastPathComponent as NSString).draw(at: NSPoint(x: CGFloat(i % n) * w + 6, y: CGFloat(L - 1 - i / n) * h + 6), withAttributes: [.font: NSFont.boldSystemFont(ofSize: 15), .foregroundColor: NSColor.red]) }
try! r.representation(using: .jpeg, properties: [.compressionFactor: 0.86])!.write(to: URL(fileURLWithPath: a[1]))
