import SceneKit
import AppKit
// 27 · Le cahier de commandes : une porte s'ouvre, toutes les pages s'envolent. Décor dans Monde27.swift.
let film27 = Film(nom: "27-le-cahier", musique: "sunny", amb: Ambiance(haut: 0xffc64a, bas: 0xffe7b0, halo: 0xfff3cf, cle: 0xfff0d6, contre: 0x9fd8ff, accent: 0xffffff, accent2: 0xffe27a), couverture: ["TES COMMANDES", "*S'ENVOLENT !*"], accroche: "Tes commandes s'envolent", plans: [
  Plan("Voici ton cahier de commandes. Il en a vu, des choses !", mini: 4.4, dits: [("TON *CAHIER*", "cahier", "vu"), ("IL EN A *VU* !", "vu", "")]),
  Plan("Des numéros, des flèches, des ratures… et une tache de sauce !", dits: [("NUMÉROS, *FLÈCHES*", "numeros", "ratures"), ("*RATURES*…", "ratures", "tache"), ("ET UNE TACHE DE *SAUCE* !", "tache", "")]),
  Plan("Lundi, dix commandes. Mardi, vingt. Mercredi, tu écris dans la marge !", dits: [("LUNDI : *10*", "lundi", "mardi"), ("MARDI : *20*", "mardi", "mercredi"), ("DANS LA *MARGE* !", "mercredi", "")]),
  Plan("Et là, quelqu'un ouvre la porte…", mini: 3.8, dits: [("QUELQU'UN *OUVRE LA PORTE*…", "ouvre", "")]),
  Plan("Une page s'envole. Puis deux. Puis toutes !", mini: 4.4, dits: [("*UNE* PAGE", "page", "deux"), ("PUIS *DEUX*", "deux", "toutes"), ("PUIS *TOUTES* !", "toutes", "")]),
  Plan("La robe rouge de Fatou ? Envolée ! La livraison de midi ? Envolée !", dits: [("LA ROBE DE *FATOU* ?", "robe", "envolee"), ("*ENVOLÉE* !", "envolee", "livraison"), ("LA LIVRAISON DE *MIDI* ?", "livraison", "envolee#2"), ("*ENVOLÉE* !", "envolee#2", "")]),
  Plan("Stop ! On arrête tout. On respire.", mini: 4.6, dits: [("*STOP !*", "stop", "respire"), ("ON *RESPIRE*", "respire", "")]),
  Plan("Et si chaque commande se rangeait toute seule ?", mini: 4.4, dits: [("*CHAQUE* COMMANDE", "chaque", "rangeait"), ("RANGÉE *TOUTE SEULE*", "rangeait", "")]),
  Plan("Avec ta boutique en ligne, le client choisit, il commande, et toi, tu retrouves tout au même endroit.", dits: [("TA BOUTIQUE *EN LIGNE*", "boutique", "choisit"), ("IL *CHOISIT*", "choisit", "commande"), ("IL *COMMANDE*", "commande", "toi"), ("*TOUT* AU MÊME ENDROIT", "tout", "")]),
  Plan("Plus de ratures. Plus de pages perdues. Juste des commandes bien rangées ! " + appelAime, dits: [("PLUS DE *RATURES*", "ratures", "pages"), ("PLUS DE PAGES *PERDUES*", "pages", "juste"), ("TOUT EST *RANGÉ* !", "juste", "video"), ("LA VIDÉO T'A *PLU* ?", "video", "abonne"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("Attends… il manque la page de tata Rose ! [rire]", mini: 6.0, dits: [("LA PAGE DE *TATA ROSE* !", "page", "")], haut: true, taille: 98)
], monde: monde27)
