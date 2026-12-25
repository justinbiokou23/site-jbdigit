// Synthétiseur JBDigit : musique originale + effets sonores calés sur les scènes.
// Compilé par video.pl :  swiftc -O audio.swift -o build/audio   puis   build/audio spec.json sortie.wav
// spec.json : { duration, style, drop, cta, events: [{t, k, d}] }
import Foundation

struct Ev: Decodable { let t: Double; let k: String; let d: Double?; let f: String? }
struct Spec: Decodable { let duration: Double; let style: String; let drop: Double; let cta: Double; let events: [Ev]
  var sansfx: Bool?, silence: [Double]? }   // sansfx : voix + musique seulement ; silence : la musique s'arrête puis revient

let args = CommandLine.arguments
let spec = try! JSONDecoder().decode(Spec.self, from: Data(contentsOf: URL(fileURLWithPath: args[1])))
let sr = 44100.0
let N = Int((spec.duration + 0.05) * sr)

// ------------------------------------------------------------------ bus
final class Bus { var l = [Float](repeating: 0, count: N); var r = [Float](repeating: 0, count: N) }
let drums = Bus(), music = Bus(), sfx = Bus(), send = Bus(), voice = Bus()

// lit un WAV 16 bits mono 44,1 kHz (produit par afconvert)
func loadWav(_ path: String) -> [Float] {
  guard let d = FileManager.default.contents(atPath: path) else { return [] }
  let b = [UInt8](d); var i = 12
  while i + 8 <= b.count {
    let id = String(bytes: b[i..<i + 4], encoding: .ascii) ?? ""
    let size = Int(b[i + 4]) | Int(b[i + 5]) << 8 | Int(b[i + 6]) << 16 | Int(b[i + 7]) << 24
    if id == "data" {
      let n = min(size, b.count - i - 8) / 2
      return (0..<n).map { k in Float(Int16(bitPattern: UInt16(b[i + 8 + 2 * k]) | UInt16(b[i + 9 + 2 * k]) << 8)) / 32768 }
    }
    i += 8 + size + (size & 1)
  }
  return []
}

func put(_ bus: Bus, _ at: Double, _ s: [Float], _ gain: Float, pan: Float = 0, rev: Float = 0) {
  let i0 = Int(at * sr)
  let a = Double(pan + 1) * .pi / 4
  let gl = gain * Float(cos(a)) * 1.414, gr = gain * Float(sin(a)) * 1.414
  for j in 0..<s.count {
    let i = i0 + j; if i < 0 || i >= N { continue }
    bus.l[i] += s[j] * gl; bus.r[i] += s[j] * gr
    if rev > 0 { send.l[i] += s[j] * gl * rev; send.r[i] += s[j] * gr * rev }
  }
}

var seed: UInt32 = 22_9019_7307
func noise() -> Float { seed = seed &* 1_664_525 &+ 1_013_904_223; return Float(Int32(bitPattern: seed)) / Float(Int32.max) }
func len(_ s: Double) -> Int { max(1, Int(s * sr)) }
func mtof(_ m: Double) -> Double { 440 * pow(2, (m - 69) / 12) }
final class LP { var y: Float = 0; let a: Float; init(_ hz: Double) { a = Float(1 - exp(-2 * .pi * hz / sr)) }; func f(_ x: Float) -> Float { y += a * (x - y); return y } }
func lpCoef(_ hz: Double) -> Float { Float(1 - exp(-2 * .pi * max(20, hz) / sr)) }

// ------------------------------------------------------------------ batterie
func kick(_ punch: Double = 1) -> [Float] {
  let n = len(0.42); var ph = 0.0
  return (0..<n).map { i in let t = Double(i) / sr
    ph += 2 * .pi * (44 + 120 * punch * exp(-t / 0.028)) / sr
    return Float(sin(ph) * exp(-t / 0.13) + (t < 0.004 ? 0.4 * Double(noise()) : 0)) }
}
func clap() -> [Float] {
  let n = len(0.25); let hp = LP(900), lp = LP(5000)
  return (0..<n).map { i in let t = Double(i) / sr
    var e = exp(-t / 0.09) * 0.6
    for o in [0.0, 0.011, 0.023] where t >= o { e += exp(-(t - o) / 0.008) }
    let x = noise(); return lp.f(x - hp.f(x)) * Float(e) * 0.8 }
}
func hat(_ open: Bool = false) -> [Float] {
  let n = len(open ? 0.22 : 0.05); let lp = LP(7000)
  return (0..<n).map { i in let t = Double(i) / sr; let x = noise(); return (x - lp.f(x)) * Float(exp(-t / (open ? 0.07 : 0.014))) }
}
func shaker() -> [Float] {
  let n = len(0.09); let lp = LP(5500)
  return (0..<n).map { i in let t = Double(i) / sr; let x = noise(); return (x - lp.f(x)) * Float(min(1, t / 0.012) * exp(-t / 0.025)) }
}
func rim() -> [Float] {
  let n = len(0.05)
  return (0..<n).map { i in let t = Double(i) / sr; return Float(sin(2 * .pi * 1750 * t) * exp(-t / 0.012) + 0.3 * Double(noise()) * exp(-t / 0.003)) }
}

