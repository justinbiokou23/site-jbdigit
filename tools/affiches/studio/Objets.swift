import AppKit
import simd
let bleu = 0x1d47c2, nuit = 0x13224a
func h1(_ x: Float) -> Float { let v = sin(x * 127.1) * 43758.547; return v - floor(v) }
extension Plateau {
  // ------------------------------------------------ lumière
  func jour(_ d: V = V(-1, 0.95, 0.85), _ f: Float = 1, ciel: Float = 1, doux: Float = 0.035) { soleil = simd_normalize(d); soleilE = V(5.4, 4.95, 4.3) * f; soleilR = doux; cielH = V(0.50, 0.55, 0.62) * ciel; cielB = V(0.46, 0.44, 0.41) * ciel }
  func repere(_ c: V, _ t: Float) -> M4 { let y = simd_normalize(soleil); let x = simd_normalize(simd_cross(V(0, 1, 0), y)), z = simd_cross(x, y); let p = c + y * t; return M4(SIMD4(x, 0), SIMD4(y, 0), SIMD4(z, 0), SIMD4(p, 1)) }   // x : droite, z : vers le bas de l'ombre
  func ombrePalme(_ c: V, _ t: Float = 90, tourne: Float = 0, k: Float = 1, _ dx: Float = 0, _ dz: Float = 0) { palme(mat(0x2c3a24, 0.9), repere(c, t) * dep(dx, 0, dz) * ry(tourne) * ech(k)) }
  func ombreFenetre(_ c: V, _ t: Float = 110, w: Float = 60, h: Float = 80, nx: Int = 2, ny: Int = 3, barre: Float = 3.5, tourne: Float = 0) { let m = mat(0x222222, 0.9), r = repere(c, t) * ry(tourne); func b(_ x: Float, _ z: Float, _ lw: Float, _ lh: Float) { met(plan(lw, lh), m, r * dep(x, 0, z) * rx(-90)) }
    for i in 1..<nx { b(-w / 2 + w * Float(i) / Float(nx), 0, barre, h) }; for j in 1..<ny { b(0, -h / 2 + h * Float(j) / Float(ny), w, barre) }; let g: Float = 260; b(-w / 2 - g / 2, 0, g, g * 2); b(w / 2 + g / 2, 0, g, g * 2); b(0, -h / 2 - g / 2, w, g); b(0, h / 2 + g / 2, w, g) }
  func camera(_ o: V, _ v: V, _ a: Float, _ d: Float = 0.25, net n: V? = nil) { oeil = o; vise = v; angle = a; diaph = d; if let n { net = simd_dot(n - o, simd_normalize(v - o)) } }
  // ------------------------------------------------ matières
  func enduit(_ c: Int, _ c2: Int? = nil) -> Int { mat(c, 0.92, motif: 1, c2: c2 ?? c, ech: 1, relief: 0.8, reflet: 0.5) }
  func platre(_ c: Int = 0xe9e4db, _ c2: Int = 0xdcd5c9) -> Int { mat(c, 0.88, motif: 8, c2: c2, ech: 0.5, relief: 0.55, reflet: 0.5) }
  func beton(_ c: Int = 0xb9b7b2, _ c2: Int = 0x96948f) -> Int { mat(c, 0.75, motif: 2, c2: c2, ech: 0.55, relief: 0.8, reflet: 0.7) }
  func bois(_ c: Int = 0xb98a5c, _ c2: Int = 0x8a5e38, _ e: Float = 0.8) -> Int { mat(c, 0.48, motif: 3, c2: c2, ech: e, relief: 0.7) }
  func lin(_ c: Int = 0xddd5c8, _ c2: Int = 0xc4baa9) -> Int { mat(c, 0.95, motif: 4, c2: c2, ech: 1.6, relief: 0.8, reflet: 0.2) }
  func papier(_ c: Int = 0xf7f4ee, _ c2: Int = 0xeae5db) -> Int { mat(c, 0.8, motif: 5, c2: c2, ech: 1, relief: 0.6, reflet: 0.6) }
  func laiton() -> Int { mat(0xc9a254, 0.17, metal: 1) }
  func acier(_ r: Float = 0.2) -> Int { mat(0xc4c6ca, r, metal: 1) }
  func imprime(_ n: String, _ r: Float = 0.62) -> Int { image(img(n), r, reflet: 0.8) }
  // ------------------------------------------------ objets
  func tasse(_ t: M4, _ c: Int = 0xf1ede6, soucoupe: Bool = true, anse: Float = 0) { let m = mat(c, 0.16), k = mat(0x2a150a, 0.08); let y: Float = soucoupe ? 0.75 : 0
    let ext: [(Float, Float)] = [(0, 0), (2.3, 0)] + arc(2.35, 0.35, 0.35, -80, 0, 5) + doux([(2.7, 0.7), (3.3, 1.7), (3.95, 3.6), (4.2, 6.0)]) + arc(4.08, 6.05, 0.13, 0, 180, 6) + doux([(3.93, 5.9), (3.7, 3.7), (3.0, 1.7), (2.0, 0.8), (0, 0.6)]); met(tour(ext), m, t * dep(0, y, 0)); met(tour([(0, 5.15), (3.98, 5.15), (3.99, 5.2)]), k, t * dep(0, y, 0))
    met(tube((0...24).map { let a = Float($0) / 24 * .pi * 1.06 - .pi * 0.53; return V(3.82 + 0.36 * sin(a) + 2.25 * cos(a), 3.55 + 1.75 * sin(a), 0) }, 0.36), m, t * dep(0, y, 0) * ry(anse))
    if soucoupe { met(tour([(0, 0), (3, 0), (3.2, 0.12), (5.5, 0.75), (7.4, 1.15)] + arc(7.42, 1.27, 0.12, -60, 120, 6) + [(5.4, 0.98), (3.3, 0.5), (3.0, 0.42), (0, 0.42)]), m, t) } }
  func crayon(_ t: M4, _ c: Int = bleu) { let b = mat(c, 0.28), w = mat(0xd9b48a, 0.7, motif: 3, c2: 0xc59a6c, ech: 3), g = mat(0x26262a, 0.35, metal: 0.4); let r = t * rz(-90); met(tour([(0, 0), (0.36, 0), (0.36, 14.5)], seg: 6, vif: 5), b, r); met(tour([(0.36, 14.5), (0.12, 16.1)], seg: 24), w, r); met(tour([(0.12, 16.1), (0.02, 16.6), (0, 16.6)], seg: 24), g, r); met(cylindre(0.37, 0.9), acier(0.3), r * dep(0, -0.35, 0)); met(cylindre(0.35, 0.9, e: 0.12), mat(0xe9e4db, 0.8), r * dep(0, -1.1, 0)) }
  func stylo(_ t: M4) { let c = mat(nuit, 0.09), o = laiton(); let r = t * rz(-90); met(tour([(0, -6.6)] + arc(0.3, -6.3, 0.28, -90, 0, 6) + [(0.63, -5), (0.66, 0), (0.62, 0.05)]), c, r); met(tour([(0.68, 0), (0.69, 0.1), (0.69, 0.55), (0.66, 0.6)]), o, r); met(tour([(0.62, 0.6), (0.56, 2.6), (0.42, 4.2), (0.44, 4.35), (0.30, 4.4)]), c, r); met(tour([(0.30, 4.35), (0.30, 4.5), (0.12, 6.2), (0.03, 6.5), (0, 6.5)], seg: 32), o, r); met(dalle(0.26, 4.6, 0.12, r: 0.12, e: 0.05), o, t * dep(-3.3, 0.78, 0) * rz(-90) * ry(90)) }
  func livre(_ t: M4, _ w: Float, _ h: Float, _ e: Float, _ c: Int) { let m = mat(c, 0.75, motif: 9, c2: c, ech: 0.8, relief: 0.5, reflet: 0.5), p = mat(0xf0e9da, 0.9, motif: 6, c2: 0xd9d0bd, ech: 1, relief: 3); met(dalle(w, h, 0.25, r: 0.15, e: 0.08), m, t * dep(0, 0.125, 0) * rx(-90)); met(dalle(w, h, 0.25, r: 0.15, e: 0.08), m, t * dep(0, e - 0.125, 0) * rx(-90)); met(dalle(w - 0.7, h - 0.7, e - 0.5, r: 0.05, e: 0.02), p, t * dep(0.15, e / 2, 0) * rx(-90)); met(dalle(0.3, h, e, r: 0.12, e: 0.1), m, t * dep(-w / 2 + 0.05, e / 2, 0) * rx(-90)) }
  func parfum(_ t: M4, _ liq: Int = 0xe3a552) { let v = verre(teinte: 0.01), o = mat(0x17181b, 0.12), l = laiton(); var i = Mat(); i.a = SIMD4(col(liq), 0); i.d = SIMD4(1, 0.9, 1, 0.22); mats.append(i); let li = mats.count - 1
    met(dalle(6.4, 7.4, 3.2, r: 0.7, e: 0.35, seg: 14), v, t * dep(0, 3.7, 0)); met(dalle(5.3, 5.9, 2.1, r: 0.4, e: 0.2, seg: 12), li, t * dep(0, 3.75, 0)); met(cylindre(0.95, 0.6, e: 0.08), l, t * dep(0, 7.68, 0)); met(cylindre(1.45, 2.7, e: 0.12), o, t * dep(0, 9.3, 0)) }
  func boiteCarton(_ t: M4, _ w: Float, _ h: Float, _ p: Float, bande: Bool = true) { let c = mat(0xc39a6b, 0.88, motif: 5, c2: 0xb0875a, ech: 1, relief: 1.2, reflet: 0.4), b = mat(0xe9dfcd, 0.35, reflet: 1); met(dalle(w, h, p, r: 0.18, e: 0.16), c, t * dep(0, h / 2, 0)); if bande { met(dalle(4.6, p + 0.04, 0.03, r: 0.02, e: 0.01), b, t * dep(0, h + 0.012, 0) * rx(-90)); met(dalle(4.6, 4.2, 0.03, r: 0.02, e: 0.01), b, t * dep(0, h - 2.1, p / 2 + 0.012)) } }
  func vase(_ t: M4, _ pr: [(Float, Float)], _ c: Int, _ c2: Int, r: Float = 0.6) { let r0 = pr.prefix(2), re = Array(pr.dropFirst(1)); met(tour(Array(r0.prefix(1)) + doux(re), seg: 160, vif: 50), mat(c, r, motif: 8, c2: c2, ech: 0.9, relief: 0.35, reflet: 0.8), t) }
  func aiguille(_ m: Int, _ t: M4, _ l: Float, _ w: Float, _ a: Float) { met(dalle(w, l, 0.18, r: w / 2, e: 0.05), m, t * rz(-a) * dep(0, l / 2 - 1.6, 0)) }
}
