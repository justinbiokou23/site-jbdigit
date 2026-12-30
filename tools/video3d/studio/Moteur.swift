import SceneKit
import AppKit
import AVFoundation
// Moteur des vidéos 3D JBDigit : chaque plan est une scène SceneKit (matériaux physiques, ombres, profondeur de champ).
// Tout est calculé à partir du temps (aucun hasard) : un même plan donne toujours la même image.

typealias V = SIMD3<Float>
let W = 1080, H = 1920, FPS = 30.0
let FLOU = Int(ProcessInfo.processInfo.environment["JBDIGIT_FLOU"] ?? "") ?? 4   // images intermédiaires par image (flou de mouvement)
let ici = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath().deletingLastPathComponent().deletingLastPathComponent()  // tools/video3d
let racine = ici.deletingLastPathComponent().deletingLastPathComponent()

// ---------------------------------------------------------------- couleurs, courbes
func rgb(_ h: Int, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: CGFloat(h >> 16 & 255) / 255, green: CGFloat(h >> 8 & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: a) }
func clamp(_ x: Double, _ a: Double = 0, _ b: Double = 1) -> Double { min(b, max(a, x)) }
func rampe(_ t: Double, _ a: Double, _ b: Double) -> Double { clamp((t - a) / max(1e-6, b - a)) }
func doux(_ x: Double) -> Double { let c = clamp(x); return c * c * (3 - 2 * c) }
func sortie(_ x: Double) -> Double { 1 - pow(1 - clamp(x), 4) }
func entree(_ x: Double) -> Double { pow(clamp(x), 3) }
func ressort(_ x: Double) -> Double { x <= 0 ? 0 : 1 - exp(-6.5 * x) * cos(11 * x) }      // arrive, dépasse un peu, se pose
func rebond(_ x0: Double) -> Double { var x = clamp(x0); let n = 7.5625, d = 2.75
  if x < 1 / d { return n * x * x }; if x < 2 / d { x -= 1.5 / d; return n * x * x + 0.75 }; if x < 2.5 / d { x -= 2.25 / d; return n * x * x + 0.9375 }; x -= 2.625 / d; return n * x * x + 0.984375 }
func mix(_ a: V, _ b: V, _ k: Double) -> V { a + (b - a) * Float(k) }
func mix(_ a: Double, _ b: Double, _ k: Double) -> Double { a + (b - a) * k }
func hasard(_ i: Int, _ s: Int = 0) -> Double { let x = sin(Double(i) * 127.1 + Double(s) * 311.7) * 43758.5453; return x - floor(x) }
func bruit(_ t: Double, _ s: Double) -> Double { sin(t * 1.3 + s) * 0.5 + sin(t * 2.17 + s * 2.3) * 0.3 + sin(t * 3.71 + s * 1.7) * 0.2 }

struct Ambiance { var haut: Int, bas: Int, halo: Int, cle: Int, contre: Int, accent: Int, accent2: Int
  static let nuit = Ambiance(haut: 0x050b2a, bas: 0x02040f, halo: 0x1d4ed8, cle: 0xfff1dc, contre: 0x3b82f6, accent: 0x60a5fa, accent2: 0x67e8f9) }

// ---------------------------------------------------------------- plan
struct Titre { let texte: String; let debut: Double; let fin: Double; let haut: Bool; let taille: CGFloat }
final class Plan {
  let voix: String, ton: String, mini: Double, monte: (Scene) -> Void
  var titres: [(String, Double, Double)] = []; var dits: [(String, String, String)] = []; var haut = false;   // dits : titre affiché du mot « début » au mot « fin »
  var taille: CGFloat = 96
  init(_ voix: String, ton: String = "normal", mini: Double = 2.2, titre: String = "", titres: [(String, Double, Double)] = [], dits: [(String, String, String)] = [], haut: Bool = false, taille: CGFloat = 96, _ monte: @escaping (Scene) -> Void = { _ in }) {
    self.voix = voix; self.ton = ton; self.mini = mini; self.monte = monte; self.haut = haut; self.taille = taille; self.dits = dits
    self.titres = titre.isEmpty ? titres : [(titre, 0, 1)] }
}
struct Film { let nom: String, musique: String, amb: Ambiance, couverture: [String], accroche: String; let plans: [Plan]
  var monde: ((Scene, Temps) -> Void)? = nil; var silence: [Double] = [] }   // monde : un seul décor et une seule prise pour tout le film