// ------------------------------------------------------------------ instruments
func bass(_ f: Double, _ dur: Double, cutoff: Double = 420) -> [Float] {
  let n = len(dur + 0.05); let lp = LP(cutoff); var p = 0.0
  return (0..<n).map { i in let t = Double(i) / sr
    p += f / sr; let saw = Float(2 * (p - floor(p)) - 1)
    let env = Float(min(1, t / 0.006) * (t < dur ? 1 : exp(-(t - dur) / 0.015)))
    return (lp.f(saw) * 0.7 + Float(sin(2 * .pi * f * t)) * 0.6) * env }
}
func logdrum(_ f: Double) -> [Float] {
  let n = len(0.5); var ph = 0.0
  return (0..<n).map { i in let t = Double(i) / sr
    ph += 2 * .pi * f * (1 + 0.9 * exp(-t / 0.018)) / sr
    return Float(tanh(2.4 * sin(ph) * exp(-t / 0.2)) * 0.8) }
}
func pad(_ notes: [Double], _ dur: Double, cutoff: Double = 1400) -> [Float] {
  let n = len(dur + 0.6); var out = [Float](repeating: 0, count: n)
  for m in notes { for det in [-0.08, 0.0, 0.08] {
    let f = mtof(m + det); var p = Double(noise() + 1) / 2; let lp = LP(cutoff)
    for i in 0..<n { let t = Double(i) / sr
      p += f / sr; let saw = Float(2 * (p - floor(p)) - 1)
      let env = min(1, t / 0.25) * (t < dur ? 1 : exp(-(t - dur) / 0.2))
      out[i] += lp.f(saw) * Float(env) * 0.11 } } }
  return out
}
func epiano(_ notes: [Double], _ dur: Double) -> [Float] {
  let n = len(dur + 0.8); var out = [Float](repeating: 0, count: n)
  for m in notes { let f = mtof(m)
    for i in 0..<n { let t = Double(i) / sr
      let env = min(1, t / 0.004) * exp(-t / 0.6) * (t < dur ? 1 : exp(-(t - dur) / 0.12))
      out[i] += Float((sin(2 * .pi * f * t) + 0.25 * sin(4 * .pi * f * t) * exp(-t / 0.08)) * env * (1 + 0.15 * sin(2 * .pi * 5 * t)) * 0.22) } }
  return out
}
func pluck(_ m: Double, _ dur: Double = 0.3) -> [Float] {
  let f = mtof(m); let n = len(dur + 0.2); var y: Float = 0; var p = 0.0
  return (0..<n).map { i in let t = Double(i) / sr
    p += f / sr; let sq: Float = (p - floor(p)) < 0.5 ? 1 : -1
    y += lpCoef(300 + 5000 * exp(-t / 0.05)) * (sq - y)
    return y * Float(exp(-t / (dur * 0.5))) * 0.35 }
}
func bell(_ f: Double, _ dec: Double = 0.7) -> [Float] {
  let n = len(dec * 3)
  return (0..<n).map { i in let t = Double(i) / sr
    return Float((sin(2 * .pi * f * t) + 0.35 * sin(2 * .pi * f * 2.76 * t) * exp(-t / 0.12)) * exp(-t / dec) * min(1, t / 0.002) * 0.4) }
}

