// Contrôle : taille et zones blanches ou vides oubliées (carrés de 40 px entièrement unis et blancs/noirs/transparents)
import AppKit
for p in CommandLine.arguments.dropFirst() { let c = NSImage(contentsOfFile: p)!.cgImage(forProposedRect: nil, context: nil, hints: nil)!, W = c.width, H = c.height; var d = [UInt8](repeating: 0, count: W * H * 4)
  CGContext(data: &d, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!.draw(c, in: CGRect(x: 0, y: 0, width: W, height: H)); var bad = 0
  for y in stride(from: 0, to: H - 39, by: 20) { for x in stride(from: 0, to: W - 39, by: 20) { var blanc = true, noir = true; for j in stride(from: 0, to: 40, by: 5) { for i in stride(from: 0, to: 40, by: 5) { let o = ((y + j) * W + x + i) * 4; let v = Int(d[o]) + Int(d[o + 1]) + Int(d[o + 2]); if v < 762 { blanc = false }; if v > 3 { noir = false } } }; if blanc || noir { bad += 1 } } }
  print((p as NSString).lastPathComponent, "\(W)x\(H)", bad == 0 ? "ok" : "ZONES VIDES : \(bad)") }
