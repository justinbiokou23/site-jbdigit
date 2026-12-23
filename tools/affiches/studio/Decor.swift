import AppKit
import simd
let ici = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath().deletingLastPathComponent()   // …/build
func img(_ n: String) -> CGImage { let u = ici.appendingPathComponent("ecrans/\(n).png"); guard let i = NSImage(contentsOf: u)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else { print("image absente", u.path); exit(1) }; return i }
extension Plateau {
  // fond de studio : sol et mur reliés par une courbe douce
  func cyclo(_ m: Int, z: Float = -40, r: Float = 25, l: Float = 400) { var f = Forme(); var pr: [(Float, Float, V)] = [(160, 0, V(0, 1, 0))]; for k in 0...24 { let a = Float(k) / 24 * .pi / 2; pr.append((z + r - r * sin(a), r - r * cos(a), V(0, cos(a), sin(a)))) }; pr.append((z, 200, V(0, 0, 1)))
    for i in 0..<(pr.count - 1) { let a = pr[i], b = pr[i + 1]; func q(_ x: Float, _ s: (Float, Float, V)) -> (V, V, SIMD2<Float>) { (V(x, s.1, s.0), s.2, .zero) }; f.tri(q(-l, a), q(l, a), q(-l, b)); f.tri(q(l, a), q(l, b), q(-l, b)) }; met(f, m) }
  func sol(_ m: Int, y: Float = 0, t: Float = 600) { met(plan(t, t), m, dep(0, y, 0) * rx(-90)) }
  func mur(_ m: Int, z: Float, t: Float = 600) { met(plan(t, t), m, dep(0, 0, z)) }
  // palme et branches placées hors champ : leur ombre tombe sur la scène
  func palme(_ m: Int, _ t: M4, l: Float = 60, n: Int = 26, large: Float = 26) { var f = Forme(); func ax(_ u: Float) -> V { V(l * u, -l * 0.28 * u * u, 0) }
    for i in 0..<n { let u = 0.12 + 0.88 * Float(i) / Float(n); let b = ax(u); for s in [-1, 1] as [Float] { let k = large * sin(.pi * (0.12 + 0.86 * u)) ; let d = simd_normalize(V(0.75, -0.25, s)); let e = b + d * k; let m2 = b + d * k * 0.4; let w = V(0.9, 0, -s * 0.4) * 1.25; f.tri((b, V(0, 1, 0), .zero), (m2 + w, V(0, 1, 0), .zero), (m2 - w, V(0, 1, 0), .zero)); f.tri((m2 + w, V(0, 1, 0), .zero), (e, V(0, 1, 0), .zero), (m2 - w, V(0, 1, 0), .zero)) } }
    met(f, m, t); met(tube((0...14).map { ax(Float($0) / 14) }, 0.45, seg: 8), m, t) }
  func telephone(_ e: CGImage, _ t: M4, lum: Float = 1, cadre: Int = 0x2b2d31) { let c = mat(cadre, 0.28, metal: 1), n = mat(0x050506, 0.05), s = image(e, 0.05, lum: lum); let w: Float = 7.3, h: Float = 15.4
    met(dalle(w, h, 0.82, r: 1.12, e: 0.2, seg: 20), c, t); met(dalle(w - 0.16, h - 0.16, 0.1, r: 1.05, e: 0.05, seg: 20), n, t * dep(0, 0, 0.385)); met(dalle(w - 0.5, h - 0.5, 0.02, r: 0.9, e: 0.005, seg: 20), s, t * dep(0, 0, 0.432))
    met(dalle(0.09, 1.9, 0.3, r: 0.045, e: 0.045), c, t * dep(w / 2, 2.4, 0)); met(dalle(0.09, 1.1, 0.3, r: 0.045, e: 0.045), c, t * dep(-w / 2, 3.1, 0)); met(dalle(0.09, 1.1, 0.3, r: 0.045, e: 0.045), c, t * dep(-w / 2, 1.7, 0)) }
  func tablette(_ e: CGImage, _ t: M4, lum: Float = 1) { let c = mat(0x9a9da3, 0.3, metal: 1), n = mat(0x050506, 0.05), s = image(e, 0.05, lum: lum); met(dalle(17.8, 24.4, 0.65, r: 1.2, e: 0.18, seg: 20), c, t); met(dalle(17.6, 24.2, 0.08, r: 1.1, e: 0.04, seg: 20), n, t * dep(0, 0, 0.3)); met(dalle(16.2, 22.8, 0.02, r: 0.5, e: 0.005, seg: 20), s, t * dep(0, 0, 0.342)) }
  // ordinateur ouvert ; origine : milieu de la charnière, posé sur y = 0
  func portable(_ e: CGImage, _ t: M4, ouvert: Float = 108, lum: Float = 1, corps: Int = 0xb9bcc2) { let c = mat(corps, 0.33, metal: 1), n = mat(0x060607, 0.07), k = mat(0x101113, 0.55, reflet: 0.6), s = image(e, 0.06, lum: lum), g = mat(0xa9acb2, 0.28, metal: 1), pv = mat(0x202226, 0.7)
    met(dalle(31.2, 21.8, 1.05, r: 1.1, e: 0.22, seg: 16), c, t * dep(0, 0.68, 10.9) * rx(-90)); for x in [-12, 12] as [Float] { for z in [2.5, 19.5] as [Float] { met(cylindre(0.6, 0.2), pv, t * dep(x, 0.1, z)) } }
    met(dalle(27.2, 10.6, 0.03, r: 0.35, e: 0.01), mat(0x17181a, 0.6), t * dep(0, 1.2, 6.5) * rx(-90)); let ky = t * dep(0, 1.26, 0)
    for r in 0..<6 { let nk = [14, 14, 14, 13, 12, 9][r]; let hh: Float = r == 0 ? 1.05 : 1.62; let z = 1.75 + (r == 0 ? 0 : 1.5 + Float(r - 1) * 1.8); var x: Float = -13.4; let larg = 26.8 / Float(nk); for q in 0..<nk { var w = larg; if r == 5 { w = [2.0, 2.0, 2.0, 2.4, 9.6, 2.4, 2.0, 2.0, 2.4][q] }; met(dalle(w - 0.2, hh - 0.16, 0.14, r: 0.18, e: 0.05, seg: 4), k, ky * dep(x + w / 2, 0, z) * rx(-90)); x += w } }
    met(dalle(11.4, 7.2, 0.03, r: 0.4, e: 0.01), g, t * dep(0, 1.2, 16.6) * rx(-90))
    let lid = t * dep(0, 1.15, 0.1) * rx(-(ouvert - 90)); met(dalle(31.2, 21.2, 0.55, r: 1.1, e: 0.2, seg: 16), c, lid * dep(0, 10.7, -0.2)); met(dalle(30.7, 20.7, 0.04, r: 0.95, e: 0.015, seg: 16), n, lid * dep(0, 10.7, 0.085)); met(dalle(29.5, 18.6, 0.02, r: 0.35, e: 0.005), s, lid * dep(0, 11.2, 0.112)); met(cylindre(0.5, 26), c, t * dep(0, 1.05, -0.1) * rz(90)) }
  func fenetre(_ o: V, _ dir: V) {} 
}
