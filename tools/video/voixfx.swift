import AVFoundation
// Jeu de voix : retravaille la voix de synthèse morceau par morceau (hauteur, débit, volume, timbre) et fabrique un rire.
// usage : voixfx sortie.wav plan.tsv
//   seg  \t fichier.wav \t hauteur (cents) \t tempo (1 = normal) \t gain (dB) \t brillance (dB) \t blanc après (s)
//   rire \t syllabe.wav \t hauteur de départ (cents) \t nombre d'éclats \t gain (dB) \t brillance (dB) \t blanc après (s)
// Les fichiers d'entrée sont des WAV mono 44,1 kHz (sortie de tidy_wav dans video.pl).
let sr = 44100.0
let fmt = AVAudioFormat(standardFormatWithSampleRate: sr, channels: 1)!
func fail(_ m: String) -> Never { FileHandle.standardError.write((m + "\n").data(using: .utf8)!); exit(1) }

func load(_ p: String) -> [Float] {
  guard let f = try? AVAudioFile(forReading: URL(fileURLWithPath: p)) else { fail("lecture impossible : \(p)") }
  let b = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length))!
  try! f.read(into: b)
  return Array(UnsafeBufferPointer(start: b.floatChannelData![0], count: Int(b.frameLength)))
}

// hauteur + débit (AVAudioUnitTimePitch) puis timbre (étagère d'aigus : voix plus « souriante » / plus sourde)
func fx(_ x: [Float], cents: Float, tempo: Float, bright: Float) -> [Float] {
  if cents == 0 && tempo == 1 && bright == 0 { return x }
  let engine = AVAudioEngine(), player = AVAudioPlayerNode(), tp = AVAudioUnitTimePitch(), eq = AVAudioUnitEQ(numberOfBands: 2)
  tp.pitch = cents; tp.rate = tempo; tp.overlap = 12
  let hs = eq.bands[0]; hs.filterType = .highShelf; hs.frequency = 2800; hs.gain = bright; hs.bypass = false
  let pk = eq.bands[1]; pk.filterType = .parametric; pk.frequency = 1400; pk.bandwidth = 1.2; pk.gain = bright * 0.4; pk.bypass = false
  [player, tp, eq].forEach { engine.attach($0) }
  engine.connect(player, to: tp, format: fmt); engine.connect(tp, to: eq, format: fmt); engine.connect(eq, to: engine.mainMixerNode, format: fmt)
  try! engine.enableManualRenderingMode(.offline, format: fmt, maximumFrameCount: 4096)
  try! engine.start()
  let inb = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(x.count))!
  inb.frameLength = AVAudioFrameCount(x.count)
  x.withUnsafeBufferPointer { inb.floatChannelData![0].update(from: $0.baseAddress!, count: x.count) }
  player.scheduleBuffer(inb, at: nil)
  player.play()
  let total = Int(Double(x.count) / Double(tempo)) + Int(sr * 0.35)
  let out = AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: 4096)!
  var y: [Float] = []; y.reserveCapacity(total)
  while y.count < total {
    let n = AVAudioFrameCount(min(4096, total - y.count))
    guard (try? engine.renderOffline(n, to: out)) == .success else { break }
    y += UnsafeBufferPointer(start: out.floatChannelData![0], count: Int(out.frameLength))
  }
  engine.stop()
  return y
}

// coupe les blancs : garde un peu d'air avant et après
func trim(_ x: [Float], before: Double = 0.05, after: Double = 0.12) -> [Float] {
  let peak = x.map(abs).max() ?? 0
  if peak == 0 { return x }
  let thr = peak * 0.04
  guard let a = x.firstIndex(where: { abs($0) > thr }), let b = x.lastIndex(where: { abs($0) > thr }) else { return x }
  return Array(x[max(0, a - Int(sr * before))...min(x.count - 1, b + Int(sr * after))])
}

// souffle du « h » de « ha » : bruit filtré qui monte puis s'efface dans la voyelle
var seed: UInt32 = 12345
func noise() -> Float { seed = seed &* 1664525 &+ 1013904223; return Float(seed >> 8) / Float(1 << 24) * 2 - 1 }
func breath(_ len: Double, _ amp: Float) -> [Float] {
  let n = Int(sr * len); var lp: Float = 0, hp: Float = 0
  return (0..<n).map { i in
    let t = Float(i) / Float(n)
    let w = noise(); lp += 0.35 * (w - lp); hp += 0.04 * (lp - hp)
    return (lp - hp) * amp * sinf(.pi * min(1, t * 1.6)) * (1 - t * 0.5)
  }
}

