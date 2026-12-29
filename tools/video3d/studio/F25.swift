import SceneKit
import AppKit
// 25 · Le labyrinthe : le client cherche la boutique, les murs bougent, puis on les casse. Décor dans Monde25.swift.
let film25 = Film(nom: "25-le-labyrinthe", musique: "match", amb: Ambiance(haut: 0xf2696b, bas: 0xffd9a0, halo: 0xffe6bd, cle: 0xfff0d8, contre: 0xb79bff, accent: 0xffe14d, accent2: 0xfff3ad), couverture: ["TROUVE", "*LA BOUTIQUE*"], accroche: "Trouve la boutique", plans: [
  Plan("Bienvenue dans le grand jeu… Trouve la boutique !", mini: 4.2, dits: [("LE GRAND *JEU*", "jeu", "trouve"), ("*TROUVE* LA BOUTIQUE !", "trouve", "")]),
  Plan("Voici ton client. Il est motivé. Il veut acheter. Il entre !", mini: 4.6, dits: [("TON *CLIENT*", "client", "motive"), ("IL EST *MOTIVÉ*", "motive", "veut"), ("IL VEUT *ACHETER*", "veut", "entre"), ("IL *ENTRE* !", "entre", "")]),
  Plan("Il cherche tes produits. À gauche, une vieille photo floue. Demi-tour !", mini: 6.0, dits: [("TES *PRODUITS* ?", "produits", "gauche"), ("PHOTO *FLOUE*", "photo", "demi"), ("*DEMI-TOUR* !", "demi", "")]),
  Plan("Il cherche ton adresse. À droite, un statut qui a disparu. Demi-tour !", mini: 6.0, dits: [("TON *ADRESSE* ?", "adresse", "droite"), ("STATUT *DISPARU*", "statut", "demi"), ("*DEMI-TOUR* !", "demi", "")]),
  Plan("Il cherche tes horaires. Tout droit… et paf ! Un mur.", mini: 4.8, dits: [("TES *HORAIRES* ?", "horaires", "paf"), ("*PAF* !", "paf", "")]),
  Plan("Il t'écrit. Il attend. Il attend encore. Et les murs bougent !", mini: 6.0, dits: [("IL T'*ÉCRIT*", "ecrit", "attend"), ("IL *ATTEND*…", "attend", "murs"), ("LES MURS *BOUGENT* !", "murs", "")]),
  Plan("Ton client ne veut pas jouer. Il veut juste acheter !", mini: 4.2, dits: [("IL NE VEUT PAS *JOUER*", "client", "juste"), ("IL VEUT *ACHETER* !", "juste", "")]),
  Plan("Alors nous, on casse les murs !", mini: 5.1, dits: [("ON *CASSE* LES MURS !", "casse", "")]),
  Plan("Tes produits, ton adresse, tes horaires, ton numéro : tout au même endroit, sur ton site.", mini: 5.9, dits: [("*TOUT* AU MÊME ENDROIT", "tout", "")]),
  Plan("Une seule ligne droite, de son téléphone jusqu'à ta porte ! " + appelAime, mini: 7.6, dits: [("UNE *LIGNE DROITE*", "ligne", "video"), ("LA VIDÉO T'A *PLU* ?", "video", "abonne"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("Euh… par contre, on cherche encore le premier client ! [rire]", mini: 6.0, dits: [("ON CHERCHE *LE PREMIER CLIENT*", "cherche", "")], haut: true, taille: 98)
], monde: monde25)