// ------------------------------------------------------------------ effets
func sweepNoise(_ dur: Double, _ c0: Double, _ c1: Double, rising: Bool) -> [Float] {
  let n = len(dur); var y: Float = 0; var y2: Float = 0
  return (0..<n).map { i in let x = Double(i) / Double(n)
    let shape = rising ? pow(x, 2.2) : sin(.pi * x)
    let c = c0 + (c1 - c0) * shape
    y += lpCoef(c) * (noise() - y); y2 += lpCoef(c * 0.25) * (y - y2)
    return (y - y2) * Float(rising ? pow(x, 1.6) : pow(sin(.pi * x), 1.5)) }
}
func whoosh() -> [Float] { sweepNoise(0.6, 250, 5500, rising: false).map { $0 * 1.6 } }
func riser(_ dur: Double) -> [Float] {
  let a = sweepNoise(dur, 300, 9000, rising: true); var ph = 0.0
  return (0..<a.count).map { i in let x = Double(i) / Double(a.count)
    ph += 2 * .pi * (180 + 1100 * x * x) / sr
    return a[i] * 1.3 + Float(sin(ph) * pow(x, 2) * 0.25) }
}
func impact() -> [Float] {
  let n = len(1.4); var ph = 0.0; let lp = LP(2500)
  return (0..<n).map { i in let t = Double(i) / sr
    ph += 2 * .pi * (32 + 90 * exp(-t / 0.05)) / sr
    return Float(sin(ph) * exp(-t / 0.45)) + lp.f(noise()) * Float(exp(-t / 0.35)) * 0.7 }
}
func blip(_ f0: Double, _ f1: Double, _ dur: Double, _ g: Float = 0.5) -> [Float] {
  let n = len(dur); var ph = 0.0
  return (0..<n).map { i in let x = Double(i) / Double(n)
    ph += 2 * .pi * (f0 + (f1 - f0) * x) / sr
    return Float(sin(ph) * (1 - x) * min(1, x * 30)) * g }
}
func tick() -> [Float] { (0..<len(0.012)).map { i in let t = Double(i) / sr; return (noise() * 0.5 + Float(sin(2 * .pi * 3200 * t))) * Float(exp(-t / 0.0025)) * 0.5 } }
func buzz() -> [Float] {
  var out = [Float](repeating: 0, count: len(0.34)); let lp = LP(1800)
  for (o, f) in [(0.0, 330.0), (0.17, 220.0)] { for j in 0..<len(0.13) { let t = Double(j) / sr
    let sq: Float = sin(2 * .pi * f * t) > 0 ? 1 : -1; let i = len(o) + j; if i < out.count { out[i] += lp.f(sq) * Float(exp(-t / 0.08)) * 0.35 } } }
  return out
}
func scratch(_ dur: Double) -> [Float] {
  let n = len(dur); var y: Float = 0; var y2: Float = 0
  return (0..<n).map { i in let t = Double(i) / sr
    y += lpCoef(5200) * (noise() - y); y2 += lpCoef(1600) * (y - y2)
    let stroke = max(0, sin(2 * .pi * 6.5 * t)) * (0.6 + 0.4 * sin(2 * .pi * 1.7 * t))
    return (y - y2) * Float(stroke) * 0.9 }
}
func sparkle() -> [Float] {
  var out = [Float](repeating: 0, count: len(1.4))
  for k in 0..<9 { let b = bell([2093.0, 2637.0, 3136.0, 4186.0][k % 4] * (k > 4 ? 1.5 : 1), 0.25); let o = len(0.05 * Double(k))
    for j in 0..<b.count where o + j < out.count { out[o + j] += b[j] * 0.45 } }
  return out
}
func chime() -> [Float] {
  var out = [Float](repeating: 0, count: len(2.0))
  for (k, m) in [84.0, 88.0, 91.0, 96.0].enumerated() { let b = bell(mtof(m), 0.6); let o = len(0.075 * Double(k))
    for j in 0..<b.count where o + j < out.count { out[o + j] += b[j] * 0.7 } }
  return out
}
func ding() -> [Float] {
  var out = bell(1318.5, 0.5); let b = bell(1975.5, 0.6); let o = len(0.09)
  out += [Float](repeating: 0, count: o)
  for j in 0..<b.count where o + j < out.count { out[o + j] += b[j] }
  return out.map { $0 * 0.8 }
}

