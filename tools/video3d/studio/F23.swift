import SceneKit
import AppKit
// 23 · Ta carte est passée à la machine : de la poche du jean au tambour, puis le site que rien ne froisse. Décor dans Monde23.swift.
let film23 = Film(nom: "23-passee-a-la-machine", musique: "sunny", amb: Ambiance(haut: 0x0e8c9c, bas: 0x0a4f63, halo: 0x5fe3e0, cle: 0xfff6e6, contre: 0x7ef0ff, accent: 0xffe14d, accent2: 0xfff6b8), couverture: ["TA CARTE EST PASSÉE", "*À LA MACHINE*"], accroche: "Ta carte est passée à la machine", plans: [
  Plan("Ta carte de visite est magnifique. Beau papier, belles lettres. Bravo !", dits: [("TA *CARTE* DE VISITE", "carte", "beau"), ("*MAGNIFIQUE* !", "beau", "")]),
  Plan("Tu la donnes à un client. Il sourit. Et il la met dans la poche de son jean.", dits: [("TU LA *DONNES*", "donnes", "sourit"), ("DANS LA *POCHE*", "poche", "")]),
  Plan("Et le samedi… le jean passe à la machine !", mini: 4.3, dits: [("LE *SAMEDI*…", "samedi", "jean"), ("À LA *MACHINE* !", "machine", "")]),
  Plan("Ça tourne ! Ça mousse ! Ça essore !", mini: 4.4, dits: [("ÇA *TOURNE* !", "tourne", "ca#2"), ("ÇA *MOUSSE* !", "mousse", "ca#3"), ("ÇA *ESSORE* !", "essore", "")]),
  Plan("Ton nom s'efface. Ton numéro se décolle. Ton adresse part avec l'eau.", dits: [("TON *NOM*", "nom", "ton#2"), ("TON *NUMÉRO*", "numero", "ton#3"), ("TON *ADRESSE*", "adresse", "")]),
  Plan("Le lundi, ton client a besoin de toi. Il fouille sa poche… et il trouve une petite boule de papier.", dits: [("*LUNDI*", "lundi", "client"), ("IL *FOUILLE* SA POCHE", "fouille", "trouve"), ("UNE *BOULE* DE PAPIER", "boule", "")]),
  Plan("Tu étais à un appel de faire une vente !", mini: 3.4, dits: [("À *UN APPEL*", "un", "faire"), ("D'UNE *VENTE*", "vente", "")]),
  Plan("Un site, lui, ne se froisse pas. Il ne se mouille pas. Et il ne reste pas au fond d'une poche.", dits: [("NE SE *FROISSE* PAS", "froisse", "il"), ("NE SE *MOUILLE* PAS", "mouille", "et"), ("PAS AU *FOND* D'UNE POCHE", "fond", "")]),
  Plan("Ton client tape ton nom, et tout est là : tes photos, tes services, ton numéro.", dits: [("IL TAPE TON *NOM*", "tape", "tout"), ("*TOUT* EST LÀ", "tout", "")]),
  Plan("On te crée la carte de visite que personne ne peut perdre ! " + appelReseaux, dits: [("LA CARTE QU'ON NE *PERD PAS*", "carte", "clique"), ("CLIQUE SUR LE LIEN EN *BIO*", "clique", "video"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("Par contre, le jean, lui… il est très propre ! [rire]", mini: 6.6, dits: [("IL EST TRÈS *PROPRE* !", "propre", "")], haut: true, taille: 98)
], monde: monde23)
