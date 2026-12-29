import SceneKit
import AppKit
// 24 · La partie cachée : un iceberg, le site au sommet, le vrai travail sous l'eau. Décor dans Monde24.swift.
let film24 = Film(nom: "24-la-partie-cachee", musique: "seo", amb: Ambiance(haut: 0x2f9be0, bas: 0xbfeaf8, halo: 0xffffff, cle: 0xfff6e2, contre: 0x8fe4ff, accent: 0xffd23f, accent2: 0xffe98a), couverture: ["LA PARTIE", "*CACHÉE*"], accroche: "La partie cachée", plans: [
  Plan("Regarde ce site. Il est beau, non ?", mini: 3.2, dits: [("REGARDE CE *SITE*", "regarde", "beau"), ("IL EST *BEAU* !", "beau", "")]),
  Plan("De belles photos, de belles couleurs, un joli bouton. Tu te dis : c'est facile !", dits: [("DE BELLES *PHOTOS*", "photos", "couleurs"), ("DE BELLES *COULEURS*", "couleurs", "bouton"), ("UN JOLI *BOUTON*", "bouton", "tu"), ("*FACILE* !", "facile", "")]),
  Plan("Mais ça, c'est juste la pointe. Viens, on plonge !", mini: 4.8, dits: [("JUSTE LA *POINTE*", "pointe", "viens"), ("ON *PLONGE* !", "plonge", "")]),
  Plan("Ici, il y a la vitesse. Ta page s'ouvre avant que ton client perde patience.", dits: [("LA *VITESSE*", "vitesse", "page"), ("TA PAGE *S'OUVRE*", "ouvre", "")]),
  Plan("Plus bas, la sécurité. Le petit cadenas qui dit : tu peux avoir confiance.", dits: [("LA *SÉCURITÉ*", "securite", "petit"), ("LE PETIT *CADENAS*", "cadenas", "tu"), ("*CONFIANCE*", "confiance", "")]),
  Plan("Encore plus bas, Google. C'est là qu'on prépare ton site, pour que tes clients puissent te trouver.", dits: [("PRÊT POUR *GOOGLE*", "google", "clients"), ("ON TE *TROUVE*", "trouver", "")]),
  Plan("Et tout au fond, les écrans. Grand téléphone, petit téléphone, ordinateur : ton site s'adapte.", dits: [("TOUS LES *ÉCRANS*", "ecrans", "ton"), ("TON SITE *S'ADAPTE*", "adapte", "")]),
  Plan("Enlève tout ça… et ta belle page coule !", mini: 5.6, dits: [("*ENLÈVE* TOUT ÇA…", "enleve", "ta"), ("TA PAGE *COULE* !", "coule", "")]),
  Plan("Toi, tu vois la partie qui brille. Nous, on s'occupe de tout ce qui est caché.", mini: 5.3, dits: [("LA PARTIE QUI *BRILLE*", "partie", "nous"), ("CE QUI EST *CACHÉ*", "cache", "")]),
  Plan("Ton métier, c'est de vendre. Le nôtre, c'est de plonger ! " + appelBio, dits: [("TON MÉTIER : *VENDRE*", "metier", "notre"), ("LE NÔTRE : *PLONGER* !", "notre", "clique"), ("CLIQUE SUR LE LIEN EN *BIO*", "clique", "video"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("Franchement, on a froid… mais on est contents ! [rire]", mini: 5.5, dits: [("ON A *FROID*…", "froid", "mais"), ("MAIS *CONTENTS* !", "contents", "")], haut: true, taille: 98)
], monde: monde24)
