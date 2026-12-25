import Foundation
import AppKit
setvbuf(stdout, nil, _IOLBF, 0)
let a = Array(CommandLine.arguments.dropFirst())
guard let film = films.first(where: { $0.nom == a.first || $0.nom.hasPrefix((a.first ?? "-") + "-") }) else { print(films.map { $0.nom }.joined(separator: "\n")); exit(a.first == "liste" ? 0 : 1) }
let mode = a.count > 1 ? a[1] : "video"
if mode == "lignes" { for p in film.plans { print("\(p.ton)\t\(p.voix)") }; exit(0) }
let bld = ici.appendingPathComponent("build"), rd = Rendu(film)
switch mode {
case "planche": rd.planche(URL(fileURLWithPath: a[2]), a.count > 3 ? a[3].split(separator: ",").map { Double($0)! } : [0.3, 0.82])
case "image": let c = rd.ctx(); rd.image(Double(a[2])!, dans: c); rd.jpg(c.makeImage()!, URL(fileURLWithPath: a[3]))
case "couverture": let c = rd.ctx(); rd.image(0, dans: c); rd.jpg(c.makeImage()!, URL(fileURLWithPath: a[2]), 0.95)
case "part": let k = Int(a[2])!, n = Int(a[3])!; rd.video(bld.appendingPathComponent("\(film.nom)-part\(k).mp4"), part: (k, n))
case "son": rd.sons(bld.appendingPathComponent("\(film.nom)-son.json"))
default: rd.sons(bld.appendingPathComponent("\(film.nom)-son.json")); rd.video(bld.appendingPathComponent("\(film.nom)-muet.mp4")) }
