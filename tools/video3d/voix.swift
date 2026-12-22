import AVFoundation
import Accelerate
// Traitement « studio » de la voix : intonation plus vivante (PSOLA, le timbre ne bouge pas), sourire, chaleur, souffle, rire.
// usage : voix sortie.wav plan.tsv     (WAV mono 44,1 kHz en entrée ; une ligne par morceau)
//   dit   \t fichier \t demi-tons \t intonation \t débit \t formants \t gain dB \t blanc après (s) \t souffle avant (0/1)
//   rire  \t fichier « ah » \t f0 de départ \t éclats \t gain dB \t blanc après \t variante
let sr = 44100.0
func fail(_ m: String) -> Never { FileHandle.standardError.write((m + "\n").data(using: .utf8)!); exit(1) }
func load(_ p: String) -> [Float] {
  guard let f = try? AVAudioFile(forReading: URL(fileURLWithPath: p)) else { fail("lecture impossible : \(p)") }
  let b = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length))!
  try! f.read(into: b)
  return Array(UnsafeBufferPointer(start: b.floatChannelData![0], count: Int(b.frameLength)))
}
var seed: UInt32 = 90210
func rnd() -> Float { seed = seed &* 1664525 &+ 1013904223; return Float(seed >> 8) / Float(1 << 24) * 2 - 1 }

// ---- hauteur de la voix, toutes les 5 ms (0 = son sans hauteur : s, ch, f, silence)
let hop = Int(sr * 0.005)
func track(_ x: [Float]) -> [Float] {
  let D = 4, fs = sr / Double(D); var y = [Float](); y.reserveCapacity(x.count / D + 1)
  var lp: Float = 0, lp2: Float = 0
  for i in 0..<x.count { lp += 0.12 * (x[i] - lp); lp2 += 0.12 * (lp - lp2); if i % D == 0 { y.append(lp2) } }
  let W = Int(fs * 0.032), lo = Int(fs / 330), hi = Int(fs / 68), n = x.count / hop
  let peak = y.map(abs).max() ?? 1
  var f = [Float](repeating: 0, count: n)
  y.withUnsafeBufferPointer { p in
    for k in 0..<n {
      let c = k * hop / D, a = c - (W + hi) / 2; if a < 0 || a + W + hi >= y.count { continue }
      var e0: Float = 0; vDSP_svesq(p.baseAddress! + a, 1, &e0, vDSP_Length(W)); if e0 / Float(W) < peak * peak * 0.0009 { continue }
      var r = [Float](repeating: 0, count: hi + 1); var best: Float = 0
      for L in lo...hi { var d: Float = 0, e: Float = 0
        vDSP_dotpr(p.baseAddress! + a, 1, p.baseAddress! + a + L, 1, &d, vDSP_Length(W)); vDSP_svesq(p.baseAddress! + a + L, 1, &e, vDSP_Length(W))
        r[L] = d / sqrtf(e0 * e + 1e-12); best = max(best, r[L]) }
      if best < 0.62 { continue }
      // premier grand pic (évite de tomber une octave trop bas)
      for L in (lo + 1)..<hi where r[L] > best * 0.9 && r[L] >= r[L - 1] && r[L] >= r[L + 1] {
        let den = r[L - 1] - 2 * r[L] + r[L + 1]; let o = den == 0 ? 0 : 0.5 * (r[L - 1] - r[L + 1]) / den
        f[k] = Float(fs) / (Float(L) + o); break }
    }
  }
  var g = f
  for k in 2..<max(3, n - 2) where n > 5 { let w = f[(k - 2)...(k + 2)].filter { $0 > 0 }.sorted(); g[k] = w.count >= 3 ? w[w.count / 2] : 0 }
  return g
}
func median(_ f: [Float]) -> Float { let v = f.filter { $0 > 0 }.sorted(); return v.isEmpty ? 130 : v[v.count / 2] }

