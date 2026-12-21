// Réduction du bruit de fond d'un enregistrement de voix (souffle, ventilateur, ronflement).
// usage : swift debruit.swift entree.wav sortie.wav [force]
//   entree : WAV 16 bits mono (afconvert -f WAVE -d LEI16@44100 -c 1 …)
//   force  : 1 = normal (défaut), 1.5 = plus fort, 0.6 = plus doux
// Méthode : coupe-bas 80 Hz, puis soustraction spectrale (le profil du bruit est mesuré
// sur les passages les plus calmes), gains lissés pour éviter l'effet « eau qui bulle ».
import Foundation
import Accelerate

let args = CommandLine.arguments
let force = args.count > 3 ? Float(args[3])! : 1

// ---------------------------------------------------------------- lecture WAV
let data = try! Data(contentsOf: URL(fileURLWithPath: args[1]))
var sr = 44100
var x: [Float] = []
data.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
  var p = 12
  while p + 8 <= raw.count {
    let id = String(bytes: raw[p..<p+4], encoding: .ascii) ?? ""
    let size = Int(raw.load(fromByteOffset: p + 4, as: UInt32.self))
    if id == "fmt " { sr = Int(raw.load(fromByteOffset: p + 12, as: UInt32.self)) }
    if id == "data" {
      let n = min(size, raw.count - p - 8) / 2
      x = (0..<n).map { Float(raw.loadUnaligned(fromByteOffset: p + 8 + 2 * $0, as: Int16.self)) / 32768 }
      break
    }
    p += 8 + size + (size & 1)
  }
}
precondition(!x.isEmpty, "WAV illisible")

// ------------------------------------------------------- coupe-bas 80 Hz (biquad)
do {
  let w0 = 2 * Float.pi * 80 / Float(sr), q: Float = 0.707
  let al = sin(w0) / (2 * q), c = cos(w0), a0 = 1 + al
  let b0 = (1 + c) / 2 / a0, b1 = -(1 + c) / a0, b2 = b0, a1 = -2 * c / a0, a2 = (1 - al) / a0
  var x1: Float = 0, x2: Float = 0, y1: Float = 0, y2: Float = 0
  for i in 0..<x.count {
    let y = b0 * x[i] + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
    x2 = x1; x1 = x[i]; y2 = y1; y1 = y; x[i] = y
  }
}

// ------------------------------------------------------------------- STFT
let log2n: vDSP_Length = 11, n = 2048, hop = 512, half = n / 2
let setup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2))!
var win = [Float](repeating: 0, count: n)
vDSP_hann_window(&win, vDSP_Length(n), Int32(vDSP_HANN_DENORM))
let frames = (x.count + n) / hop
let padded = [Float](repeating: 0, count: n) + x + [Float](repeating: 0, count: 2 * n)

let re = UnsafeMutablePointer<Float>.allocate(capacity: half)
let im = UnsafeMutablePointer<Float>.allocate(capacity: half)
var spec = [[Float]](repeating: [], count: frames)   // re (half) + im (half)
var mags = [[Float]](repeating: [], count: frames)
var energy = [Float](repeating: 0, count: frames)
var buf = [Float](repeating: 0, count: n)

for f in 0..<frames {
  for i in 0..<n { buf[i] = padded[f * hop + i] * win[i] }
  buf.withUnsafeBufferPointer { b in
    b.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: half) { c in
      var sc = DSPSplitComplex(realp: re, imagp: im)
      vDSP_ctoz(c, 2, &sc, 1, vDSP_Length(half))
      vDSP_fft_zrip(setup, &sc, 1, log2n, FFTDirection(FFT_FORWARD))
    }
  }
  var m = [Float](repeating: 0, count: half), e: Float = 0
  m[0] = abs(re[0])
  for k in 1..<half { m[k] = sqrt(re[k] * re[k] + im[k] * im[k]); e += m[k] * m[k] }
  spec[f] = Array(UnsafeBufferPointer(start: re, count: half)) + Array(UnsafeBufferPointer(start: im, count: half))
  mags[f] = m; energy[f] = e
}

// ------------------------------------- profil du bruit : 15 % des trames les plus calmes
let order = (0..<frames).filter { energy[$0] > 0 }.sorted { energy[$0] < energy[$1] }
let quiet = Array(order.prefix(max(8, order.count * 15 / 100)))
var noise = [Float](repeating: 0, count: half)
for f in quiet { for k in 0..<half { noise[k] += mags[f][k] } }
for k in 0..<half { noise[k] /= Float(quiet.count) }

// ------------------------------------------------ gains (soustraction spectrale)
let over: Float = 2.0 * force        // sur-soustraction
let floorGain: Float = 0.12          // ne descend jamais sous -18 dB : voix naturelle
var prev = [Float](repeating: 1, count: half)
var out = [Float](repeating: 0, count: padded.count)
var norm = [Float](repeating: 0, count: padded.count)
for f in 0..<frames {
  var g = [Float](repeating: 1, count: half)
  for k in 0..<half {
    let s = mags[f][k] * mags[f][k], nn = over * noise[k] * noise[k]
    g[k] = s > 0 ? max(floorGain, (s - nn) / s) : floorGain
  }
  // lissage en fréquence (3 cases) puis dans le temps (montée rapide, descente douce)
  var gs = g
  for k in 1..<(half - 1) { gs[k] = (g[k - 1] + 2 * g[k] + g[k + 1]) / 4 }
  for k in 0..<half { gs[k] = gs[k] > prev[k] ? gs[k] : 0.55 * prev[k] + 0.45 * gs[k]; prev[k] = gs[k] }
  for k in 0..<half { re[k] = spec[f][k] * gs[k]; im[k] = spec[f][half + k] * gs[k] }
  im[0] = spec[f][half] * gs[half - 1]   // case de Nyquist
  var sc = DSPSplitComplex(realp: re, imagp: im)
  vDSP_fft_zrip(setup, &sc, 1, log2n, FFTDirection(FFT_INVERSE))
  buf.withUnsafeMutableBufferPointer { b in
    b.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: half) { c in vDSP_ztoc(&sc, 1, c, 2, vDSP_Length(half)) }
  }
  let scale = 1 / Float(2 * n)
  for i in 0..<n {
    out[f * hop + i] += buf[i] * scale * win[i]
    norm[f * hop + i] += win[i] * win[i]
  }
}

// ---------------------------------------------------------------- écriture WAV
var pcm = [Int16](repeating: 0, count: x.count)
for i in 0..<x.count {
  let j = i + n
  let v = norm[j] > 1e-6 ? out[j] / norm[j] : 0
  pcm[i] = Int16(max(-32768, min(32767, (v * 32768).rounded())))
}
var w = Data()
func u32(_ v: Int) { var l = UInt32(v).littleEndian; w.append(Data(bytes: &l, count: 4)) }
func u16(_ v: Int) { var l = UInt16(v).littleEndian; w.append(Data(bytes: &l, count: 2)) }
w.append("RIFF".data(using: .ascii)!); u32(36 + pcm.count * 2); w.append("WAVEfmt ".data(using: .ascii)!)
u32(16); u16(1); u16(1); u32(sr); u32(sr * 2); u16(2); u16(16)
w.append("data".data(using: .ascii)!); u32(pcm.count * 2)
pcm.withUnsafeBufferPointer { w.append(Data(buffer: $0)) }
try! w.write(to: URL(fileURLWithPath: args[2]))

let nb = noise.reduce(0, +) / Float(half)
print(String(format: "débruitage : %.1f s, %d trames calmes pour le profil, bruit moyen %.2e", Double(x.count) / Double(sr), quiet.count, nb))