// rire : éclats « ha » de plus en plus graves, rapprochés, de plus en plus doux (comme un vrai rire qui retombe)
func laugh(_ syl: [Float], cents: Float, count: Int, bright: Float) -> [Float] {
  var core = trim(syl, before: 0, after: 0.02)
  // garde surtout l'attaque de la voyelle : un éclat de rire est court
  let keep = min(core.count, Int(sr * 0.2))
  core = Array(core[0..<keep])
  for i in 0..<core.count { let t = Double(i) / Double(core.count); core[i] *= Float(t > 0.55 ? cos((t - 0.55) / 0.45 * .pi / 2) : 1) }
  var out = [Float](repeating: 0, count: Int(sr * (0.25 + 0.2 * Double(count))) + core.count * 2)
  var at = 0.0
  for k in 0..<count {
    let f = Float(k) / Float(max(1, count - 1))
    let p = fx(core, cents: cents - 380 * f + Float(k % 2 == 0 ? 25 : -25), tempo: 1.18 + 0.1 * f, bright: bright)
    let g = powf(10, (-1.2 * Float(k) - 2.5 * f * f) / 20)
    let h = breath(0.055, 0.22)
    let i0 = Int(at * sr)
    for (j, v) in h.enumerated() where i0 + j < out.count { out[i0 + j] += v * g }
    let i1 = i0 + Int(sr * 0.035)
    for (j, v) in trim(p, before: 0.01, after: 0.03).enumerated() where i1 + j < out.count { out[i1 + j] += v * g }
    at += 0.165 + 0.025 * Double(f)
  }
  // petite expiration à la fin
  let tail = breath(0.22, 0.10); let i0 = Int(at * sr)
  for (j, v) in tail.enumerated() where i0 + j < out.count { out[i0 + j] += v * 0.6 }
  return trim(out, before: 0.02, after: 0.08)
}

// limiteur doux : garde les écarts de volume voulus sans saturer
func soft(_ x: Float) -> Float { let a = abs(x); return a < 0.8 ? x : (x < 0 ? -1 : 1) * (0.8 + 0.18 * tanhf((a - 0.8) / 0.18)) }

let args = CommandLine.arguments
guard args.count == 3, let plan = try? String(contentsOfFile: args[2], encoding: .utf8) else { fail("usage : voixfx sortie.wav plan.tsv") }
var mix: [Float] = []
for line in plan.split(separator: "\n") {
  let f = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
  guard f.count == 7, let a = Float(f[2]), let b = Float(f[3]), let gdb = Float(f[4]), let br = Float(f[5]), let gap = Double(f[6]) else { fail("ligne illisible : \(line)") }
  let src = load(f[1])
  let y = f[0] == "rire" ? laugh(src, cents: a, count: Int(b), bright: br) : trim(fx(src, cents: a, tempo: b, bright: br))
  let g = powf(10, gdb / 20)
  mix += y.map { soft($0 * g) }
  mix += [Float](repeating: 0, count: Int(sr * gap))
}
// WAV 16 bits mono 44,1 kHz
var data = Data()
func w32(_ v: UInt32) { var x = v.littleEndian; data.append(Data(bytes: &x, count: 4)) }
func w16(_ v: UInt16) { var x = v.littleEndian; data.append(Data(bytes: &x, count: 2)) }
data.append("RIFF".data(using: .ascii)!); w32(UInt32(36 + mix.count * 2)); data.append("WAVEfmt ".data(using: .ascii)!)
w32(16); w16(1); w16(1); w32(44100); w32(88200); w16(2); w16(16)
data.append("data".data(using: .ascii)!); w32(UInt32(mix.count * 2))
let pcm = mix.map { Int16(max(-1, min(1, $0)) * 32767) }
pcm.withUnsafeBufferPointer { data.append(Data(buffer: $0)) }
try! data.write(to: URL(fileURLWithPath: args[1]))