// minutage du film : m(plan, 0…1) = instant de la phrase, en secondes depuis le début
struct Temps { let debuts: [Double], durees: [(Double, Double)], total: Double; func m(_ k: Int, _ x: Double) -> Double { debuts[k] + 0.25 + x * max(durees[k].1, 0.5) }; func d(_ k: Int) -> Double { debuts[k] }
  // instant où un mot est prononcé (« mot#2 » : sa deuxième apparition), lu dans mots.json, sinon estimé
  var mots: [[(String, Double)]] = []
  func mot(_ k: Int, _ m: String) -> Double { let q = m.split(separator: "#"), c = lisse(String(q[0])), r = q.count > 1 ? Int(q[1])! : 1; let x = mots[k].filter { $0.0 == c }, l = x.isEmpty ? mots[k].filter { $0.0.hasPrefix(c) } : x; guard l.count >= r else { print("MOT ABSENT, phrase \(k + 1) : \(m) dans \(mots[k].map { $0.0 })"); exit(1) }; return debuts[k] + 0.25 + l[r - 1].1 }
  func fin(_ k: Int) -> Double { debuts[k] + 0.25 + durees[k].1 } }
func lisse(_ s: String) -> String { String(s.lowercased().replacingOccurrences(of: "œ", with: "oe").folding(options: .diacriticInsensitive, locale: nil).filter { $0.isLetter || $0.isNumber }) }
func decoupe(_ s: String) -> [String] { s.replacingOccurrences(of: "[rire]", with: "").split { " '’-".contains($0) }.map { lisse(String($0)) }.filter { !$0.isEmpty } }

