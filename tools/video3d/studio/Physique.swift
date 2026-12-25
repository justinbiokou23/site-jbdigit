import SceneKit
import AppKit
// Maillages construits d'un bloc (des milliers de pièces en un seul objet), chute de dominos simulée, courbes de caméra.

func lin(_ h: Int, _ k: Float = 1) -> SIMD4<Float> { func f(_ v: Int) -> Float { let c = Float(v & 255) / 255; return (c <= 0.04045 ? c / 12.92 : powf((c + 0.055) / 1.055, 2.4)) * k }; return SIMD4(f(h >> 16), f(h >> 8), f(h), 1) }

struct Maillage { var p: [SIMD3<Float>] = [], n: [SIMD3<Float>] = [], c: [SIMD4<Float>] = [], u: [SIMD2<Float>] = [], i: [UInt32] = []
  func geometrie(_ m: SCNMaterial, element: SCNGeometryElement? = nil) -> SCNGeometry {
    func src<T>(_ a: [T], _ s: SCNGeometrySource.Semantic, _ k: Int) -> SCNGeometrySource { SCNGeometrySource(data: a.withUnsafeBytes { Data($0) }, semantic: s, vectorCount: a.count, usesFloatComponents: true, componentsPerVector: k, bytesPerComponent: 4, dataOffset: 0, dataStride: MemoryLayout<T>.stride) }
    let g = SCNGeometry(sources: [src(p, .vertex, 3), src(n, .normal, 3), src(c, .color, 4), src(u, .texcoord, 2)], elements: [element ?? elem()]); g.materials = [m]; return g }
  func elem() -> SCNGeometryElement { SCNGeometryElement(data: i.withUnsafeBytes { Data($0) }, primitiveType: .triangles, primitiveCount: i.count / 3, bytesPerIndex: 4) }
  // boîte aux arêtes adoucies ; q = rotation autour de la verticale
  mutating func boite(_ o: V, _ d: V, _ col: SIMD4<Float>, b: Float = 0.03, q: Float = 0, uv: SIMD2<Float> = .zero) { let g = Boite.modele(d, b), k = UInt32(p.count), cq = cosf(q), sq = sinf(q)
    for j in 0..<24 { let a = g.p[j], m = g.n[j]; p.append(o + V(a.x * cq + a.z * sq, a.y + d.y / 2, -a.x * sq + a.z * cq)); n.append(V(m.x * cq + m.z * sq, m.y, -m.x * sq + m.z * cq)); c.append(col); u.append(uv) }
    i += Boite.idx.map { $0 + k } }
  // rectangle posé dans l'espace (fenêtres, marquage) : centre, demi-axes
  mutating func carre(_ o: V, _ ax: V, _ ay: V, _ col: SIMD4<Float>, uv: SIMD2<Float> = .zero) { let k = UInt32(p.count), m = simd_normalize(simd_cross(ax, ay)); p += [o - ax - ay, o + ax - ay, o + ax + ay, o - ax + ay]; for _ in 0..<4 { n.append(m); c.append(col); u.append(uv) }; i += [k, k + 1, k + 2, k, k + 2, k + 3] } }