// ---- PSOLA : change hauteur et débit sans toucher au timbre
func psola(_ x: [Float], _ f0: [Float], tempo: Double, target: (Int, Float) -> Float) -> [Float] {
  func fAt(_ i: Int) -> Float { let k = min(f0.count - 1, max(0, i / hop)); return f0.isEmpty ? 0 : f0[k] }
  // repères d'analyse : un par période
  var marks: [(Int, Int, Bool)] = []; var i = 0; var last = -1
  while i < x.count {
    let f = fAt(i)
    if f > 0 {
      let P = Int(Float(sr) / f)
      let c = last >= 0 ? last + P : i, w = last >= 0 ? P / 5 : P / 2
      var bi = min(max(c, 0), x.count - 1); var bv: Float = -1
      for j in max(0, c - w)...max(max(0, c - w), min(x.count - 1, c + w)) where x[j] > bv { bv = x[j]; bi = j }
      if let m = marks.last, bi <= m.0 { bi = min(x.count - 1, m.0 + P) }
      marks.append((bi, P, true)); last = bi; i = bi + P * 3 / 4 
    } else { let P = Int(sr * 0.006); marks.append((i, P, false)); last = -1; i += P }
    if marks.count > 400_000 { break }
  }
  let N = Int(Double(x.count) / tempo); var y = [Float](repeating: 0, count: N + 4096), nrm = y
  var ts = 0.0, m = 0
  while ts < Double(N) && !marks.isEmpty {
    let ta = Int(ts * tempo)
    while m + 1 < marks.count && abs(marks[m + 1].0 - ta) <= abs(marks[m].0 - ta) { m += 1 }
    let (c, P, v) = marks[m]
    let Pn = v ? Double(sr) / Double(target(min(f0.count - 1, ta / hop), fAt(c) > 0 ? fAt(c) : Float(sr) / Float(P))) : Double(P)
    let H = v ? P : P
    let o = Int(ts)
    for j in -H..<H { let a = c + j, b = o + j; if a < 0 || a >= x.count || b < 0 || b >= y.count { continue }
      let w = 0.5 + 0.5 * cosf(.pi * Float(j) / Float(H)); y[b] += x[a] * w; nrm[b] += w }
    ts += max(20, Pn)
  }
  for j in 0..<y.count { y[j] /= max(0.5, nrm[j]) }
  return Array(y[0..<N])
}
func resample(_ x: [Float], _ a: Double) -> [Float] { // a > 1 : formants plus hauts, durée / a
  if abs(a - 1) < 1e-4 { return x }
  return (0..<Int(Double(x.count - 3) / a)).map { k in let p = Double(k) * a; let i = Int(p); let f = Float(p - Double(i))
    let a0 = x[max(0, i - 1)], b = x[i], c = x[i + 1], d = x[min(x.count - 1, i + 2)]
    return b + 0.5 * f * (c - a0 + f * (2 * a0 - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a0))) }
}
func trim(_ x: [Float], _ before: Double, _ after: Double) -> [Float] {
  let pk = x.map(abs).max() ?? 0; let th = pk * 0.025
  guard pk > 0, let a = x.firstIndex(where: { abs($0) > th }), let b = x.lastIndex(where: { abs($0) > th }) else { return x }
  var y = Array(x[max(0, a - Int(sr * before))...min(x.count - 1, b + Int(sr * after))]); let n = min(220, y.count / 4)
  for i in 0..<n { let g = Float(i) / Float(n); y[i] *= g; y[y.count - 1 - i] *= g }
  return y
}

