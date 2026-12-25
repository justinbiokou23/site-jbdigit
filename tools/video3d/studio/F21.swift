import SceneKit
import AppKit
// 21 · Un seul client : une file de dominos traverse Cotonou, d'une seule prise. Le décor est dans Monde21.swift.
let film21 = Film(nom: "21-un-seul-client", musique: "sunny", amb: Ambiance(haut: 0x16307e, bas: 0x0b1a4d, halo: 0x3b6cf0, cle: 0xfff0d8, contre: 0x5b8cff, accent: 0xffc43d, accent2: 0xffe7a3), couverture: ["UN SEUL", "*CLIENT*", "SUFFIT"], accroche: "Un seul client", plans: [
  Plan("Un client content. Un seul. Regarde bien ce qu'il peut déclencher.", ton: "sourire", titres: [("*UN* CLIENT CONTENT", 0, 0.5), ("REGARDE *BIEN*", 0.54, 1)]),
  Plan("Il en parle à sa sœur. Sa sœur en parle au bureau. Et le bureau en parle à tout le quartier !", ton: "energie", titres: [("SA *SŒUR*", 0.15, 0.36), ("LE *BUREAU*", 0.47, 0.66), ("TOUT LE *QUARTIER*", 0.82, 1)]),
  Plan("Ça, c'est le bouche-à-oreille. La plus vieille publicité du monde. Et tout le monde l'écoute.", ton: "normal", titres: [("LE *BOUCHE-À-OREILLE*", 0.08, 0.96)]),
  Plan("Et puis quelqu'un demande : il a un site ? … Et là… plus rien.", ton: "doute", mini: 5.6, titres: [("« IL A UN *SITE* ? »", 0.3, 0.66), ("PLUS *RIEN*", 0.85, 1)]),
  Plan("Pas de photos. Pas d'adresse. Pas d'horaires. Alors il range son téléphone… et il oublie.", ton: "grave", titres: [("PAS DE *PHOTOS*", 0, 0.18), ("PAS D'*ADRESSE*", 0.19, 0.39), ("PAS D'*HORAIRES*", 0.41, 0.57), ("IL *OUBLIE*", 0.88, 1)]),
  Plan("Et derrière, tout le monde attendait. Ils étaient prêts. Il manquait une seule pièce.", ton: "normal", titres: [("ILS ÉTAIENT *PRÊTS*", 0.45, 0.68), ("IL MANQUAIT *UNE PIÈCE*", 0.71, 1)]),
  Plan("Cette pièce, c'est ton site. Et c'est nous qui la posons !", ton: "energie", titres: [("TON *SITE*", 0.31, 1)]),
  Plan("Allez. On rembobine… et on recommence.", ton: "sourire", mini: 3.6, titres: [("ON *REMBOBINE*", 0.32, 0.7), ("ON *RECOMMENCE*", 0.75, 1)]),
  Plan("Un client en parle. Un autre clique. Il voit tes photos, il t'écrit. Et la chaîne ne s'arrête plus !", ton: "energie", mini: 7.2, titres: [("UN AUTRE *CLIQUE*", 0.21, 0.4), ("IL *T'ÉCRIT*", 0.6, 0.74), ("ÇA NE *S'ARRÊTE PLUS*", 0.8, 1)]),
  Plan("Donne à tes clients un endroit où arriver. " + appelReseaux, ton: "sourire", mini: 11.4, titres: [("UN ENDROIT OÙ *ARRIVER*", 0, 0.26), ("CLIQUE SUR LE LIEN EN *BIO*", 0.28, 0.63), ("*ABONNE-TOI*, AIME, PARTAGE", 0.78, 1)], haut: true, taille: 98),
  Plan("Par contre, les dominos… c'est toi qui les ranges. [rire]", ton: "sourire", mini: 5.5, titres: [("LES DOMINOS, C'EST *TOI*", 0.1, 1)], haut: true, taille: 92)
], monde: monde21, silence: [3, 0.99, 6, 0.475])