// boîte de référence : 24 sommets (3 par coin), faces plates et arêtes arrondies
enum Boite {
  static func modele(_ d: V, _ b: Float) -> (p: [V], n: [V]) { var p: [V] = [], n: [V] = []; let h = d / 2
    for k in 0..<8 { let s = V(k & 1 == 0 ? -1 : 1, k & 2 == 0 ? -1 : 1, k & 4 == 0 ? -1 : 1); for a in 0..<3 { var q = s * (h - V(repeating: b)); q[a] = s[a] * h[a]; var m = V(0, 0, 0); m[a] = s[a]; p.append(q); n.append(m) } }; return (p, n) }
  static let idx: [UInt32] = { let (p, _) = modele(V(1, 1, 1), 0.1); var t: [UInt32] = []
    func tri(_ a: Int, _ b: Int, _ c: Int) { let q = simd_cross(p[b] - p[a], p[c] - p[a]); t += (simd_dot(q, p[a] + p[b] + p[c]) > 0 ? [a, b, c] : [a, c, b]).map(UInt32.init) }
    func v(_ k: Int, _ a: Int) -> Int { k * 3 + a }
    for a in 0..<3 { let e = 1 << a, f = 1 << ((a + 1) % 3), g = 1 << ((a + 2) % 3); for s in [0, e] { tri(v(s, a), v(s | f, a), v(s | f | g, a)); tri(v(s, a), v(s | f | g, a), v(s | g, a)) }
      let a1 = (a + 1) % 3, a2 = (a + 2) % 3; for c in [0, f, g, f | g] { tri(v(c, a1), v(c | e, a1), v(c | e, a2)); tri(v(c, a1), v(c | e, a2), v(c, a2)) } }   // arêtes parallèles à l'axe a
    for k in 0..<8 { tri(v(k, 0), v(k, 1), v(k, 2)) }; return t }() }

// ---- chute en chaîne : chaque domino pivote sur son arête, pousse le suivant (choc mou), et finit couché sur lui
final class Chute { let h: Float = 1, e: Float = 0.14, pas: Float = 0.42, N = 64, f = 480.0; var angle: [[Float]] = [], choc: [Double] = []; let regime = 34
  init() { var th = [Float](repeating: 0, count: N), w = th; w[0] = 0.62; let g: Float = 9.81, dt: Float = 1 / 1920, al = atanf(e / h); angle = Array(repeating: [], count: N); choc = Array(repeating: -1, count: N); choc[0] = 0
    for s in 0..<(1920 * 9) { if s % 4 == 0 { for j in 0..<N { angle[j].append(th[j]) } }
      for j in 0..<N where th[j] > 0 || w[j] > 0 { w[j] += 1.5 * g / h * sinf(th[j] - al) * dt; if th[j] > 0.9 { w[j] *= 0.9985 }; th[j] += w[j] * dt; if th[j] < 0 { th[j] = 0; w[j] = 0 }; if th[j] > .pi / 2 { th[j] = .pi / 2; w[j] = -w[j] * 0.18 } }
      for _ in 0..<10 { for j in 0..<(N - 1) where th[j] > 0 { let d = th[j] - th[j + 1], pen = h * sinf(d) - (pas * cosf(th[j + 1]) - e); if pen <= 0 { continue }
        if choc[j + 1] < 0 { choc[j + 1] = Double(s) / 1920 }
        let a = h * cosf(d), b = h * cosf(d) - pas * sinf(th[j + 1]), v = w[j] * a - w[j + 1] * b, k = a * a + b * b; th[j] -= pen * a / k; th[j + 1] += pen * b / k; if v > 0 { let q = v * 1.05 / k; w[j] -= q * a; w[j + 1] += q * b } } } } }
  lazy var delta: Double = (choc[regime + 8] - choc[regime]) / 8
  // position de la vague (en dominos) -> temps de la simulation
  func tau(_ w: Double) -> Double { if w <= 0 { return w * delta }; let m = Double(regime); if w >= m { return choc[regime] + (w - m) * delta }; let i = Int(w); return mix(choc[i], choc[i + 1], w - Double(i)) }
  // angle du domino j d'une file de M dominos quand la vague est en w ; bout = le dernier tombe à plat dans le vide
  func theta(_ j: Int, _ M: Int, _ w: Double, bout: Bool) -> Float { var k = min(j, regime); if bout && M - j <= 16 { k = N - (M - j) }
    let t = tau(w) - tau(Double(j)) + choc[k]; if t <= choc[k] - 0.02 { return 0 }; let x = max(0, t * f), i = Int(x), a = angle[k]; return i >= a.count - 1 ? a.last! : a[i] + (a[i + 1] - a[i]) * Float(x - Double(i)) } }