// effets des vidéos 3D
func melange(_ dur: Double, _ parts: [(Double, [Float], Float)]) -> [Float] { var o = [Float](repeating: 0, count: len(dur)); for (t, p, g) in parts { let k = Int(t * sr); for j in 0..<p.count where k + j < o.count { o[k + j] += p[j] * g } }; return o }
func bouffee(_ dur: Double, _ lo: Double, _ hi: Double, _ dec: Double, att: Double = 0.002) -> [Float] { let a = LP(hi), b = LP(lo); return (0..<len(dur)).map { i in let t = Double(i) / sr; let x = a.f(noise()); return (x - b.f(x)) * Float(min(1, t / att) * exp(-t / dec)) } }
// foule : bruit filtré autour de deux voyelles, avec des vagues lentes
func foule(_ dur: Double, _ pic: Double) -> [Float] { let a = LP(1500), b = LP(420), c = LP(3200), d = LP(1700); var w: Float = 0; return (0..<len(dur)).map { i in let t = Double(i) / sr; let x = noise(); w += 0.0004 * (noise() * 14 - w); let u = a.f(x), v = c.f(x); let e = min(1, t / pic) * min(1, (dur - t) / (dur * 0.55)); return ((u - b.f(u)) * 1.5 + (v - d.f(v)) * 0.5) * Float(e) * (0.8 + 0.2 * w) } }
func sifflet() -> [Float] { let n = len(0.62); var ph = 0.0; return (0..<n).map { i in let t = Double(i) / sr; ph += 2 * .pi * (2750 + 130 * sin(2 * .pi * 33 * t)) / sr; let e = min(1, t / 0.01) * min(1, (0.62 - t) / 0.05) * (t > 0.16 && t < 0.21 ? 0.1 : 1); return (Float(sin(ph) * (0.75 + 0.25 * sin(2 * .pi * 33 * t))) * 0.5 + noise() * 0.05) * Float(e) } }
func coup() -> [Float] { var ph = 0.0; return (0..<len(0.5)).map { i in let t = Double(i) / sr; ph += 2 * .pi * (48 + 60 * exp(-t / 0.04)) / sr; return Float(sin(ph) * exp(-t / 0.1) * min(1, t / 0.004)) } }
func sonnerie() -> [Float] { var o: [(Double, [Float], Float)] = []; for r in 0..<2 { for k in 0..<4 { o.append((Double(r) * 0.62 + Double(k) * 0.085, bell([1046.5, 1318.5, 1568, 1318.5][k], 0.14), 0.7)) } }; return melange(1.5, o) }
func vibreur(_ dur: Double) -> [Float] { let lp = LP(520); return (0..<len(dur)).map { i in let t = Double(i) / sr; let on = t.truncatingRemainder(dividingBy: 0.75) < 0.48; return on ? lp.f(sin(2 * .pi * 155 * t) > 0 ? 0.8 : -0.8) * Float(min(1, t.truncatingRemainder(dividingBy: 0.75) / 0.03)) : lp.f(0) } }
func reacteur(_ dur: Double) -> [Float] { let a = LP(700), b = LP(90), c = LP(2600), d = LP(1500); return (0..<len(dur)).map { i in let t = Double(i) / sr, x = noise(); let u = a.f(x), v = c.f(x); let e = pow(sin(.pi * min(1, t / dur)), 0.7); return ((u - b.f(u)) * 1.6 + (v - d.f(v)) * 0.35) * Float(e) } }
func bris() -> [Float] { var o: [(Double, [Float], Float)] = [(0, bouffee(0.5, 2500, 9000, 0.07), 1.2)]; for k in 0..<16 { o.append((0.01 + Double(k * k) * 0.0028, bell(2600 + 260 * Double((k * 7) % 13), 0.05), 0.28)) }; return melange(1.2, o) }
func porte() -> [Float] { var ph = 0.0; let gr = (0..<len(0.7)).map { i -> Float in let t = Double(i) / sr; ph += (95 + 70 * t + 25 * sin(t * 21)) / sr; let p = ph - floor(ph); return Float((p < 0.12 ? 1 - p / 0.12 : 0) * sin(.pi * t / 0.7)) * 0.5 }; let l = LP(2400); return melange(1.1, [(0, bouffee(0.06, 800, 4000, 0.012), 1.0), (0.05, gr.map { l.f($0) }, 0.7), (0.72, coup(), 0.7)]) }

