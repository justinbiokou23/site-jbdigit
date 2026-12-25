import SceneKit
import AppKit
// 21 · Un seul client : une file de dominos traverse Cotonou, d'une seule prise. Le décor est dans Monde21.swift.
let film21 = Film(nom: "21-un-seul-client", musique: "sunny", amb: Ambiance(haut: 0x16307e, bas: 0x0b1a4d, halo: 0x3b6cf0, cle: 0xfff0d8, contre: 0x5b8cff, accent: 0xffc43d, accent2: 0xffe7a3), couverture: ["UN SEUL", "*CLIENT*", "SUFFIT"], accroche: "Un seul client", plans: [
  Plan("Un client content. Un seul. Regarde bien ce qu'il peut déclencher.", ton: "sourire", titres: [("*UN* CLIENT CONTENT", 0, 0.5), ("REGARDE *BIEN*", 0.54, 1)]),
  Plan("Il en parle à sa sœur. Sa sœur en parle au bureau. Et le bureau en parle à tout le quartier !", ton: "energie", titres: [("SA *SŒUR*", 0.1, 0.3), ("LE *BUREAU*", 0.42, 0.62), ("TOUT LE *QUARTIER*", 0.74, 1)]),
  Plan("Ça, c'est le bouche-à-oreille. La plus vieille publicité du monde. Et tout le monde l'écoute.", ton: "normal", titres: [("LE *BOUCHE-À-OREILLE*", 0.08, 0.96)]),
  Plan("Et puis quelqu'un demande : il a un site ? … Et là… plus rien.", ton: "doute", mini: 5.6, titres: [("« IL A UN *SITE* ? »", 0.3, 0.66), ("PLUS *RIEN*", 0.76, 1)]),
  Plan("Pas de photos. Pas d'adresse. Pas d'horaires. Alors il range son téléphone… et il oublie.", ton: "grave", titres: [("PAS DE *PHOTOS*", 0, 0.17), ("PAS D'*ADRESSE*", 0.18, 0.36), ("PAS D'*HORAIRES*", 0.37, 0.56), ("IL *OUBLIE*", 0.8, 1)]),
  Plan("Et derrière, tout le monde attendait. Ils étaient prêts. Il manquait une seule pièce.", ton: "normal", titres: [("ILS ÉTAIENT *PRÊTS*", 0.08, 0.6), ("IL MANQUAIT *UNE PIÈCE*", 0.64, 1)]),
  Plan("Cette pièce, c'est ton site. Et c'est nous qui la posons !", ton: "energie", titres: [("TON *SITE*", 0.36, 1)]),
  Plan("Allez. On rembobine… et on recommence.", ton: "sourire", mini: 3.6, titres: [("ON *REMBOBINE*", 0.15, 0.62), ("ON *RECOMMENCE*", 0.66, 1)]),
  Plan("Un client en parle. Un autre clique. Il voit tes photos, il t'écrit. Et la chaîne ne s'arrête plus !", ton: "energie", mini: 7.2, titres: [("UN AUTRE *CLIQUE*", 0.2, 0.42), ("IL *T'ÉCRIT*", 0.5, 0.68), ("ÇA NE *S'ARRÊTE PLUS*", 0.72, 1)]),
  Plan("Donne à tes clients un endroit où arriver. " + appel, ton: "sourire", titres: [("UN ENDROIT OÙ *ARRIVER*", 0, 0.34), ("LIEN EN *BIO* OU *WHATSAPP*", 0.38, 1)], haut: true, taille: 98),
  Plan("Par contre, les dominos… c'est toi qui les ranges. [rire]", ton: "sourire", mini: 5.5, titres: [("LES DOMINOS, C'EST *TOI*", 0.1, 1)], haut: true, taille: 92)
], monde: monde21, silence: [3, 0.965, 6, 0.625])