final class Scene {
  let scene = SCNScene(), camera = SCNNode(), amb: Ambiance, dur: Double, vd: Double, premier: Bool
  var anims: [(Double) -> Void] = []; var sons: [(Double, String, Double?)] = []
  var oeil: (Double) -> V = { _ in V(0, 0, 12) }, vise: (Double) -> V = { _ in V(0, 0, 0) }, angle: (Double) -> Double = { _ in 40 }, net: ((Double) -> Double)? = nil
  var roulis: (Double) -> Double = { _ in 0 }; var ouverture = 0.55; var main = 1.0
  var root: SCNNode { scene.rootNode }
  init(_ amb: Ambiance, dur: Double, vd: Double, premier: Bool) {
    self.amb = amb; self.dur = dur; self.vd = vd; self.premier = premier
    let c = SCNCamera(); c.wantsHDR = true; c.wantsExposureAdaptation = false; c.zNear = 0.1; c.zFar = 400; c.projectionDirection = .vertical
    c.bloomIntensity = 0.75; c.bloomThreshold = 1.0; c.bloomBlurRadius = 22; c.wantsDepthOfField = true; c.focalBlurSampleCount = 24; c.apertureBladeCount = 7
    c.vignettingIntensity = 0.55; c.vignettingPower = 0.9; c.contrast = 0.12; c.saturation = 1.12; c.colorFringeStrength = 0.35; c.screenSpaceAmbientOcclusionIntensity = 0.9; c.screenSpaceAmbientOcclusionRadius = 0.6
    camera.camera = c; root.addChildNode(camera)
    fond(amb)
    scene.lightingEnvironment.contents = envMap(amb); scene.lightingEnvironment.intensity = 1.5
  }
  func fond(_ a: Ambiance) { scene.background.contents = degrade(a) }
  // temps en fraction de la voix : p(0.5) = au milieu de la phrase
  func p(_ x: Double) -> Double { 0.25 + x * max(vd, 0.5) }
  func anime(_ f: @escaping (Double) -> Void) { anims.append(f) }
  func son(_ k: String, _ t: Double, _ d: Double? = nil) { sons.append((t, k, d)) }
  @discardableResult func met(_ n: SCNNode, _ p: V = V(0, 0, 0), rot: V = V(0, 0, 0), ech: Float = 1, dans: SCNNode? = nil) -> SCNNode {
    n.simdPosition = p; n.simdEulerAngles = rot * .pi / 180; n.simdScale = V(repeating: ech); (dans ?? root).addChildNode(n); return n }
  // apparition avec ressort
  func surgit(_ n: SCNNode, _ at: Double, de: V = V(0, -1.2, 0), tour: V = V(0, 0, 0), son k: String? = "pop", vite: Double = 1) {
    let p0 = n.simdPosition, s0 = n.simdScale, r0 = n.simdEulerAngles
    anime { t in let u = (t - at) * 1.25 * vite; let r = ressort(u), o = sortie(u * 1.4)
      n.isHidden = u <= 0; n.simdScale = s0 * Float(max(0.001, r)); n.simdPosition = p0 + de * Float(1 - o); n.simdEulerAngles = r0 + tour * Float(1 - o) * .pi / 180 }
    if let k { son(k, at) } }
  func flotte(_ n: SCNNode, _ amp: Float = 0.08, _ v: Double = 1, _ s: Double = 0, tourne: Float = 3) {
    let w = SCNNode(); if let par = n.parent { par.addChildNode(w); n.removeFromParentNode(); w.addChildNode(n) }
    anime { t in w.simdPosition = V(0, Float(sin(t * 1.4 * v + s)) * amp, 0); w.simdEulerAngles = V(Float(sin(t * 0.9 * v + s)) * tourne * 0.5, Float(cos(t * 0.8 * v + s)) * tourne, 0) * .pi / 180 } }
  // lumière d'un studio photo : clé douce avec ombre, deux contre-jours colorés
  func lumieres(_ force: CGFloat = 1, cle: V = V(4, 8, 8), vers: V = V(0, 0, 0)) {
    let k = SCNNode(); let l = SCNLight(); l.type = .spot; l.color = rgb(amb.cle); l.intensity = 950 * force; l.spotInnerAngle = 30; l.spotOuterAngle = 75; l.castsShadow = true; l.shadowMode = .deferred
    l.shadowRadius = 14; l.shadowSampleCount = 24; l.shadowMapSize = CGSize(width: 2048, height: 2048); l.shadowColor = NSColor(white: 0, alpha: 0.6); l.zNear = 1; l.zFar = 60; l.shadowBias = 2
    k.light = l; root.addChildNode(k); k.simdPosition = cle; k.simdLook(at: vers)
    for (p, c, i) in [(V(-6, 4, -5), amb.contre, 900.0), (V(6, 1, -4), amb.accent2, 520.0)] { let n = SCNNode(); let o = SCNLight(); o.type = .omni; o.color = rgb(c); o.intensity = CGFloat(i) * force; n.light = o; root.addChildNode(n); n.simdPosition = p } }
  func sol(_ y: Float = -2.6, reflet: CGFloat = 0.32, couleur: Int? = nil, rug: CGFloat = 0.35) {
    let f = SCNFloor(); f.reflectivity = reflet; f.reflectionFalloffEnd = 6; f.reflectionResolutionScaleFactor = 0.5; f.materials = [mat(couleur ?? amb.bas, rug: rug, metal: 0.1)]
    let n = SCNNode(geometry: f); n.simdPosition = V(0, y, 0); root.addChildNode(n)
    scene.fogColor = rgb(amb.bas); scene.fogStartDistance = 22; scene.fogEndDistance = 60 }
  // grande lueur dans le décor
  @discardableResult func halo(_ c: Int, _ p: V, _ t: CGFloat, _ a: CGFloat = 0.8) -> SCNNode { let g = SCNPlane(width: t, height: t); let m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = lueur(c); m.blendMode = .add; m.writesToDepthBuffer = false; m.transparency = a; g.materials = [m]
    let n = SCNNode(geometry: g); n.constraints = [SCNBillboardConstraint()]; n.castsShadow = false; n.renderingOrder = -5; n.simdPosition = p; root.addChildNode(n); return n }
  // poussières qui flottent dans la lumière
  func poussiere(_ n: Int = 70, _ c: Int? = nil, vitesse: Double = 0.25, boite: V = V(8, 10, 10)) {
    let g = SCNPlane(width: 0.06, height: 0.06); let m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = lueur(c ?? amb.accent2); m.blendMode = .add; m.writesToDepthBuffer = false; g.materials = [m]
    for i in 0..<n { let d = SCNNode(geometry: g); d.constraints = [SCNBillboardConstraint()]; d.castsShadow = false; root.addChildNode(d); let b = V(Float(hasard(i, 1) - 0.5), Float(hasard(i, 2) - 0.5), Float(hasard(i, 3) - 0.6)) * boite; let s = Float(0.5 + 2.2 * pow(hasard(i, 4), 3)); d.simdScale = V(repeating: s)
      anime { t in var y = Double(b.y) + t * vitesse * (0.4 + hasard(i, 5)); let h = Double(boite.y); y = y - floor(y / h + 0.5) * h; d.simdPosition = V(b.x + Float(bruit(t * 0.4, Double(i))) * 0.4, Float(y), b.z) } } }
  func confettis(_ at: Double, _ n: Int = 130, _ o: V = V(0, -1, 1), couleurs: [Int]? = nil) {
    let cs = couleurs ?? [amb.accent, amb.accent2, 0xfbbf24, 0xffffff, 0x34d399, 0xf472b6]; let gs = cs.map { c -> SCNGeometry in let g = SCNBox(width: 0.11, height: 0.18, length: 0.012, chamferRadius: 0); g.materials = [mat(c, rug: 0.3, metal: 0.3)]; return g }
    for i in 0..<n { let c = SCNNode(geometry: gs[i % gs.count]); root.addChildNode(c); c.castsShadow = false; let a = hasard(i, 1) * 2 * .pi, v = 1.5 + 3.4 * hasard(i, 2), vy = 6 + 5.5 * hasard(i, 3), r = V(Float(hasard(i, 4)), Float(hasard(i, 5)), Float(hasard(i, 6))) * 9
      anime { t in let u = t - at; c.isHidden = u <= 0; if u <= 0 { return }; let k = 1 - exp(-1.6 * u); c.simdPosition = o + V(Float(cos(a) * v * k * 0.75), Float(vy * k / 1.25 - 1.55 * u), Float(sin(a) * v * k * 0.6)); c.simdEulerAngles = r * Float(u) + V(Float(i), 0, 0) } }
    son("fete", at) }
}