// ------------------------------------------------------------------ musique
struct Style { let bpm: Double; let chords: [[Double]]; let kind: String }
let styles: [String: Style] = [
  "vitrine": Style(bpm: 112, chords: [[62, 66, 69], [57, 61, 64], [59, 62, 66], [55, 59, 62]], kind: "pop"),
  "boutique": Style(bpm: 112, chords: [[57, 60, 64, 67], [53, 57, 60, 64], [60, 64, 67], [55, 59, 62, 65]], kind: "amapiano"),
  "seo": Style(bpm: 122, chords: [[52, 55, 59], [48, 52, 55], [55, 59, 62], [50, 54, 57]], kind: "tech"),
  "agence": Style(bpm: 124, chords: [[60, 64, 67], [55, 59, 62], [57, 60, 64], [53, 57, 60]], kind: "pop"),
  "afro": Style(bpm: 113, chords: [[62, 65, 69, 72], [58, 62, 65, 69], [60, 64, 67, 70], [57, 60, 64, 67]], kind: "amapiano"),
  "pulse": Style(bpm: 126, chords: [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62]], kind: "tech"),
  "sunny": Style(bpm: 118, chords: [[64, 68, 71], [61, 64, 68], [57, 61, 64], [59, 63, 66]], kind: "pop"),
]
let st = styles[spec.style] ?? styles["agence"]!
let beat = 60 / st.bpm, bar = beat * 4
let breakStart = spec.cta - 1.6

let muet: (Double, Double) = { if let q = spec.silence, q.count == 2 { return (q[0], q[1]) }; return (-9, -9) }()
func full(_ t: Double) -> Bool { if t >= muet.0 - 0.02 && t < muet.1 - 0.02 { return false }; return t >= spec.drop - 0.001 && (t < breakStart || t >= spec.cta - 0.001) }
func playing(_ t: Double) -> Bool { (t < muet.0 - 0.02 || t >= muet.1 - 0.02) && t >= 0 && t < spec.duration - 0.3 }

var kicks: [Double] = []
var b0 = spec.drop; while b0 > 0 { b0 -= bar }
var barIdx = 0
var t = b0
while t < spec.duration {
  let ch = st.chords[((barIdx % st.chords.count) + st.chords.count) % st.chords.count]
  let root = ch[0] - 24
  let intro = t < spec.drop - 0.001
  // nappe d'accords (toujours, plus douce pendant l'intro et la montée)
  if playing(t) {
    let inBreak = t >= breakStart - bar && t < spec.cta
    if st.kind == "amapiano" { put(music, t, pad(ch.map { $0 + 12 }, bar, cutoff: 900), 0.5, rev: 0.4) }
    else { put(music, t, pad(ch, bar, cutoff: intro ? 700 : (st.kind == "tech" ? 1100 : 1600)), inBreak ? 0.35 : 0.6, rev: 0.35) }
  }
  for s in 0..<16 {
    let ts = t + Double(s) * beat / 4
    if !playing(ts) { continue }
    let isFull = full(ts)
    switch st.kind {
    case "amapiano":
      if s % 2 == 0 || isFull { put(drums, ts, shaker(), s % 4 == 2 ? 0.28 : 0.16, pan: 0.3) }
      if isFull {
        if s % 4 == 0 { put(drums, ts, kick(0.7), 0.7); kicks.append(ts) }
        if s == 4 || s == 12 { put(drums, ts, rim(), 0.35, pan: -0.2) }
        if s == 7 || s == 15 { put(drums, ts, clap(), 0.25) }
        if [0, 3, 6, 10, 11, 14].contains(s) { put(music, ts, logdrum(mtof(root + (s == 11 ? 7 : (s == 14 ? 12 : 0)))), 0.55) }
      }
      if [2, 6, 10].contains(s) { put(music, ts, epiano(ch.map { $0 + 12 }, beat * 0.45), intro ? 0.35 : 0.5, pan: 0.15, rev: 0.3) }
    case "tech":
      if isFull {
        if s % 4 == 0 { put(drums, ts, kick(), 0.85); kicks.append(ts) }
        if s == 4 || s == 12 { put(drums, ts, clap(), 0.45) }
        put(music, ts, bass(mtof(root + (s % 4 == 2 ? 12 : 0)), beat / 4 * 0.8, cutoff: 600), s % 4 == 0 ? 0 : 0.35)
        if [0, 3, 6, 8, 11, 14].contains(s) { put(music, ts, pluck(ch[[0, 1, 2, 1, 2, 0][[0, 3, 6, 8, 11, 14].firstIndex(of: s)!]] + 12, 0.25), 0.3, pan: s % 2 == 0 ? -0.4 : 0.4, rev: 0.3) }
      }
      put(drums, ts, hat(), (s % 2 == 0 ? 0.12 : 0.22) * (isFull ? 1 : 0.6), pan: 0.25)
    default: // pop
      if isFull {
        if s % 4 == 0 { put(drums, ts, kick(), 0.8); kicks.append(ts) }
        if s == 4 || s == 12 { put(drums, ts, clap(), 0.42) }
        if s % 4 == 2 { put(music, ts, bass(mtof(root), beat * 0.45), 0.42) }
        if s == 14 { put(drums, ts, hat(true), 0.16, pan: 0.3) }
        if s % 2 == 0 { let arp = [0, 1, 2, 1, 2, 0, 1, 2][s / 2]; put(music, ts, pluck(ch[arp] + 12, 0.3), 0.28, pan: s % 4 == 0 ? -0.35 : 0.35, rev: 0.35) }
      }
      if s % 4 == 2 { put(drums, ts, hat(), isFull ? 0.22 : 0.12, pan: 0.25) }
    }
  }
  t += bar; barIdx += 1
  if muet.0 > 0 && t > muet.0 && t < muet.1 { t = muet.1; barIdx = 0 }   // la reprise tombe pile sur un premier temps
}

