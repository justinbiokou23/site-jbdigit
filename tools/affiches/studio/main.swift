import AppKit
import simd
setvbuf(stdout, nil, _IOLBF, 0)
func jpg(_ i: CGImage, _ u: URL, _ q: Double = 0.95) { try! NSBitmapImageRep(cgImage: i).representation(using: u.pathExtension == "png" ? .png : .jpeg, properties: [.compressionFactor: q])!.write(to: u) }
// studio <n,n,…> <largeur> <rayons par pixel> <dossier>
let a = CommandLine.arguments; let tr = Traceur()
for n in a[1].split(separator: ",").map({ Int($0)! }) { let W = Int(a[2])!, H = W * 5 / 4; let s = Plateau(); let t0 = Date(); scenes[n]!(s); let t1 = Date(); let r = tr.rend(s, W, H, spp: Int(a[3])!)
  jpg(tr.developpe(r, W, H, expo: s.expo, chaleur: s.chaleur, contraste: s.contraste), URL(fileURLWithPath: a[4]).appendingPathComponent(String(format: "%02d.jpg", n)), 0.97); print(String(format: "%02d : %d triangles, montage %.1f s, rendu %.1f s", n, s.mi.count, t1.timeIntervalSince(t0), -t1.timeIntervalSinceNow)) }