// courbe lisse et sans retour en arrière entre des points (temps, valeur)
func courbe(_ k: [(Double, Double)]) -> (Double) -> Double { let n = k.count; var d = [Double](repeating: 0, count: n - 1), m = [Double](repeating: 0, count: n); for i in 0..<(n - 1) { d[i] = (k[i + 1].1 - k[i].1) / (k[i + 1].0 - k[i].0) }
  m[0] = d[0]; m[n - 1] = d[n - 2]; for i in 1..<max(1, n - 1) where n > 2 { m[i] = d[i - 1] * d[i] <= 0 ? 0 : 2 * d[i - 1] * d[i] / (d[i - 1] + d[i]) }
  return { t in if t <= k[0].0 { return k[0].1 }; if t >= k[n - 1].0 { return k[n - 1].1 }; let i = k.lastIndex { $0.0 <= t }!, h = k[i + 1].0 - k[i].0, x = (t - k[i].0) / h
    return (1 + 2 * x) * (1 - x) * (1 - x) * k[i].1 + x * (1 - x) * (1 - x) * h * m[i] + x * x * (3 - 2 * x) * k[i + 1].1 + x * x * (x - 1) * h * m[i + 1] } }

// chemin au sol, parcouru à la longueur
struct Chemin { var pts: [SIMD2<Float>] = [], l: [Float] = []
  init(_ c: [(Float, Float)]) { let q = c.map { SIMD2($0.0, $0.1) }; for i in 0..<(q.count - 1) { let a = q[max(0, i - 1)], b = q[i], c = q[i + 1], d = q[min(q.count - 1, i + 2)]; for k in 0..<40 { let t = Float(k) / 40; let t2 = t * t, t3 = t2 * t
      let e0 = 2 * b, e1 = (c - a) * t, e2 = (2 * a - 5 * b + 4 * c - d) * t2, e3 = (3 * (b - c) + d - a) * t3; pts.append(0.5 * (e0 + e1 + e2 + e3)) } }; pts.append(q.last!); l = [0]; for i in 1..<pts.count { l.append(l[i - 1] + simd_distance(pts[i], pts[i - 1])) } }
  var long: Float { l.last! }
  func en(_ s: Float) -> (V, V) { if s <= 0 { let d = simd_normalize(pts[1] - pts[0]), p = pts[0] + d * s; return (V(p.x, 0, p.y), V(d.x, 0, d.y)) }; if s >= long { let k = pts.count - 1, d = simd_normalize(pts[k] - pts[k - 1]), p = pts[k] + d * (s - long); return (V(p.x, 0, p.y), V(d.x, 0, d.y)) }
    var a = 0, b = l.count - 1; while b - a > 1 { let m = (a + b) / 2; if l[m] <= s { a = m } else { b = m } }; let k = (s - l[a]) / (l[b] - l[a]); let d = simd_normalize(pts[b] - pts[a]), p = pts[a] + (pts[b] - pts[a]) * k; return (V(p.x, 0, p.y), V(d.x, 0, d.y)) }
  func proche(_ p: SIMD2<Float>) -> (Float, Float) { var m: Float = 1e9, s: Float = 0; for i in stride(from: 0, to: pts.count, by: 4) { let d = simd_distance_squared(pts[i], p); if d < m { m = d; s = l[i] } }; return (sqrtf(m), s) } }

// une prise unique : chaque cadrage glisse vers le suivant
struct Cadre { let debut: Double, glisse: Double, oeil: (Double) -> V, vise: (Double) -> V, angle: (Double) -> Double; var haut: Float = 0 }
func filme(_ s: Scene, _ cs: [Cadre]) { func etat(_ t: Double) -> (V, V, Double) { var o = cs[0].oeil(t), v = cs[0].vise(t), a = cs[0].angle(t)
    for c in cs.dropFirst() where t > c.debut { let x = clamp((t - c.debut) / c.glisse), k = x * x * x * (x * (6 * x - 15) + 10); o = mix(o, c.oeil(t), k) + V(0, c.haut * Float(sin(.pi * k)), 0); v = mix(v, c.vise(t), k); a = mix(a, c.angle(t), k) }; return (o, v, a) }
  s.oeil = { etat($0).0 }; s.vise = { etat($0).1 }; s.angle = { etat($0).2 } }