// ------------------------------------------------------------------ effets sonores
var voiceSpans: [(Double, Double)] = []
let pro = spec.events.contains { $0.k == "voixpro" }   // voix de studio : le fond lui laisse plus de place
if spec.sansfx != true { put(sfx, breakStart, riser(1.6), 0.5, rev: 0.2); put(sfx, spec.cta, impact(), 0.9, rev: 0.3) }
for e in spec.events {
  switch e.k {
  case "whoosh": put(sfx, e.t - 0.3, whoosh(), 0.42, pan: Float(noise() * 0.5))
  case "slide": put(sfx, e.t - 0.1, whoosh(), 0.36, pan: 0.4)
  case "tick": put(sfx, e.t, tick(), 0.32, pan: Float(noise() * 0.3))
  case "alert": put(sfx, e.t, buzz(), 0.5)
  case "pop": put(sfx, e.t, blip(520, 980, 0.07), 0.5, rev: 0.1)
  case "row": put(sfx, e.t, blip(660, 1320, 0.09), 0.5, rev: 0.15)
  case "rowx": put(sfx, e.t, blip(420, 260, 0.12), 0.55)
  case "bubble_in": put(sfx, e.t, blip(950, 620, 0.08, 0.6), 0.55)
  case "bubble_out": put(sfx, e.t, blip(700, 1250, 0.07, 0.6), 0.5)
  case "scratch": put(sfx, e.t, scratch(e.d ?? 1.2), 0.4, pan: -0.2)
  case "sparkle": put(sfx, e.t, sparkle(), 0.4, rev: 0.4)
  case "tap": put(sfx, e.t, tick(), 0.6)
  case "sheet": put(sfx, e.t - 0.05, sweepNoise(0.35, 400, 3000, rising: false), 0.4)
  case "success": put(sfx, e.t, chime(), 0.45, rev: 0.35)
  case "notif", "ding": put(sfx, e.t, ding(), 0.5, rev: 0.25)
  case "climb": put(sfx, e.t, riser(e.d ?? 1.8), 0.35); put(sfx, e.t + (e.d ?? 1.8), blip(800, 1600, 0.1), 0.5)
  case "chart": put(sfx, e.t, riser(e.d ?? 1.4), 0.28)
  case "stat": put(sfx, e.t, impact(), 0.55); put(sfx, e.t + 0.05, chime(), 0.35, rev: 0.35)
  case "rise": put(sfx, e.t, sweepNoise(0.9, 200, 2500, rising: false), 0.35)
  case "boum": put(sfx, e.t, impact(), 0.7, rev: 0.2)
  case "fete": put(sfx, e.t, bouffee(0.5, 500, 6000, 0.05), 0.55, rev: 0.25); put(sfx, e.t + 0.03, sparkle(), 0.35, rev: 0.3)
  case "but": put(sfx, e.t, foule(2.9, 0.22), 1.0, rev: 0.25)
  case "foule": put(sfx, e.t, foule(e.d ?? 4, 0.8), 0.32, rev: 0.2)
  case "sifflet": put(sfx, e.t, sifflet(), 0.3, rev: 0.25)
  case "frappe": put(sfx, e.t, coup(), 0.95); put(sfx, e.t, bouffee(0.08, 500, 3500, 0.015), 0.7)
  case "tictac": for k in 0..<max(1, Int((e.d ?? 2) / 0.5)) { put(sfx, e.t + Double(k) * 0.5, melange(0.06, [(0, bouffee(0.04, k % 2 == 0 ? 2200 : 1500, 7000, 0.006), 1.0), (0, blip(k % 2 == 0 ? 2100 : 1600, 1400, 0.02), 0.5)]), 0.5, rev: 0.12) }
  case "coeur": for k in 0..<max(1, Int((e.d ?? 2) / 0.95)) { put(sfx, e.t + Double(k) * 0.95, coup(), 0.75); put(sfx, e.t + Double(k) * 0.95 + 0.24, coup(), 0.5) }
  case "sonnerie": put(sfx, e.t, sonnerie(), 0.42, rev: 0.12)
  case "vibre": put(sfx, e.t, vibreur(e.d ?? 1.2), 0.3)
  case "casse": put(sfx, e.t, bris(), 0.6, rev: 0.25)
  case "avion": put(sfx, e.t, reacteur(e.d ?? 3), 0.45, rev: 0.1)
  case "clic": put(sfx, e.t, melange(0.2, [(0, bouffee(0.05, 1500, 8000, 0.008), 1.0), (0.075, bouffee(0.06, 1000, 6000, 0.012), 0.8)]), 0.8, rev: 0.08)
  case "spray": put(sfx, e.t, bouffee(0.75, 3000, 11000, 0.22, att: 0.03), 0.6, rev: 0.15)
  case "sonnette": put(sfx, e.t, melange(2.2, [(0, bell(2093, 0.75), 1.0), (0, bell(2100, 0.6), 0.5), (0, bouffee(0.03, 2000, 8000, 0.005), 0.6)]), 0.5, rev: 0.3)
  case "porte": put(sfx, e.t, porte(), 0.6, rev: 0.12)
  case "cadenas": put(sfx, e.t, melange(0.5, [(0, bouffee(0.05, 1200, 7000, 0.01), 1.0), (0.05, bell(1850, 0.07), 0.5), (0.06, coup(), 0.4)]), 0.8, rev: 0.15)
  case "erreur": put(sfx, e.t, buzz(), 0.45)
  case "voixpro":   // voix déjà travaillée en studio (tools/video3d/voix.swift) : posée telle quelle
    if let f = e.f { let s = loadWav(f); put(voice, e.t, s, 1.0); voiceSpans.append((e.t, e.t + Double(s.count) / sr)) }
  case "voice":
    if let f = e.f {
      // voix : léger filtre passe-haut (retire le grave sourd) + compression douce
      var hp: Float = 0
      let s = loadWav(f).map { x -> Float in hp += 0.012 * (x - hp); return tanhf((x - hp) * 1.6) }
      put(voice, e.t, s, 1.0)
      voiceSpans.append((e.t, e.t + Double(s.count) / sr))
    }
  default: break
  }
}