// ---------------------------------------------------------------- matériaux et décors
func mat(_ c: Int, rug: CGFloat = 0.35, metal: CGFloat = 0, emis: CGFloat = 0, vernis: CGFloat = 0) -> SCNMaterial { let m = SCNMaterial(); m.lightingModel = .physicallyBased; m.diffuse.contents = rgb(c); m.roughness.contents = rug; m.metalness.contents = metal
  if emis > 0 { m.emission.contents = rgb(c); m.emission.intensity = emis }; if vernis > 0 { m.clearCoat.contents = vernis; m.clearCoatRoughness.contents = 0.06 }; return m }
func verre(_ c: Int, _ op: CGFloat = 0.28) -> SCNMaterial { if op < 0.4 { let m = SCNMaterial(); m.lightingModel = .blinn; m.diffuse.contents = rgb(c, 0.09); m.diffuse.contents = NSColor(white: 0.05, alpha: 1); m.specular.contents = NSColor(white: 0.55, alpha: 1); m.shininess = 0.6; m.blendMode = .add; m.writesToDepthBuffer = false; m.isDoubleSided = false; return m }; let m = mat(c, rug: 0.04, metal: 0.0, vernis: 1); m.transparency = op; m.isDoubleSided = true; m.transparencyMode = .dualLayer; m.fresnelExponent = 1.5; return m }
let or = 0xf5b942, blanc = 0xf4f7ff, vert = 0x22c55e, rouge = 0xef4444, noir = 0x0b0f1c
func image(_ w: Int, _ h: Int, _ f: (CGContext) -> Void) -> CGImage { let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; f(c); return c.makeImage()! }
var cache: [String: CGImage] = [:]
func enCache(_ k: String, _ f: () -> CGImage) -> CGImage { if let i = cache[k] { return i }; let i = f(); cache[k] = i; return i }
func grad(_ c: CGContext, _ cs: [NSColor], _ ls: [CGFloat], _ ce: CGPoint, _ r: CGFloat) { let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: cs.map { $0.cgColor } as CFArray, locations: ls)!; c.drawRadialGradient(g, startCenter: ce, startRadius: 0, endCenter: ce, endRadius: r, options: []) }
func lineaire(_ c: CGContext, _ a: NSColor, _ b: NSColor, _ p: CGPoint, _ q: CGPoint) { let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [a.cgColor, b.cgColor] as CFArray, locations: [0, 1])!; c.drawLinearGradient(g, start: p, end: q, options: [.drawsAfterEndLocation, .drawsBeforeStartLocation]) }
func lueur(_ c: Int) -> CGImage { enCache("lueur\(c)") { image(256, 256) { x in grad(x, [rgb(c, 1), rgb(c, 0.35), rgb(c, 0.08), rgb(c, 0)], [0, 0.25, 0.6, 1], CGPoint(x: 128, y: 128), 128) } } }
func degrade(_ a: Ambiance) -> CGImage { enCache("fond\(a.haut)\(a.bas)\(a.halo)") { image(540, 960) { c in lineaire(c, rgb(a.haut), rgb(a.bas), CGPoint(x: 0, y: 960), CGPoint(x: 0, y: 150))
  grad(c, [rgb(a.halo, 0.62), rgb(a.halo, 0.2), rgb(a.halo, 0)], [0, 0.45, 1], CGPoint(x: 250, y: 600), 430); grad(c, [rgb(a.accent2, 0.22), rgb(a.accent2, 0)], [0, 1], CGPoint(x: 470, y: 330), 300) } } }