// ---- filtres (RBJ)
struct Bq { var b0: Float, b1: Float, b2: Float, a1: Float, a2: Float
  func run(_ x: [Float]) -> [Float] { var z1: Float = 0, z2: Float = 0; return x.map { v in let y = b0 * v + z1; z1 = b1 * v - a1 * y + z2; z2 = b2 * v - a2 * y; return y } }
  static func mk(_ k: String, _ f: Double, _ q: Double, _ db: Double) -> Bq {
    let A = pow(10, db / 40), w = 2 * .pi * f / sr, c = cos(w), al = sin(w) / (2 * q); var b = [0.0, 0, 0], a = [0.0, 0, 0]; let s = 2 * sqrt(A) * al
    switch k {
    case "hp": b = [(1 + c) / 2, -(1 + c), (1 + c) / 2]; a = [1 + al, -2 * c, 1 - al]
    case "lp": b = [(1 - c) / 2, 1 - c, (1 - c) / 2]; a = [1 + al, -2 * c, 1 - al]
    case "no": b = [1, -2 * c, 1]; a = [1 + al, -2 * c, 1 - al]
    case "bp": b = [al, 0, -al]; a = [1 + al, -2 * c, 1 - al]
    case "ls": b = [A * ((A + 1) - (A - 1) * c + s), 2 * A * ((A - 1) - (A + 1) * c), A * ((A + 1) - (A - 1) * c - s)]; a = [(A + 1) + (A - 1) * c + s, -2 * ((A - 1) + (A + 1) * c), (A + 1) + (A - 1) * c - s]
    case "hs": b = [A * ((A + 1) + (A - 1) * c + s), -2 * A * ((A - 1) + (A + 1) * c), A * ((A + 1) + (A - 1) * c - s)]; a = [(A + 1) - (A - 1) * c + s, 2 * ((A - 1) - (A + 1) * c), (A + 1) - (A - 1) * c - s]
    default: b = [1 + al * A, -2 * c, 1 - al * A]; a = [1 + al / A, -2 * c, 1 - al / A] }
    return Bq(b0: Float(b[0] / a[0]), b1: Float(b[1] / a[0]), b2: Float(b[2] / a[0]), a1: Float(a[1] / a[0]), a2: Float(a[2] / a[0])) }
}

// la voix du Mac est fabriquée à 24 kHz : un sifflement fixe traîne à 12 kHz, on le retire (coupe-bande + passe-bas raide)
func propre(_ x: [Float]) -> [Float] { var y = Bq.mk("no", 12000, 6, 0).run(x); for q in [0.5098, 0.6013, 0.8999, 2.5629] { y = Bq.mk("lp", 10800, q, 0).run(y) }; return y }

