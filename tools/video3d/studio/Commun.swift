import SceneKit
import AppKit
// Plans communs à toutes les vidéos : l'appel à l'action et la fin
let appel = "Clique sur le lien en bio, ou écris-nous sur WhatsApp au 01 97 30 79 77."
func logo3D(_ t: CGFloat) -> SCNNode { let g = SCNNode(); g.addChildNode(arrondi(t, t, t * 0.22, t * 0.235, mat(0x3b82f6, rug: 0.2, metal: 0.2, vernis: 1), ch: t * 0.04)); let p = plan2D(logoJB, t * 0.97, r: t * 0.225, emis: 1); p.simdPosition = V(0, 0, Float(t) * 0.112); g.addChildNode(p); let v = vitre(t * 0.97, t * 0.97, t * 0.225); v.simdPosition = V(0, 0, Float(t) * 0.115); g.addChildNode(v); return g }
func pilule() -> SCNNode { let i = dessin(1100, 210) { u in u.rect(0, 0, 1100, 210, rgb(0x25d366)); u.rond(112, 105, 72, .white); u.combine(112, 109, 38, rgb(0x1fae54)); u.txt("01 97 30 79 77", 640, 40, 108, .white, "Heavy", large: 900, centre: true) }
  let g = SCNNode(); let m = mat(0x25d366, rug: 0.2, emis: 0.2, vernis: 1); g.addChildNode(arrondi(3.7, 0.74, 0.3, 0.41, m, ch: 0.09)); let p = plan2D(i, 3.6, r: 0.33, h: 0.66, emis: 1); p.simdPosition = V(0, 0, 0.153); g.addChildNode(p); return g }
func cta(_ intro: String, _ titre: String) -> Plan { Plan(intro + " " + appel, ton: "sourire", titres: [(titre, 0, 0.36), ("LIEN EN *BIO* OU *WHATSAPP*", 0.38, 1)], haut: true, taille: 98) { s in
  s.lumieres(1.1); s.sol(-3.4, reflet: 0.4); s.poussiere(80); s.halo(s.amb.halo, V(0, 1, -7), 17, 0.6)
  let t = Tel(ecranJB()); let g = s.met(SCNNode(), V(0, 0.35, 0)); s.met(t.noeud, dans: g); s.surgit(t.noeud, 0.05, de: V(0, -5, 0), tour: V(0, 200, 0), son: "sheet", vite: 0.7); s.flotte(t.noeud, 0.07, 1, 0, tourne: 0)
  s.anime { x in g.rotD = V(Float(4 + 3 * sin(x * 0.8)), Float(-24 + 40 * doux(x / s.dur)), 3) }
  let z = s.p(0.36); let q = s.met(pilule(), V(0, -2.15, 1.5), rot: V(-6, 0, 0)); s.surgit(q, z + 0.5, de: V(0, -2, 2), tour: V(-120, 0, 0), son: "success"); s.flotte(q, 0.05, 1.3)
  let wa = s.met(pastilleWA(0.62), V(1.32, 1.35, 1.0), rot: V(0, -18, 8)); s.surgit(wa, z + 0.2, de: V(3, 1, 2), tour: V(0, 360, 0)); s.flotte(wa, 0.12, 1.2, 1, tourne: 9)
  let lo = s.met(logo3D(1.05), V(-1.34, -0.1, 1.0), rot: V(0, 20, -8)); s.surgit(lo, 0.55, de: V(-3, 0, 2), tour: V(0, -360, 0)); s.flotte(lo, 0.12, 1.1, 2, tourne: 9)
  let r = s.met(anneau(2.45, 0.02, neon(s.amb.accent)), V(0, 0.18, -1.4), rot: V(90, 0, 0)); s.anime { x in r.simdScale = V(repeating: Float(1 + 0.04 * sin(x * 3))) }
  s.oeil = { x in V(Float(0.5 * sin(x * 0.4)), 0.35, Float(12.4 - 0.9 * doux(x / s.dur))) }; s.vise = { _ in V(0, 0.15, 0) } } }