// « boîtes à lumière » autour de la scène : ce sont elles qui se reflètent dans le verre et le métal
func envMap(_ a: Ambiance) -> CGImage { enCache("env\(a.haut)\(a.contre)\(a.accent)") { image(1024, 512) { c in lineaire(c, rgb(a.haut).blended(withFraction: 0.35, of: rgb(a.halo))!, rgb(a.bas), CGPoint(x: 0, y: 512), CGPoint(x: 0, y: 60))
  func boite(_ r: CGRect, _ col: NSColor) { c.saveGState(); c.setShadow(offset: .zero, blur: 26, color: col.cgColor); c.setFillColor(col.cgColor); c.addPath(CGPath(roundedRect: r, cornerWidth: 10, cornerHeight: 10, transform: nil)); c.fillPath(); c.restoreGState() }
  boite(CGRect(x: 110, y: 270, width: 90, height: 170), .white); boite(CGRect(x: 620, y: 300, width: 200, height: 60), .white); boite(CGRect(x: 330, y: 210, width: 26, height: 230), rgb(a.accent)); boite(CGRect(x: 900, y: 190, width: 40, height: 230), rgb(a.contre)); boite(CGRect(x: 450, y: 440, width: 260, height: 40), rgb(a.cle)) } } }

// ---------------------------------------------------------------- titres à l'écran (mot par mot)
func police(_ s: CGFloat, _ g: String = "Heavy") -> NSFont { NSFont(name: "AvenirNext-\(g)", size: s) ?? NSFont.boldSystemFont(ofSize: s) }
struct Mot { let img: CGImage; let cadre: CGRect; let i: Int }
func composer(_ texte: String, taille: CGFloat, y0: CGFloat, amb: Ambiance, large: CGFloat = 900, lignesMax: Int = 3) -> [Mot] {
  let texte = ["?", "!", ":"].reduce(texte) { $0.replacingOccurrences(of: " " + $1, with: "\u{00a0}" + $1) }
  var ts = taille; var lignes: [[(String, Bool, CGFloat)]] = []
  func essai() { lignes = [[]]; var x: CGFloat = 0, acc = false; let f = police(ts)
    for bloc in texte.components(separatedBy: "\n") { if x > 0 { lignes.append([]); x = 0 }
      for m0 in bloc.split(separator: " ") { var m = String(m0); if m.hasPrefix("*") { acc = true; m.removeFirst() }; let fin = m.contains("*"); m = m.replacingOccurrences(of: "*", with: "")
        let w = (m as NSString).size(withAttributes: [.font: f, .kern: -ts * 0.02]).width; if x > 0 && x + w > large { lignes.append([]); x = 0 }
        lignes[lignes.count - 1].append((m, acc, w)); x += w + ts * 0.26; if fin { acc = false } } } }
  essai(); while ts > 50 && (lignes.count > lignesMax || lignes.contains { $0.contains { $0.2 > large } }) { ts -= 4; essai() }
  let lh = ts * 1.04, tot = lh * CGFloat(lignes.count); var mots: [Mot] = []; var y = y0 - tot / 2; let f = police(ts); var i = 0
  for l in lignes { let w = l.reduce(0) { $0 + $1.2 } + ts * 0.26 * CGFloat(max(0, l.count - 1)); var x = (CGFloat(W) - w) / 2
    for (m, acc, mw) in l { let pad: CGFloat = 40 + ts * 0.4; let iw = Int(mw + pad * 2), ih = Int(lh + pad * 2)
      let im = image(iw, ih) { c in NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
        let s = NSAttributedString(string: m, attributes: [.font: f, .kern: -ts * 0.02, .foregroundColor: NSColor.white]); let o = CGPoint(x: pad, y: pad - f.descender * 0.35)
        c.setShadow(offset: CGSize(width: 0, height: -5), blur: 24, color: NSColor(white: 0, alpha: 0.75).cgColor); c.beginTransparencyLayer(auxiliaryInfo: nil); s.draw(at: o)
        if acc { c.setBlendMode(.sourceAtop); lineaire(c, rgb(amb.accent), rgb(amb.accent2), CGPoint(x: pad, y: 0), CGPoint(x: pad + mw, y: CGFloat(ih))) }
        c.endTransparencyLayer(); NSGraphicsContext.restoreGraphicsState() }
      mots.append(Mot(img: im, cadre: CGRect(x: x - pad, y: CGFloat(H) - y - lh - pad, width: CGFloat(iw), height: CGFloat(ih)), i: i)); i += 1; x += mw + ts * 0.26 }
    y += lh }
  return mots }
func dessineTitre(_ c: CGContext, _ mots: [Mot], _ u: Double, reste: Double, fige: Bool) {
  for m in mots { let k = fige ? 1 : clamp((u - Double(m.i) * 0.075) / 0.42); if k <= 0 { continue }
    let s = fige ? 1 : 1 + 0.55 * pow(1 - k, 3) - 0.05 * sin(k * .pi) , al = min(1, k * 2.4) * clamp(reste / 0.16), dy = CGFloat((1 - sortie(k)) * -46) + CGFloat((1 - clamp(reste / 0.16)) * 30)
    c.saveGState(); c.setAlpha(CGFloat(al)); let r = m.cadre; c.translateBy(x: r.midX, y: r.midY + dy); c.scaleBy(x: CGFloat(s), y: CGFloat(s)); c.draw(m.img, in: CGRect(x: -r.width / 2, y: -r.height / 2, width: r.width, height: r.height)); c.restoreGState() } }