// ---- enveloppe du timbre (LPC) : sert à fabriquer un vrai « h » soufflé, avec la bouche de cette voix
func lpc(_ s: [Float], _ p: Int) -> [Float] {
  let n = s.count; let w = s.enumerated().map { $1 * (0.5 - 0.5 * cosf(2 * .pi * Float($0) / Float(n))) }
  var r = (0...p).map { k in (0..<(n - k)).reduce(Float(0)) { $0 + w[$1] * w[$1 + k] } }; r[0] *= 1.0005
  var a = [Float](repeating: 0, count: p + 1); a[0] = 1; var e = r[0]
  for i in 1...p { var k = r[i]; for j in 1..<max(1, i) where i > 1 { k += a[j] * r[i - j] }; k = -k / e
    var b = a; for j in 1..<max(1, i) where i > 1 { b[j] = a[j] + k * a[i - j] }; b[i] = k; a = b; e *= 1 - k * k }
  return a
}
func souffle(_ a: [Float], _ dur: Double, _ amp: Float, _ env: (Float) -> Float) -> [Float] {
  let n = Int(dur * sr); var y = [Float](repeating: 0, count: n), hist = [Float](repeating: 0, count: a.count); var prev: Float = 0
  for i in 0..<n { let v = rnd(); var o = v - 0.6 * prev; prev = v; for j in 1..<a.count { o -= a[j] * hist[j - 1] }
    for j in stride(from: a.count - 1, to: 0, by: -1) { hist[j] = hist[j - 1] }; hist[0] = o; y[i] = o }
  let rms = sqrtf(y.reduce(0) { $0 + $1 * $1 } / Float(n)); for i in 0..<n { y[i] *= amp / max(rms, 1e-6) * env(Float(i) / Float(n)) }
  return y
}
func vowel(_ s: [Float]) -> (seg: [Float], f0: [Float], a: [Float]) {
  let f = track(s); var e = 0, bestE: Float = 0
  for k in 0..<f.count where f[k] > 0 { let i = k * hop; let w = s[i..<min(s.count, i + 1500)].reduce(0) { $0 + $1 * $1 }; if w > bestE { bestE = w; e = i } }
  let c = min(max(e, 1500), s.count - 3000); return (s, f, lpc(Array(s[(c - 700)..<(c + 1348)]), 44))
}
// rire : éclats irréguliers, attaque soufflée, hauteur qui monte vite puis retombe, inspiration à la fin
func rire(_ src: [Float], f0: Float, n: Int, variante: Int) -> [Float] {
  seed = UInt32(777 + variante * 991)
  let v = vowel(src); let vo = v.f0.indices.filter { v.f0[$0] > 0 }; guard let v0 = vo.first, let v1 = vo.last else { return [] }
  let core = Array(src[(v0 * hop)..<min(src.count, v1 * hop)]), cf = Array(v.f0[v0..<v1])
  var out = [Float](repeating: 0, count: Int(sr * (0.9 + 0.26 * Double(n)))); var at = 0.03
  let rmsC = sqrtf(core.reduce(0) { $0 + $1 * $1 } / Float(core.count))
  for k in 0..<n {
    let u = Float(k) / Float(max(1, n - 1)); let pulse = 0.082 - 0.012 * Double(u) + 0.012 * Double(rnd())
    let top = f0 * (k == 0 ? 0.93 : 1.06 - 0.34 * u) * (1 + 0.05 * rnd())
    let tempo = Double(core.count) / sr / (pulse * 1.25)
    var p = psola(core, cf, tempo: max(0.5, min(3.2, tempo)), target: { i, _ in let q = Float(i) / Float(max(1, cf.count)); return top * (0.9 + 0.16 * sinf(.pi * min(1, q * 1.3)) - 0.16 * q) * (1 + 0.012 * rnd()) })
    p = Array(p.prefix(Int(pulse * 1.25 * sr)))
    let g = powf(10, (-(k == 0 ? 2 : 0) - 9 * u * u + 1.2 * rnd()) / 20)
    let h = souffle(v.a, 0.075 + pulse, rmsC * 0.34, { t in t < 0.4 ? powf(sinf(.pi / 2 * t / 0.4), 1.5) : max(0, 1 - (t - 0.4) / 0.6) * 0.75 })
    let i0 = Int(at * sr); for (j, s) in h.enumerated() where i0 + j < out.count { out[i0 + j] += s * g }
    let i1 = i0 + Int(0.05 * sr)
    for (j, s) in p.enumerated() where i1 + j < out.count { let q = Float(j) / Float(p.count); out[i1 + j] += s * g * min(1, q / 0.16) * powf(cosf(.pi / 2 * q), 0.7) }
    at += 0.172 + 0.05 * Double(u) + 0.014 * Double(rnd())
  }
  let ins = souffle(v.a, 0.34, rmsC * 0.13, { t in sinf(.pi * powf(t, 0.7)) }); let i0 = Int((at + 0.05) * sr)
  for (j, s) in Bq.mk("hp", 900, 0.7, 0).run(ins).enumerated() where i0 + j < out.count { out[i0 + j] += s }
  return trim(out, 0.02, 0.1)
}