// ------------------------------------------------------------------ mixage
// compression « sidechain » : la musique s'efface un peu à chaque grosse caisse
var duck = [Float](repeating: 1, count: N)
for k in kicks { let i0 = Int(k * sr); for j in 0..<len(0.25) where i0 + j < N { let t = Double(j) / sr; duck[i0 + j] = min(duck[i0 + j], Float(1 - 0.55 * exp(-t / 0.09))) } }

// réverbération (Schroeder) sur le bus d'envoi
func reverb(_ x: [Float], _ off: Int) -> [Float] {
  var out = [Float](repeating: 0, count: N)
  for d in [1557, 1617, 1491, 1422] { var buf = [Float](repeating: 0, count: d + off); var idx = 0; var lpv: Float = 0
    for i in 0..<N { let y = buf[idx]; lpv = y * 0.6 + lpv * 0.4; buf[idx] = x[i] + lpv * 0.78; idx = (idx + 1) % buf.count; out[i] += y * 0.25 } }
  for d in [225, 556] { var buf = [Float](repeating: 0, count: d); var idx = 0
    for i in 0..<N { let b = buf[idx]; let y = -out[i] + b; buf[idx] = out[i] + b * 0.5; idx = (idx + 1) % d; out[i] = y } }
  return out
}
// arrêt net de la musique, puis une nappe seule, très basse, qui prépare le retour
if muet.0 > 0 { let i0 = Int(muet.0 * sr), i1 = Int(muet.1 * sr), q = len(0.35); for i in i0..<min(N, i1) { let g = max(0, 1 - Float(i - i0) / Float(q)); music.l[i] *= g; music.r[i] *= g; send.l[i] *= g; send.r[i] *= g }
  var t = muet.0 + 2.4, k = 0; while t < muet.1 - 0.05 { let d = min(bar * 2, muet.1 - t); let ch = st.chords[[2, 3][k % 2]]; put(music, t, pad(ch, d, cutoff: 520), 0.42, rev: 0.45); t += bar * 2; k += 1 } }