// ---------------------------------------------------------------- rendu
final class Rendu {
  let film: Film, r = SCNRenderer(device: MTLCreateSystemDefaultDevice()!, options: nil); var durees: [(Double, Double)] = [], debuts: [Double] = []; var total = 0.0
  var scenes: [Int: Scene] = [:]; var mots: [Int: [([Mot], Double, Double)]] = [:]; lazy var cov: [Mot] = couvertureMots()
  init(_ f: Film) { film = f; let plus: [Double] = { guard let d = try? Data(contentsOf: ici.appendingPathComponent("../son/plans/\(f.nom).json")), let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return [] }; return (j["durees"] as? [NSNumber])?.map { $0.doubleValue } ?? [] }()  // durées voulues par phrase, sans recompiler
    let d = ici.appendingPathComponent("build/voix/\(f.nom)")
    for (k, p) in f.plans.enumerated() { let u = d.appendingPathComponent(String(format: "%02d.wav", k + 1)); var v = 0.0; if let a = try? AVAudioFile(forReading: u) { v = Double(a.length) / a.processingFormat.sampleRate } else { v = Double(p.voix.count) / 15 }
      let du = max(k < plus.count ? plus[k] : p.mini, 0.25 + v + (k == f.plans.count - 1 ? 1.7 : 0.6)); durees.append((du, v)); debuts.append(total); total += du } }
  lazy var temps: Temps = { var t = Temps(debuts: debuts, durees: durees, total: total); let u = ici.appendingPathComponent("build/voix/\(film.nom)/mots.json")
    let j = (try? JSONSerialization.jsonObject(with: Data(contentsOf: u))) as? [String: [[Any]]] ?? [:]
    t.mots = film.plans.enumerated().map { (k, p) in if let l = j[String(k + 1)] { return l.map { ($0[0] as! String, ($0[1] as! NSNumber).doubleValue) } }
      let m = decoupe(p.voix), n = Double(m.reduce(0) { $0 + $1.count + 1 }); var x = 0.0; return m.map { w in let d = x / n * durees[k].1; x += Double(w.count + 1); return (w, d) } }; return t }()
  lazy var unique: Scene? = { guard let f = film.monde else { return nil }; let s = Scene(film.amb, dur: total, vd: total, premier: true); f(s, temps); for (k, p) in film.plans.enumerated() { let y0: CGFloat = p.haut ? 285 : 1405; mots[k] = p.titres.map { (composer($0.0, taille: p.taille, y0: y0, amb: s.amb), $0.1 == 0 ? 0.12 : 0.25 + $0.1 * durees[k].1, $0.2 >= 1 ? durees[k].0 : 0.25 + $0.2 * durees[k].1) }
    let T = temps; mots[k]! += p.dits.enumerated().map { (i, q) in let a = q.1.isEmpty ? 0.12 : T.mot(k, q.1) - debuts[k] - 0.06; let suite = i + 1 < p.dits.count ? T.mot(k, p.dits[i + 1].1) - debuts[k] - 0.1 : durees[k].0; return (composer(q.0, taille: p.taille, y0: y0, amb: s.amb), a, q.2.isEmpty ? suite : min(suite, T.mot(k, q.2) - debuts[k])) } }; return s }()
  func scene(_ k: Int) -> Scene { if let s = unique { return s }; if let s = scenes[k] { return s }; for q in scenes.keys where q < k - 1 || q > k + 1 { scenes[q] = nil }
    let s = Scene(film.amb, dur: durees[k].0, vd: durees[k].1, premier: k == 0); film.plans[k].monte(s); scenes[k] = s
    let p = film.plans[k]; mots[k] = p.titres.map { (composer($0.0, taille: p.taille, y0: p.haut ? 285 : 1405, amb: s.amb), $0.1 == 0 ? 0.12 : s.p($0.1), $0.2 >= 1 ? s.dur : s.p($0.2)) }; return s }
  func couvertureMots() -> [Mot] { var y: CGFloat = 0; let n = film.couverture.count; var out: [Mot] = []; let tailles = film.couverture.map { $0.count > 16 ? 118.0 : $0.count > 9 ? 150.0 : 190.0 } as [CGFloat]
    let tot = tailles.reduce(0) { $0 + $1 * 1.1 }; y = 1270 - tot / 2; for i in 0..<n { out += composer(film.couverture[i], taille: tailles[i], y0: y + tailles[i] / 2, amb: film.amb, large: 970, lignesMax: 1); y += tailles[i] * 1.1 }; return out }
  func pose(_ s: Scene, _ k: Int, _ t0: Double) { let un = film.monde != nil, t = un ? t0 + debuts[k] : t0; for a in s.anims { a(t) }
    var o = s.oeil(t), v = s.vise(t); var roul = s.roulis(t), ang = s.angle(t); let m = s.main * 0.035
    if !un && !film.plans[k].haut { o.y -= 0.42; v.y -= 0.42 }   // laisse la place au titre en bas
    o += V(Float(bruit(t * 0.8, 1)), Float(bruit(t * 0.7, 5)), 0) * Float(m); v += V(Float(bruit(t * 0.9, 9)), Float(bruit(t * 0.75, 3)), 0) * Float(m)
    // raccords : la caméra file d'un plan à l'autre
    let a = k == 0 || un ? 0 : 1 - sortie(t / 0.55), b = k == film.plans.count - 1 || un ? 0 : entree(rampe(t, s.dur - 0.2, s.dur)); let dir = v - o; let dr = simd_normalize(simd_cross(dir, V(0, 1, 0))), l = simd_length(dir)
    switch k % 4 { case 1: o -= dir * Float(a) * 0.55; ang += a * 16; case 2: v += dr * Float(a) * l * 0.9; roul += a * 9; case 3: v += V(0, Float(a) * l * 0.75, 0); default: o += dir * Float(a) * 0.35; roul -= a * 20 }
    switch (k + 1) % 4 { case 1: o += dir * Float(b) * 0.55; case 2: v -= dr * Float(b) * l * 0.9; roul -= b * 9; case 3: v -= V(0, Float(b) * l * 0.75, 0); default: o -= dir * Float(b) * 0.3; roul += b * 20 }
    s.camera.simdPosition = o; s.camera.simdLook(at: v, up: V(0, 1, 0), localFront: V(0, 0, -1)); s.camera.simdOrientation = s.camera.simdOrientation * simd_quatf(angle: Float(roul * .pi / 180), axis: V(0, 0, 1))
    let c = s.camera.camera!; c.fieldOfView = CGFloat(ang); c.focusDistance = CGFloat(s.net?(t) ?? Double(simd_length(s.vise(t) - o))); c.fStop = CGFloat(s.ouverture) }
  func prise(_ s: Scene, _ aa: SCNAntialiasingMode) -> CGImage { r.scene = s.scene; r.pointOfView = s.camera; SCNTransaction.flush(); let i = r.snapshot(atTime: 0, with: CGSize(width: W, height: H), antialiasingMode: aa); return i.cgImage(forProposedRect: nil, context: nil, hints: nil)! }
  // plus ça bouge à l'écran, plus on calcule d'images intermédiaires
  func flou(_ s: Scene, _ t: Double) -> Int { let a = s.oeil(t), b = s.oeil(t + 1 / FPS), v = s.vise(t), w = s.vise(t + 1 / FPS), d = simd_distance(a, v); let px = Double(simd_distance(simd_normalize(v - a), simd_normalize(w - b)) + simd_distance(a, b) / d * 1.6) * 1900 * 0.55 / 0.9; return min(16, max(FLOU, Int(px / 5))) }
  func image(_ t: Double, dans c: CGContext, net: Bool = false) { let k = max(0, (debuts.lastIndex { $0 <= t + 1e-6 }) ?? 0), s = scene(k), u = t - debuts[k]; let plein = CGRect(x: 0, y: 0, width: W, height: H)
    let vite = !net && ((k > 0 && u < 0.34) || (k < film.plans.count - 1 && u > s.dur - 0.17)); let un = film.monde != nil; let n = un ? (net ? 1 : flou(s, t)) : vite ? 5 : 1; c.setAlpha(1)
    for j in 0..<n { pose(s, k, u + Double(j) / Double(n) / FPS * (un ? 0.55 : 0.8)); let im = prise(s, n > 1 && !un ? .multisampling2X : .multisampling4X); c.setAlpha(1 / CGFloat(j + 1)); c.draw(im, in: plein) }
    c.setAlpha(1)
    // couverture : complète dès la toute première image
    let fc = 1.15; if k == 0 && u < fc { dessineTitre(c, cov, 1, reste: fc - u, fige: true) }
    for (m, a, b) in mots[k] ?? [] { let a2 = k == 0 ? max(a, fc + 0.02) : a; if u >= a2 && u < b { dessineTitre(c, m, u - a2, reste: b - u, fige: false) } }
    if !un && k > 0 && u < 0.3 { let q = u / 0.3; c.saveGState(); c.setBlendMode(.plusLighter); c.setAlpha(CGFloat(0.5 * pow(1 - q, 2))); c.translateBy(x: CGFloat(-300 + 1700 * q), y: 960); c.rotate(by: -0.35); c.draw(lueur(film.amb.accent), in: CGRect(x: -420, y: -1500, width: 840, height: 3000)); c.restoreGState() } }
  func jpg(_ i: CGImage, _ u: URL, _ q: Double = 0.92) { try! NSBitmapImageRep(cgImage: i).representation(using: .jpeg, properties: [.compressionFactor: q])!.write(to: u) }
  func ctx() -> CGContext { CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)! }
  // planche de contrôle : 2 images par plan
  func planche(_ out: URL, _ fr: [Double]) { let n = film.plans.count, w = 216, h = 384; let p = CGContext(data: nil, width: w * n, height: h * fr.count, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!; p.interpolationQuality = .high; let c = ctx()
    for k in 0..<n { for (j, f) in fr.enumerated() { autoreleasepool { image(debuts[k] + (k == 0 && j == 0 ? 0 : durees[k].0 * f), dans: c, net: true); p.draw(c.makeImage()!, in: CGRect(x: k * w, y: (fr.count - 1 - j) * h, width: w, height: h)) } } }
    jpg(p.makeImage()!, out) }
  func video(_ out: URL, part: (Int, Int) = (0, 1)) { try? FileManager.default.removeItem(at: out); let w = try! AVAssetWriter(outputURL: out, fileType: .mp4)
    let i = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H, AVVideoColorPropertiesKey: [AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2, AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2, AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2], AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 12_000_000, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel, AVVideoExpectedSourceFrameRateKey: 30, AVVideoMaxKeyFrameIntervalKey: 60]])
    i.expectsMediaDataInRealTime = false; let ad = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: i, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H]); w.add(i); w.startWriting(); w.startSession(atSourceTime: .zero)
    let N = Int(total * FPS); let t0 = Date(); let d0 = N * part.0 / part.1 / 60 * 60, d1 = part.0 + 1 == part.1 ? N : N * (part.0 + 1) / part.1 / 60 * 60
    for f in d0..<d1 { autoreleasepool { var pb: CVPixelBuffer?; CVPixelBufferPoolCreatePixelBuffer(nil, ad.pixelBufferPool!, &pb); CVPixelBufferLockBaseAddress(pb!, [])
      let c = CGContext(data: CVPixelBufferGetBaseAddress(pb!), width: W, height: H, bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pb!), space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
      image(Double(f) / FPS, dans: c); CVPixelBufferUnlockBaseAddress(pb!, []); while !i.isReadyForMoreMediaData { usleep(2000) }; ad.append(pb!, withPresentationTime: CMTime(value: CMTimeValue(f - d0), timescale: CMTimeScale(FPS))) } }
    i.markAsFinished(); let g = DispatchSemaphore(value: 0); w.finishWriting { g.signal() }; g.wait(); if w.status != .completed { print("ECHEC écriture", w.error as Any); exit(1) }
    print(String(format: "%@ : %.1f s, %d images en %.0f s", film.nom, total, d1 - d0, -t0.timeIntervalSinceNow)) }
  func sons(_ out: URL) { var ev: [[String: Any]] = []; func e(_ t: Double, _ k: String, _ d: Double? = nil, _ f: String? = nil) { var o: [String: Any] = ["t": max(0, t), "k": k]; if let d { o["d"] = d }; if let f { o["f"] = f }; ev.append(o) }
    let un = film.monde != nil; for k in 0..<film.plans.count { if !un { let s = scene(k); if k > 0 { e(debuts[k], "whoosh") }; for (t, n, d) in s.sons where t < s.dur { e(debuts[k] + t, n, d) } }
      let v = ici.appendingPathComponent("build/voix/\(film.nom)/\(String(format: "%02d", k + 1)).wav").path; if FileManager.default.fileExists(atPath: v) { e(debuts[k] + 0.25, "voixpro", durees[k].1, v) } }
    var o: [String: Any] = ["duration": total, "style": film.musique, "drop": debuts.count > 1 ? debuts[1] : 0, "cta": debuts[max(0, debuts.count - 2)], "events": ev]; if un { let s = scene(0); o["sansfx"] = true; o["silence"] = film.silence.count == 4 ? [temps.m(Int(film.silence[0]), film.silence[1]), temps.m(Int(film.silence[2]), film.silence[3])] : []; o["reperes"] = s.sons.map { ["t": $0.0, "nom": $0.1, "d": $0.2 ?? 0] as [String: Any] } }
    try! JSONSerialization.data(withJSONObject: o).write(to: out) }
}