// ---- chaîne studio : grave nettoyé, chaleur, présence, sibilantes adoucies, compression, petite pièce
func studio(_ x0: [Float]) -> [Float] {
  var x = Bq.mk("hp", 75, 0.7, 0).run(x0)
  x = Bq.mk("ls", 190, 0.8, 1.8).run(x); x = Bq.mk("pk", 420, 1.1, -1.8).run(x); x = Bq.mk("pk", 3300, 0.9, 1.6).run(x); x = Bq.mk("hs", 9500, 0.7, 2.2).run(x)
  let s = Bq.mk("bp", 6800, 1.1, 0).run(x); var es: Float = 0
  for i in 0..<x.count { es = max(abs(s[i]), es * 0.9975); if es > 0.085 { x[i] -= s[i] * (1 - powf(0.085 / es, 0.7)) } }
  var env: Float = 0; let th: Float = 0.16
  for i in 0..<x.count { let a = abs(x[i]); env += (a > env ? 0.012 : 0.00025) * (a - env); let g = env > th ? powf(th / env, 0.5) : 1; x[i] *= g * 1.5; x[i] = tanhf(x[i] * 1.05) / 1.05 }
  // premières réflexions d'une petite pièce : la voix n'est plus « collée au micro »
  var y = x + [Float](repeating: 0, count: Int(sr * 0.12)); let lp = Bq.mk("hs", 3500, 0.7, -7).run(x)
  for (d, g) in [(0.0071, 0.055), (0.0113, -0.045), (0.0179, 0.038), (0.0253, -0.03), (0.0371, 0.024), (0.0517, 0.016), (0.0713, 0.01)] as [(Double, Float)] { let k = Int(d * sr); for i in 0..<lp.count { y[i + k] += lp[i] * g } }
  return y
}

let args = CommandLine.arguments
guard args.count == 3, let plan = try? String(contentsOfFile: args[2], encoding: .utf8) else { fail("usage : voix sortie.wav plan.tsv") }
var mix: [Float] = []
for line in plan.split(separator: "\n") {
  let f = line.split(separator: "\t").map(String.init); let src = propre(load(f[1]))
  if f[0] == "rire" {
    let y = rire(src, f0: Float(f[2])!, n: Int(f[3])!, variante: Int(f[6])!); let pk = y.map(abs).max() ?? 1; let g = 0.62 / pk * powf(10, Float(f[4])! / 20)
    mix += y.map { $0 * g }; mix += [Float](repeating: 0, count: Int(sr * Double(f[5])!)); continue
  }
  let st = Float(f[2])!, k = Float(f[3])!, tempo = Double(f[4])!, form = Double(f[5])!, gdb = Float(f[6])!, gap = Double(f[7])!
  let x = resample(src, form), f0 = track(x), med = median(f0), sh = powf(2, st / 12) / Float(form)
  // intonation : les montées et descentes naturelles de la phrase sont amplifiées autour de la hauteur moyenne
  var y = psola(x, f0, tempo: tempo / form, target: { _, v in max(70, min(330, med * sh * powf(v / med, k))) })
  y = trim(y, 0.04, 0.1)
  let rms = sqrtf(y.reduce(0) { $0 + $1 * $1 } / Float(max(1, y.count))); let g = 0.115 / max(rms, 1e-5) * powf(10, gdb / 20)
  if f.count > 8, f[8] == "1" { let a = vowel(src).a; let b = Bq.mk("hp", 700, 0.7, 0).run(souffle(a, 0.26, 0.012, { t in powf(sinf(.pi * powf(t, 0.75)), 1.4) })); mix += b + [Float](repeating: 0, count: Int(sr * 0.04)) }
  mix += y.map { $0 * g }; mix += [Float](repeating: 0, count: Int(sr * gap))
}
var out = studio(mix); let pk = out.map(abs).max() ?? 1; let g = 0.88 / max(pk, 0.5); for i in 0..<out.count { out[i] *= g }
var d = Data(); func w32(_ v: Int) { var x = UInt32(v).littleEndian; d.append(Data(bytes: &x, count: 4)) }; func w16(_ v: Int) { var x = UInt16(v).littleEndian; d.append(Data(bytes: &x, count: 2)) }
d.append("RIFF".data(using: .ascii)!); w32(36 + out.count * 2); d.append("WAVEfmt ".data(using: .ascii)!); w32(16); w16(1); w16(1); w32(44100); w32(88200); w16(2); w16(16); d.append("data".data(using: .ascii)!); w32(out.count * 2)
out.map { Int16(max(-1, min(1, $0)) * 32767) }.withUnsafeBufferPointer { d.append(Data(buffer: $0)) }
try! d.write(to: URL(fileURLWithPath: args[1]))