func fin(_ voix: String, _ titre: String, taille: CGFloat = 100, _ objet: @escaping (Scene) -> Void = { _ in }) -> Plan { Plan(voix, ton: "sourire", titre: titre, haut: true, taille: taille) { s in
  s.lumieres(1.1); s.sol(-2.7, reflet: 0.45); s.poussiere(70); s.halo(s.amb.halo, V(0, 0, -7), 16, 0.6); objet(s)
  let lo = s.met(logo3D(0.82), V(-1.32, -1.75, 0.8), rot: V(0, 8, 0)); let tx = s.met(texte3D("JBDIGIT", 0.46, prof: 0.24, face: mat(0xc3cfe8, rug: 0.3, vernis: 0.6), cote: mat(s.amb.accent, rug: 0.15, metal: 0.8)), V(0.5, -1.75, 0.8), rot: V(0, -6, 0)); s.surgit(lo, 0.45, de: V(-3, 0, 2), tour: V(0, -300, 0), son: "ding"); s.surgit(tx, 0.62, de: V(3, 0, 2), tour: V(0, 60, 0), son: nil); s.flotte(lo, 0.04); s.flotte(tx, 0.04, 1, 0.4)
  s.oeil = { x in V(Float(-0.5 + 1.0 * doux(x / s.dur)), 0.3, Float(12.2 - 0.8 * doux(x / s.dur))) }; s.vise = { _ in V(0, 0, 0) } } }
// téléphone qui arrive puis pivote doucement pendant tout le plan
@discardableResult func pose(_ s: Scene, _ i: CGImage, _ p: V = V(0, 0.95, 0), de a: Double = -26, a b: Double = 18, ech: Float = 0.96, at: Double = 0, cadre: Int = 0x8b95a8) -> Tel { let t = Tel(i, cadre: cadre); let g = s.met(SCNNode(), p, ech: ech); s.met(t.noeud, dans: g); s.surgit(t.noeud, at, de: V(0, -2, 0), tour: V(0, 160, 0), son: "sheet", vite: 0.85); s.anime { x in g.rotD = V(Float(3 + 2 * sin(x)), Float(a + (b - a) * clamp(x / s.dur)), 2) }; return t }
func barreau(_ a: V, _ b: V, _ e: CGFloat, _ m: SCNMaterial) -> SCNNode { let d = b - a, l = simd_length(d); let x = n(SCNBox(width: e, height: CGFloat(l) + e * 0.5, length: e, chamferRadius: 0), m); x.simdPosition = (a + b) / 2; x.simdOrientation = simd_quatf(from: V(0, 1, 0), to: d / l); return x }
// cartes qui surgissent à gauche et à droite, l'une après l'autre
func cartes(_ s: Scene, _ cs: [(String, String, Int, String)], _ ts: [Double], y0: Float = 2.5, pas: Float = 0.95, w: CGFloat = 1.95, z: Float = 1.25, x: Float = 0.96, son k: String = "pop") { for (i, c) in cs.enumerated() { let g = i % 2 == 0; let q = s.met(carte(c.0, c.1, c.2, c.3, w: w), V(g ? -x : x, y0 - Float(i) * pas, z), rot: V(0, g ? 14 : -14, 0)); s.surgit(q, s.p(ts[i]), de: V(g ? -4 : 4, 0, 1), tour: V(0, g ? -90 : 90, 0), son: k); s.flotte(q, 0.06, 1.1, Double(i) * 1.7) } }
func orbite(_ s: Scene, _ x0: Float, _ x1: Float, y: Float = 0.6, z: Float = 11.4, z1: Float = 10.6, vise v: V = V(0, 0.4, 0)) { s.oeil = { t in let k = Float(doux(t / s.dur)); return V(x0 + (x1 - x0) * k, y, z + (z1 - z) * k) }; s.vise = { _ in v } }
func studio(_ s: Scene, sol y: Float? = -2.0, _ f: CGFloat = 1, halo h: Int? = nil) { s.lumieres(f); s.poussiere(); if let y { s.sol(y, reflet: 0.38) }; s.halo(h ?? s.amb.halo, V(0, 1.4, -6), 14, 0.55) }
