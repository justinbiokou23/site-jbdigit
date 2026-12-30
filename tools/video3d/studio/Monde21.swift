import SceneKit
import AppKit
// 21 · Cotonou en maquette bleue, une file de dominos blancs, une seule prise.
let tuileDomino: CGImage = dessin(2048, 1024) { u in u.rect(0, 0, 2048, 1024, .white)
  for (k, x) in [CGFloat(256), 768].enumerated() { let n = rgb(0x12204f); u.rect(x - 118, 250, 62, 118, n, r: 31); u.rect(x + 56, 250, 62, 118, n, r: 31)
    if k == 0 { u.c.setStrokeColor(n.cgColor); u.c.setLineWidth(34); u.c.setLineCap(.round); u.c.addArc(center: CGPoint(x: x, y: 420), radius: 104, startAngle: 0.35, endAngle: .pi - 0.35, clockwise: false); u.c.strokePath() } else { u.trait([(x - 62, 492), (x + 62, 492)], n, 32) } }
  u.img(logoJB, 1024 + 92, 92, 840, 840, r: 180) }

func monde21(_ s: Scene, _ T: Temps) {
  let or4 = lin(0xffb21a), blanc4 = lin(0xf3f5fb), a = s.amb
  let ch = Chemin([(0, 0), (0, -7), (0, -14), (3, -21), (8, -27), (10, -34), (9, -41), (4, -47), (-3, -52), (-8.6, -58), (-9, -64), (-4.5, -68.9), (1.5, -68.1), (7.7, -70.8), (11.3, -76), (11.8, -82), (9.2, -87.7), (4.5, -91.1), (-1, -93), (-4.6, -96), (-4.8, -100), (-2, -104), (0, -108), (0, -112)])
  let ph = Chute(), pas = ph.pas, M = Int(ch.long / pas) + 1, fM = Double(M)
  // ------------------------------------------------ minutage
  let tDebut = T.m(0, 0.62), tVide = T.m(3, 0.99) - 0.34, tPose = T.m(6, 0.55), tRe0 = T.m(7, 0.33), tRe1 = T.m(7, 0.76), tCho = T.m(8, 0.23)
  let aller = courbe([(tDebut, 0), (T.d(1) + 0.1, 5.5), (T.d(1) + 1.2, 24), (T.d(2), 138), (T.d(3) + 0.3, fM - 62), (T.m(3, 0.62), fM - 16), (tVide - 0.25, fM - 1.4), (tVide + 0.9, fM + 9)])
  let arriere = courbe([(tRe0, fM + 9), (tRe0 + 0.25, fM), (tRe1 - 0.1, fM - 58), (tRe1, fM - 58)])
  let retour = courbe([(tRe1 + 0.12, fM - 58), (T.d(8), fM - 40), (tCho, fM), (tCho + 1.5, fM + 40)])
  func vague(_ t: Double) -> Double { t < tRe0 ? aller(t) : t < tRe1 + 0.12 ? arriere(t) : retour(t) }
  // la pièce « site »
  let zS: Float = -112.95, HS: Float = 2.6; let gS = s.met(SCNNode(), V(0, 0, zS)), tel = Tel(ecranSite(siteMode), cadre: 0xffc43d); s.met(tel.noeud, V(0, HS / 2, -0.07), ech: 0.62, dans: gS)
  let tFoule = tCho + 0.62
  // foule : rang r, k-ième domino
  let z0: Float = zS - 2.2, LX: Float = 0.56, NC = 34, NR = NC + 40; var foule: [(Float, Float, Int, Double)] = []
  for r in 0..<NR { let n = min(r + 1, NC); for c in 0..<n { let x = (Float(c) - Float(n - 1) / 2) * LX; foule.append((x, z0 - Float(r) * pas, r, 0.22 * Double(abs(x)) + 0.35 * hasard(r * 40 + c, 3))) } }
  let zFin = z0 - Float(NR) * pas, zLogo = z0 - Float(NC) * pas, cote = Float(NC) * LX, zMil = (zLogo + zFin) / 2 - 0.4
  let rangs = courbe([(tFoule, 0), (tFoule + 0.5, 6), (T.d(9) - 0.35, Double(NR) + 6), (T.d(9) + 0.6, Double(NR) + 30)])
  let tLum = T.d(9) - 1.2
  // ------------------------------------------------ lumière et décor
  let cam = s.camera.camera!; cam.bloomThreshold = 1.15; cam.bloomIntensity = 0.55; cam.bloomBlurRadius = 16; cam.contrast = 0.1; cam.vignettingIntensity = 0.5; cam.colorFringeStrength = 0; cam.zFar = 500; cam.zNear = 0.12; s.ouverture = 0.9; s.main = 0.6
  s.scene.background.contents = degrade(a); s.scene.lightingEnvironment.intensity = 0.95
  s.scene.fogColor = rgb(0x1b3a96); s.scene.fogStartDistance = 46; s.scene.fogEndDistance = 170; s.scene.fogDensityExponent = 1.4
  let sol = SCNNode(), ls = SCNLight(); ls.type = .directional; ls.color = rgb(a.cle); ls.intensity = 1300; ls.castsShadow = true; ls.shadowMode = .deferred; ls.shadowMapSize = CGSize(width: 4096, height: 4096); ls.shadowRadius = 5; ls.shadowSampleCount = 24; ls.shadowColor = NSColor(white: 0, alpha: 0.62); ls.shadowBias = 2; ls.zNear = 1; ls.zFar = 140; ls.automaticallyAdjustsShadowProjection = false; sol.light = ls; s.root.addChildNode(sol)
  let dirS = simd_normalize(V(0.5, 1.0, 0.72))
  let contre = SCNNode(), lc = SCNLight(); lc.type = .directional; lc.color = rgb(0x6f9bff); lc.intensity = 520; contre.light = lc; s.root.addChildNode(contre); contre.simdLook(at: V(0.5, -0.45, 1))
  let mPeint = mat(0xffffff, rug: 0.5), mDom = mat(0xffffff, rug: 0.24, vernis: 0.9); mDom.diffuse.contents = tuileDomino; mDom.diffuse.mipFilter = .linear; mDom.diffuse.maxAnisotropy = 16
  let gd = SCNFloor(); gd.reflectivity = 0.1; gd.reflectionFalloffEnd = 3; gd.reflectionResolutionScaleFactor = 0.5; gd.materials = [mat(0x2247b8, rug: 0.55)]; s.root.addChildNode(SCNNode(geometry: gd))
  // ------------------------------------------------ ville
  var ville = Maillage(), vitres = Maillage(); let mur = [0x3158d4, 0x2a4fc6, 0x3c66e2, 0x2746b0, 0x4a74ea]
  func quand(_ p: SIMD2<Float>) -> Float { let (_, sl) = ch.proche(p); if p.y < -110 { return Float(tLum + 0.9 * hasard(Int(p.x * 13), Int(p.y))) }; let w = Double(sl / pas); var x = tDebut; while x < tVide && aller(x) < w { x += 0.05 }; return Float(x + 0.7 * hasard(Int(p.x * 7), Int(p.y * 3))) }
  func batiment(_ x: Float, _ z: Float, _ l: Float, _ p: Float, _ h: Float, _ g: Int, _ q: Float) { let col = lin(mur[g % 5]); ville.boite(V(x, 0, z), V(l, h, p), col, b: 0.05, q: q); ville.boite(V(x, h - 0.02, z), V(l + 0.16, 0.16, p + 0.16), lin(0x5c84f2), b: 0.04, q: q)
    let ex = V(cosf(q), 0, -sinf(q)), ez = V(sinf(q), 0, cosf(q)), t0 = quand(SIMD2(x, z))
    if g % 3 == 0 { ville.boite(V(x, h, z) + ex * l * 0.22, V(0.5, 0.55, 0.5), lin(0x6b90f5), b: 0.08, q: q) } else if g % 3 == 1 { ville.boite(V(x, h, z) - ex * l * 0.2 + ez * p * 0.15, V(0.8, 0.3, 0.45), lin(0x24419f), b: 0.03, q: q) }
    let et = max(1, Int((h - 0.4) / 0.92)); for (n, d, lg, pr) in [(ez, ex, l, p), (-ez, -ex, l, p), (ex, -ez, p, l), (-ex, ez, p, l)] as [(V, V, Float, Float)] { let nf = max(1, Int(lg / 0.72)); for f in 0..<et { for k in 0..<nf { let hz = hasard(k + f * 11 + g * 131, Int(n.x * 3 + n.z * 5) + 9); let al = hz > 0.36 ? t0 + Float(hz * 0.8) : 9999
      let o = V(x, 0, z) + n * (pr / 2 + 0.012) + d * ((Float(k) + 0.5) / Float(nf) - 0.5) * (lg - 0.25) + V(0, 0.62 + Float(f) * 0.92, 0); vitres.carre(o, d * 0.19, V(0, 0.27, 0), SIMD4(1, 1, 1, 1), uv: SIMD2(al, Float(0.75 + 0.5 * hasard(k + f * 7, g)))) } } } }
  var g = 0; for iz in 0..<37 { for ix in 0..<15 { g += 1; let x = Float(ix - 7) * 5.2 + Float(hasard(g, 1) - 0.5) * 1.1, z = 9 - Float(iz) * 5.1 + Float(hasard(g, 2) - 0.5) * 1.1; let (d, _) = ch.proche(SIMD2(x, z)); let dm = simd_distance(SIMD2(x, z), SIMD2(0, -80)); if d < 4.6 || dm < 15.5 || (z < -102 && z > -150 && abs(x) < 14.5) || (z <= -150 && abs(x) < 7.5) || (z > 1 && abs(x) < 6) { continue }
    let proche = d < 9 || dm < 21; let h = Float(proche ? 1.9 + 2.3 * hasard(g, 3) : 2.6 + 6.2 * pow(hasard(g, 3), 1.6)); batiment(x, z, Float(2.5 + 1.2 * hasard(g, 4)), Float(2.5 + 1.2 * hasard(g, 5)), h, g, Float(hasard(g, 6) - 0.5) * 0.12) } }
  // chaussée le long du chemin, voitures garées, étals
  var sg: Float = -8; while sg < ch.long + 1.2 { let (p, d) = ch.en(sg), (p2, _) = ch.en(sg + 0.6); let r = simd_cross(V(0, 1, 0), d); _ = p2; ville.carre(p + V(0, 0.012, 0), r * 1.75, -d * 0.36, lin(0x3b62d8)); if Int((sg + 8) / 0.6) % 3 == 0 { for q in [-1.55, 1.55] as [Float] { ville.carre(p + r * q + V(0, 0.02, 0), r * 0.05, -d * 0.3, lin(0x9db8ff)) } }; sg += 0.6 }
  for k in 0..<64 { let sl = 4 + Float(k) * ch.long / 64, (p, d) = ch.en(sl), r = simd_cross(V(0, 1, 0), d); let c: Float = k % 2 == 0 ? 1 : -1, o = p + r * c * 2.6, q = atan2f(d.x, d.z); if o.z < -104 { continue }
    if k % 4 == 1 { ville.boite(o + V(0, 0.12, 0), V(0.62, 0.32, 1.35), lin([0xf3f5fb, 0x7ea0ff, 0xffb21a, 0x9db8ff][(k / 4) % 4]), b: 0.09, q: q); ville.boite(o + V(0, 0.42, 0), V(0.54, 0.26, 0.72), lin(0x16287a), b: 0.08, q: q); for (x, z) in [(-0.26, 0.42), (0.26, 0.42), (-0.26, -0.42), (0.26, -0.42)] as [(Float, Float)] { ville.boite(o + r * x + d * z, V(0.12, 0.24, 0.24), lin(0x0b1640), b: 0.05, q: q) } }
    else if k % 4 == 3 { ville.boite(o, V(0.05, 1.05, 0.05), lin(0xc9d6ff), b: 0.01); ville.boite(o, V(0.8, 0.42, 0.5), lin(0x5c84f2), b: 0.03, q: q); let cn = cyl(0.78, 0.34, mat(k % 8 == 3 ? 0xf3f5fb : 0xffb21a, rug: 0.55), en: o + V(0, 1.16, 0), r2: 0.02); (cn.geometry as! SCNCone).radialSegmentCount = 8; s.root.addChildNode(cn) } }
  s.root.addChildNode(SCNNode(geometry: ville.geometrie(mPeint)))
  let mv = SCNMaterial(); mv.lightingModel = .constant; mv.diffuse.contents = NSColor.white; mv.shaderModifiers = [.fragment: "#pragma arguments\nfloat temps;\nfloat vie;\n#pragma body\nfloat al = smoothstep(0.0, 0.35, temps - _surface.diffuseTexcoord.x) * vie;\n_output.color.rgb = mix(float3(0.012, 0.03, 0.13), float3(1.9, 1.05, 0.36) * _surface.diffuseTexcoord.y, al);"]; mv.setValue(Float(0), forKey: "temps"); mv.setValue(Float(1), forKey: "vie")
  let nv = SCNNode(geometry: vitres.geometrie(mv)); nv.castsShadow = false; s.root.addChildNode(nv)
  // palmiers bleus
  let pal = palmier(3.4); func teinte(_ n: SCNNode) { n.geometry?.firstMaterial?.diffuse.contents = rgb(n.geometry is SCNShape ? 0x6f95ff : 0x3a5fce); n.childNodes.forEach(teinte) }; teinte(pal); let palF = pal.flattenedClone()
  for k in 0..<46 { let (p, d) = ch.en(2 + Float(k) * ch.long / 46), r = simd_cross(V(0, 1, 0), d); let o = p + r * (k % 2 == 0 ? 3.5 : -3.5); if o.z < -103 || simd_distance(SIMD2(o.x, o.z), SIMD2(0, -80)) < 8 { continue }; let c = palF.clone(); s.met(c, o, rot: V(0, Float(hasard(k, 8)) * 360, 0), ech: Float(0.72 + 0.4 * hasard(k, 9))) }
  // rond-point : la place et son étoile
  let bl = mat(0x4d78ee, rug: 0.4), orM = mat(0xffb21a, rug: 0.22, metal: 0.85); s.met(cyl(6.2, 0.35, bl), V(0, 0.17, -80)); s.met(cyl(4.6, 0.4, mat(0x7ea0ff, rug: 0.4)), V(0, 0.5, -80)); s.met(cyl(0.95, 7.2, mat(0xe7edff, rug: 0.35, vernis: 0.5), r2: 0.42), V(0, 4.3, -80)); let et = s.met(etoile3D(1.5, orM), V(0, 9.1, -80)); s.anime { t in et.rotD = V(0, Float(t * 28), 0) }
  // la boutique, éteinte puis ouverte
  let bz = zFin - 6.2, b0 = s.met(boutique(0xf97316, enseigne: "TA BOUTIQUE", ouverte: false), V(0, 0, bz), ech: 2.3), b1 = s.met(boutique(0xf97316, enseigne: "TA BOUTIQUE", ouverte: true), V(0, 0, bz), ech: 2.3)
  let lb = SCNNode(), ll = SCNLight(); ll.type = .omni; ll.color = rgb(0xffc07a); ll.attenuationStartDistance = 2; ll.attenuationEndDistance = 24; lb.light = ll; s.met(lb, V(0, 5, bz + 7)); s.anime { t in let on = t > tLum; b0.isHidden = on; b1.isHidden = !on; ll.intensity = CGFloat(230 * doux((t - tLum) / 0.4)) }
  s.confettis(tLum + 0.15, 170, V(0, 3, bz + 6), couleurs: [0xffb21a, 0xffffff, 0x7ea0ff, 0xffe7a3]); s.sons.removeLast()

  // ------------------------------------------------ dominos : un seul objet recalculé à chaque image
  let D = V(0.5, ph.h, ph.e), mod = Boite.modele(D, 0.028), total = M + foule.count + 1; var idx: [UInt32] = []; idx.reserveCapacity(total * 132); for k in 0..<total { for q in Boite.idx { idx.append(q + UInt32(k * 24)) } }
  var mail = Maillage(); mail.p = Array(repeating: V(0, 0, 0), count: total * 24); mail.n = mail.p; mail.c = Array(repeating: blanc4, count: total * 24); mail.u = Array(repeating: SIMD2(0.02, 0.02), count: total * 24); mail.i = idx; let elem = mail.elem()
  let base: [(V, V, V)] = (0..<M).map { let (p, d) = ch.en(Float($0) * pas); return (p + d * ph.e / 2, d, simd_cross(V(0, 1, 0), d)) }
  let coin = (0..<24).map { (mod.p[$0] + V(0, D.y / 2, -ph.e / 2), mod.n[$0]) }, repos = acosf(ph.e / pas)
  func pose(_ k: Int, _ o: V, _ f: V, _ r: V, _ th: Float, _ col: SIMD4<Float>, tuile: Int, logo: Bool = false) { let c = cosf(th), sn = sinf(th), up = V(0, 1, 0) * c + f * sn, av = f * c - V(0, 1, 0) * sn
    for j in 0..<24 { let (q, m) = coin[j], i = k * 24 + j; mail.p[i] = o + r * q.x + up * q.y + av * q.z; mail.n[i] = r * m.x + up * m.y + av * m.z; mail.c[i] = col
      if abs(m.z) > 0.5 { if logo { let wx = o.x + r.x * q.x, wz = o.z - q.y * sinf(repos); mail.u[i] = SIMD2(0.5 + 0.5 * min(0.995, max(0.005, 0.5 + wx / cote)), min(0.995, max(0.005, 0.5 + (wz - zMil) / cote))) } else { let ux = m.z < 0 ? 0.5 - q.x / D.x : 0.5 + q.x / D.x; mail.u[i] = SIMD2((Float(tuile) + ux) * 0.25, 1 - q.y) } } else { mail.u[i] = SIMD2(0.02, 0.02) } } }
  let nd = SCNNode(); s.root.addChildNode(nd); let av0 = V(0, 0, -1), dr0 = V(-1, 0, 0)
  // le tout dernier domino, celui de la blague
  let tGag = T.m(10, 1.03) - 1.29, dG = simd_normalize(V(0.75, 0, 0.35))
  s.anime { t in let w = vague(t), bout = t < tRe0 + 0.05
    for j in 0..<M { let th = ph.theta(j, M, w, bout: bout), k = j == 0 ? 1 : min(1, max(0, (th - 0.06) / 0.5)); pose(j, base[j].0, base[j].1, base[j].2, th, blanc4 + (or4 - blanc4) * k, tuile: 0) }
    let wr = rangs(t), sourit = t > tPose, joie = t < tPose ? 0 : t > tFoule ? 0 : exp(-(t - tPose) * 0.9), att = t > T.d(4) && t < tPose ? 1.0 : 0
    for (i, f) in foule.enumerated() { var th = ph.theta(f.2, NR, wr - f.3 * 0.9, bout: true); if th == 0 && t < tFoule { let q = hasard(i, 5) * 6.28; th = Float(0.012 * att * max(0, sin(t * 2.1 + q)) + 0.1 * joie * abs(sin(t * 13 + q))) }
      let lg = f.2 >= NC, tb = th > 0.75; let k = min(1, max(0, (th - 0.06) / 0.5)); pose(M + i, V(f.0, 0, f.1), av0, dr0, th, lg ? (tb ? SIMD4(1, 1, 1, 1) : blanc4) : blanc4 + (or4 - blanc4) * k, tuile: sourit ? 0 : 1, logo: lg && tb) }
    let u = t - tGag, thG = u < 0 ? 0.02 * Float(max(0, sin((t - T.d(10)) * 3)) * clamp((t - T.d(10)) / 2)) : min(Float.pi / 2, 0.03 * coshf(Float(u) * 3.6)); pose(total - 1, V(-0.82, t < T.d(10) - 0.2 ? -9 : 0.44, zMil + 12.6), dG, simd_cross(V(0, 1, 0), dG), thG, or4, tuile: 0)
    nd.geometry = mail.geometrie(mDom, element: elem) }

  // ------------------------------------------------ la pièce qui tombe du ciel
  let halo = s.halo(0xffd272, V(0, 1.4, zS - 0.8), 7, 0); halo.renderingOrder = 5
  let chuteS = 0.7; s.anime { t in let u = t - (tPose - chuteS); gS.isHidden = u < 0; let y = u < chuteS ? 15 * (1 - (u / chuteS) * (u / chuteS)) : 0.28 * abs(sin((u - chuteS) * 9)) * exp(-(u - chuteS) * 7); gS.simdPosition.y = Float(max(0, y))
    let v = t - tCho; var th = 0.0; if v > 0 { th = 0.09 * cosh(v * 3.7) - 0.09; let mx = 1.36; if th > mx { let q = v - acosh((mx + 0.09) / 0.09) / 3.7; th = mx - 0.05 * abs(sin(q * 11)) * exp(-q * 6) } }
    gS.simdEulerAngles = V(-Float(th), Float(u < chuteS ? (chuteS - u) * 2.4 : 0), 0); halo.geometry!.firstMaterial!.transparency = CGFloat(0.5 * doux((t - tPose) / 0.3) * (1 - doux((t - tCho) / 0.4))) }
  let onde = s.met(anneau(1, 0.035, neon(0xffd272, 1.5)), V(0, 0.05, zS)); onde.castsShadow = false; s.anime { t in let u = (t - tPose) / 0.8; onde.isHidden = u <= 0 || u >= 1; let k = Float(0.4 + 5.5 * sortie(u)); onde.simdScale = V(k, 1, k); onde.opacity = CGFloat(pow(1 - clamp(u), 1.5)) }
  func nuee(_ o: V, _ at: Double, _ n: Int, _ r: Float, _ ta: CGFloat) { for i in 0..<n { let q = SCNPlane(width: ta, height: ta); let m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = lueur(0xb9ccff); m.writesToDepthBuffer = false; q.materials = [m]; let f = SCNNode(geometry: q); f.castsShadow = false; f.constraints = [SCNBillboardConstraint()]; s.root.addChildNode(f); let an = Float(i) / Float(n) * 6.28 + Float(hasard(i, 2)), v = Float(0.5 + 0.6 * hasard(i, 3))
      s.anime { t in let u = t - at; f.isHidden = u <= 0 || u > 1.5; if u <= 0 { return }; let k = Float(1 - exp(-3.2 * u)); f.simdPosition = o + V(cosf(an) * r * v * k, 0.12 + 0.5 * k * v, sinf(an) * r * v * k); f.simdScale = V(repeating: 0.4 + 1.5 * k); m.transparency = CGFloat(0.34 * pow(1 - clamp(u / 1.5), 1.6)) } } }
  nuee(V(0, 0, zS), tPose, 26, 2.6, 1.0); let (pf, _) = ch.en(ch.long + 0.7); nuee(pf, tVide + 0.34, 12, 0.9, 0.4)

  // ------------------------------------------------ l'appel à l'action, posé sur le logo
  let P = V(0, 2.75, zMil + 1.5), gA = s.met(SCNNode(), P), t1 = T.mot(9, "video"), zA = T.mot(9, "abonne"), zJ = max(zA + 0.52, T.mot(9, "aime")), zP = max(zJ + 0.52, T.mot(9, "partage"))   // s'abonner, aimer, partager : sur le mot
  let t2 = Tel(ecranJB(), cadre: 0xffc43d), gT = s.met(SCNNode(), V(0, 0.35, 0), dans: gA); s.met(t2.noeud, dans: gT); s.surgit(t2.noeud, t1, de: V(0, -6, 0), tour: V(0, 220, 0), son: nil, vite: 0.7); s.anime { t in gT.rotD = V(Float(4 + 3 * sin(t * 0.8)), Float(-24 + 38 * doux((t - t1) / 6)), 3) }
  let pi = s.met(boutonAbonne(), V(0, -2.0, 1.5), rot: V(-6, 0, 0), dans: gA); s.surgit(pi, zA, de: V(0, -2, 2), tour: V(-120, 0, 0), son: nil); s.flotte(pi, 0.05, 1.3)
  let co = s.met(coeur3D(1.1), V(1.28, 1.25, 1.0), rot: V(0, -14, 10), dans: gA); s.surgit(co, zJ, de: V(3, 1, 2), tour: V(0, 360, 0), son: nil); s.flotte(co, 0.12, 1.2, 1, tourne: 9)
  let pa = s.met(partage3D(0.92), V(1.2, -0.35, 1.2), rot: V(0, -14, 4), dans: gA); s.surgit(pa, zP, de: V(3, -1, 2), tour: V(0, 360, 0), son: nil); s.flotte(pa, 0.1, 1.1, 2, tourne: 9)
  let lo = s.met(logo3D(1.0), V(-1.32, -0.1, 1.0), rot: V(0, 20, -8), dans: gA); s.surgit(lo, t1 + 0.55, de: V(-3, 0, 2), tour: V(0, -360, 0), son: nil); s.flotte(lo, 0.12, 1.1, 2, tourne: 9)
  let tF = T.d(10); s.anime { t in let k = Float(entree((t - tF + 0.35) / 0.7)); gA.simdPosition = P + V(0, 9 * k, 0); gA.isHidden = k >= 1 || t < t1 - 0.1 }
  // la signature
  let gF = s.met(SCNNode(), V(0, 0.45, zMil + 9.5)); let l3 = s.met(logo3D(1.15), V(0, 1.75, 0), rot: V(-4, 8, 0), dans: gF), tx = s.met(texte3D("JBDIGIT", 0.56, prof: 0.28, face: mat(0xf3f5fb, rug: 0.25, vernis: 0.8), cote: mat(0xffb21a, rug: 0.2, metal: 0.8)), V(0, 0.62, 0.15), rot: V(-4, -5, 0), dans: gF); s.surgit(l3, tF + 0.5, de: V(0, 4, 0), tour: V(0, -300, 0), son: nil); s.surgit(tx, tF + 0.7, de: V(0, 4, 0), tour: V(0, 60, 0), son: nil)

  // ------------------------------------------------ une seule caméra
  func suit(_ t: Double, _ rec: Float, _ dv: Float, _ cote: Float, _ h: Float) -> (V, V) { let sl = Float(min(vague(t), fM)) * pas, (p, d) = ch.en(sl - rec), (q, _) = ch.en(sl + dv); return (p + simd_cross(V(0, 1, 0), d) * cote + V(0, h, 0), q + V(0, 0.45, 0)) }
  func sm(_ t: Double, _ a: Double, _ b: Double) -> Float { Float(doux((t - a) / (b - a))) }
  filme(s, [
    Cadre(debut: 0, glisse: 1, oeil: { t in V(0.62 - 0.25 * sm(t, 0, 4), 0.78 + 0.25 * sm(t, 1, 4), 3.1 - 0.75 * sm(t, 0, 2.6)) }, vise: { t in V(0.02, 0.36, -0.6 * sm(t, 1.5, 4)) }, angle: { _ in 38 }),
    Cadre(debut: T.d(1) - 0.7, glisse: 1.9, oeil: { suit($0, 3.4, 3, 0.95, 1.75).0 }, vise: { suit($0, 3.4, 3.4, 0, 0).1 }, angle: { _ in 58 }),
    Cadre(debut: T.d(2) - 0.9, glisse: 2.6, oeil: { t in let q = -0.35 + 1.15 * Float((t - T.d(2)) / (T.d(3) - T.d(2))), h = Float((t - T.d(2)) / (T.d(3) - T.d(2))); return V(27 * sinf(q), 25 - 6 * h, -80 + 27 * cosf(q)) }, vise: { _ in V(0.5, 0, -80) }, angle: { _ in 50 }, haut: 3),
    Cadre(debut: T.d(3) - 0.5, glisse: 2.5, oeil: { t in V(1.75 - 0.5 * sm(t, T.d(3), tVide), 0.62 + 0.1 * sm(t, T.d(3), tVide), -114.6) }, vise: { t in V(-0.1, 0.38, -110.6 - 1.2 * sm(t, T.m(3, 0.4), tVide + 0.8)) }, angle: { _ in 44 }),
    Cadre(debut: tVide + 1.35, glisse: 3.0, oeil: { t in V(-2.6 + 2.2 * Float((t - T.d(4)) / (T.d(5) - T.d(4))), 1.9 - 0.5 * Float((t - T.d(4)) / (T.d(5) - T.d(4))), -106.9 - 2.4 * Float((t - T.d(4)) / (T.d(5) - T.d(4)))) }, vise: { _ in V(0.1, 0.75, -115) }, angle: { _ in 46 }, haut: 2.2),
    Cadre(debut: T.d(5) - 0.5, glisse: 2.2, oeil: { t in V(0, 2.0 + 2.2 * sm(t, T.d(5), T.d(6)), -111.2 + 0.9 * sm(t, T.d(5), T.d(6))) }, vise: { t in V(0, 0.4, -118.5 - 3 * sm(t, T.d(5), T.d(6))) }, angle: { _ in 50 }),
    Cadre(debut: T.d(6) - 0.35, glisse: 1.5, oeil: { t in V(1.9 - 0.7 * sm(t, tPose, T.d(7)), 1.0, -107.0 - 0.8 * sm(t, tPose, T.d(7))) + V(0, Float(0.1 * exp(-max(0, t - tPose) * 7) * sin((t - tPose) * 60) * (t > tPose ? 1 : 0)), 0) }, vise: { _ in V(0, 1.45, -113) }, angle: { _ in 46 }),
    Cadre(debut: T.d(7) - 0.3, glisse: 1.6, oeil: { t in V(2.5 - 0.6 * sm(t, T.d(7), T.d(8)), 2.3, -110.4) }, vise: { _ in V(-2.3, 0.35, -102.6) }, angle: { _ in 50 }),
    Cadre(debut: T.d(8) - 0.7, glisse: 1.7, oeil: { _ in V(1.5, 1.7, -106.9) }, vise: { _ in V(0, 1.1, -113.4) }, angle: { _ in 48 }),
    Cadre(debut: tFoule - 0.25, glisse: 2.0, oeil: { t in V(0, 7.5, -109 - 14 * sm(t, tFoule, T.d(9))) }, vise: { t in V(0, 0.4, -121 - 22 * sm(t, tFoule, T.d(9))) }, angle: { _ in 54 }),
    Cadre(debut: T.d(9) - 1.5, glisse: 1.9, oeil: { t in V(0, 39, zMil + 10) }, vise: { _ in V(0, 0, zMil + 2.2) }, angle: { _ in 50 }),
    Cadre(debut: t1 - 0.9, glisse: 2.0, oeil: { t in P + V(Float(0.5 * sin(t * 0.4)), 0.5, 12.1 - 0.7 * sm(t, t1, tF)) }, vise: { _ in P + V(0, 0.1, 0) }, angle: { _ in 40 }),
    Cadre(debut: tF - 0.3, glisse: 1.8, oeil: { t in V(-0.45 + 0.7 * sm(t, tF, T.total), 2.7, zMil + 19.0 - 0.7 * sm(t, tF, T.total)) }, vise: { _ in V(0, 2.25, zMil + 10) }, angle: { _ in 45 }) ])
  s.anime { t in let v = s.vise(t), o = s.oeil(t), dist = simd_distance(o, v), c = v + (o - v) * 0.12; sol.simdPosition = V(c.x, 0, c.z) + dirS * 62; sol.simdLook(at: V(c.x, 0, c.z)); ls.orthographicScale = CGFloat(min(34, max(7, dist * 0.85)))
    let panne = doux((t - tVide - 0.35) / 1.0) * (1 - doux((t - tPose) / 0.5) * 0.55) * (1 - doux((t - tFoule) / 0.8)); mv.setValue(Float(t), forKey: "temps"); mv.setValue(Float(1 - 0.9 * panne), forKey: "vie"); cam.exposureOffset = CGFloat(-0.75 * panne); cam.saturation = CGFloat(1.1 - 0.4 * panne); s.ouverture = dist > 20 ? 6 : 0.9 }
  // ------------------------------------------------ repères pour le son
  var x = 0.0, wp = -1.0; while x < T.total { let w = floor(min(vague(x), fM - 1)); if w != wp && w >= 0 { if abs(w - wp) >= 1 && wp >= 0 { s.sons.append((x, w > wp ? "domino" : "domino-retour", abs(w - wp))) }; wp = w }; x += 1 / 240 }
  x = tFoule; wp = -1; while x < T.d(9) + 1 { let w = floor(rangs(x)); if w != wp && w < Double(NR) { s.sons.append((x, "rang", w)); wp = w }; x += 1 / 240 }
  for (n, t) in [("premier", tDebut), ("boutique", tLum), ("vide", tVide + 0.34), ("pose", tPose), ("rembobine", tRe0), ("recommence", tRe1), ("choc-site", tCho), ("site-tombe", tFoule), ("telephone", t1), ("abonne", zA), ("aime", zJ), ("partage", zP), ("logo", tF + 0.5), ("gag", tGag + 1.29)] { s.son(n, t) } }