let rvL = reverb(send.l, 0), rvR = reverb(send.r, 23)

// la musique et les effets baissent pendant que la voix parle (rampes de 0,15 s)
var vduck = [Float](repeating: 1, count: N)
for (a, b) in voiceSpans {
  let i0 = Int((a - 0.15) * sr), i1 = Int((b + 0.25) * sr), ramp = len(0.15)
  for i in max(0, i0)..<min(N, i1) {
    let k = min(i - i0, i1 - i); let x = min(1, Float(k) / Float(ramp))
    vduck[i] = min(vduck[i], 1 - (pro ? 0.68 : 0.62) * x)
  }
}

var L = [Float](repeating: 0, count: N), R = [Float](repeating: 0, count: N)
let fadeIn = len(0.4), fadeOut = len(1.0)
for i in 0..<N {
  let v = vduck[i] * (pro ? 0.8 : 1), sv = pro ? 0.2 + 0.75 * v : 0.45 + 0.55 * v
  var l = ((music.l[i] * duck[i]) * 0.55 + drums.l[i] * 0.6 + rvL[i] * 0.5) * v + sfx.l[i] * 0.85 * sv + voice.l[i] * 0.95
  var r = ((music.r[i] * duck[i]) * 0.55 + drums.r[i] * 0.6 + rvR[i] * 0.5) * v + sfx.r[i] * 0.85 * sv + voice.r[i] * 0.95
  var g: Float = 1
  if i < fadeIn { g = Float(i) / Float(fadeIn) }
  if i > N - fadeOut { g = min(g, Float(N - i) / Float(fadeOut)) }
  l *= g; r *= g
  let q: Float = pro ? 0.85 : 1.15; L[i] = tanhf(l * q); R[i] = tanhf(r * q)
}
if ProcessInfo.processInfo.environment["JBDIGIT_DEBUG"] != nil {
  // écart voix / fond pendant que la voix parle
  var ev = 0.0, eb = 0.0
  for (a, b) in voiceSpans { for i in Int(a * sr)..<min(N, Int(b * sr)) {
    let v = Double(voice.l[i] * 0.95); ev += v * v
    let bg = Double(((music.l[i] * duck[i]) * 0.55 + drums.l[i] * 0.6 + rvL[i] * 0.5) * vduck[i] * (pro ? 0.8 : 1) + sfx.l[i] * 0.85 * (pro ? 0.2 + 0.6 * vduck[i] : 0.45 + 0.55 * vduck[i])); eb += bg * bg } }
  print(String(format: "voix au-dessus du fond : %.1f dB", 10 * log10(ev / max(eb, 1e-9))))
}
var peak: Float = 0.0001
for i in 0..<N { peak = max(peak, abs(L[i]), abs(R[i])) }
let norm = 0.89 / peak

// ------------------------------------------------------------------ WAV 16 bits stéréo
var data = Data()
func w32(_ v: UInt32) { var x = v.littleEndian; data.append(Data(bytes: &x, count: 4)) }
func w16(_ v: UInt16) { var x = v.littleEndian; data.append(Data(bytes: &x, count: 2)) }
data.append("RIFF".data(using: .ascii)!); w32(UInt32(36 + N * 4)); data.append("WAVEfmt ".data(using: .ascii)!)
w32(16); w16(1); w16(2); w32(44100); w32(44100 * 4); w16(4); w16(16)
data.append("data".data(using: .ascii)!); w32(UInt32(N * 4))
var pcm = [Int16](repeating: 0, count: N * 2)
for i in 0..<N { pcm[2 * i] = Int16(max(-1, min(1, L[i] * norm)) * 32767); pcm[2 * i + 1] = Int16(max(-1, min(1, R[i] * norm)) * 32767) }
pcm.withUnsafeBufferPointer { data.append(Data(buffer: $0)) }
try! data.write(to: URL(fileURLWithPath: args[2]))
print("son : \(args[2]) (\(spec.style), \(Int(st.bpm)) BPM)")
