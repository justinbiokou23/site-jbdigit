import SceneKit
import AppKit
// 26 · La pince : la machine attrape ce qui se voit ; toi, tu es tout au fond. Décor dans Monde26.swift.
let film26 = Film(nom: "26-la-pince", musique: "fete", amb: Ambiance(haut: 0x2a1052, bas: 0x0c0a2a, halo: 0xff4fa3, cle: 0xfff1e0, contre: 0x45d8ff, accent: 0xffe14d, accent2: 0xfff6b8), couverture: ["LA PINCE", "*NE TE VOIT PAS*"], accroche: "La pince", plans: [
  Plan("Approche, approche ! Un jeton, une chance !", mini: 3.8, dits: [("*APPROCHE* !", "approche", "un"), ("UN JETON, UNE *CHANCE* !", "jeton", "")]),
  Plan("Voici la machine. Dedans, il y a toi… et tous tes concurrents.", mini: 5.1, dits: [("DEDANS, IL Y A *TOI*…", "dedans", "tous"), ("ET TES *CONCURRENTS*", "tous", "")]),
  Plan("Ton client arrive. Il met son jeton. La pince descend !", mini: 5.6, dits: [("TON *CLIENT* ARRIVE", "client", "met"), ("LA PINCE *DESCEND* !", "pince", "")]),
  Plan("Qu'est-ce qu'elle attrape ? Ce qui est tout en haut. Ce qui se voit !", mini: 5.0, dits: [("TOUT EN *HAUT*", "tout", "voit"), ("CE QUI SE *VOIT* !", "voit", "")]),
  Plan("Et toi ? Toi, tu es là ! Tout au fond, derrière le gros éléphant.", mini: 5.2, dits: [("ET *TOI* ?", "toi", "tout"), ("TOUT AU *FOND*", "tout", "derriere"), ("DERRIÈRE L'*ÉLÉPHANT*", "derriere", "")]),
  Plan("Tu es peut-être le meilleur. Mais personne ne le sait !", mini: 4.7, dits: [("PEUT-ÊTRE LE *MEILLEUR*", "peut", "personne"), ("*PERSONNE* NE LE SAIT", "personne", "")]),
  Plan("Il rejoue. Et encore une fois, il prend ton voisin !", mini: 5.6, dits: [("IL *REJOUE*", "rejoue", "prend"), ("IL PREND TON *VOISIN* !", "prend", "")]),
  Plan("Sur Internet, c'est pareil. On choisit ceux qu'on voit.", mini: 4.7, dits: [("SUR *INTERNET* ? PAREIL", "internet", "choisit"), ("ON CHOISIT *CEUX QU'ON VOIT*", "choisit", "")]),
  Plan("On te crée un site clair, beau, et bien préparé pour Google. Et hop, tu remontes !", mini: 6.6, dits: [("UN SITE *CLAIR* ET *BEAU*", "site", "bien"), ("PRÊT POUR *GOOGLE*", "bien", "hop"), ("TU *REMONTES* !", "hop", "")]),
  Plan("La pince descend… elle arrive… et cette fois, c'est toi ! " + appelAime, mini: 7.6, dits: [("ELLE *ARRIVE*…", "arrive", "cette"), ("CETTE FOIS, C'EST *TOI* !", "cette", "video"), ("LA VIDÉO T'A *PLU* ?", "video", "abonne"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("Ah non, désolé… on ne rembourse pas les jetons ! [rire]", mini: 6.4, dits: [("ON NE *REMBOURSE* PAS", "rembourse", "")], haut: true, taille: 98)
], monde: monde26)
