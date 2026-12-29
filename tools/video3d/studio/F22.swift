import SceneKit
import AppKit
// 22 · Après le grand manguier : deux zems, une même boutique. L'un suit les indications, l'autre suit la carte. Le décor est dans Monde22.swift.
let film22 = Film(nom: "22-le-grand-manguier", musique: "sunny", amb: Ambiance(haut: 0x2b95dc, bas: 0xffdcae, halo: 0xcfeaff, cle: 0xfff0d2, contre: 0x8fc9ff, accent: 0xffd21f, accent2: 0xfff2a8), couverture: ["APRÈS LE", "*GRAND*", "*MANGUIER*"], accroche: "Après le grand manguier", plans: [
  Plan("Pour trouver ta boutique, c'est facile !", mini: 3.1, dits: [("C'EST *FACILE* !", "c", "")]),
  Plan("Tu prends la route en terre. Tu tournes après le grand manguier. Et là, tu demandes Rodrigue !", dits: [("LA ROUTE EN *TERRE*", "prends", "terre"), ("LE GRAND *MANGUIER*", "tournes", "et"), ("TU DEMANDES *RODRIGUE*", "demandes", "")]),
  Plan("Deux clients. Deux zems. La même boutique. C'est parti !", mini: 5.4, dits: [("DEUX *CLIENTS*", "deux", "zems"), ("LA MÊME *BOUTIQUE*", "meme", "c"), ("C'EST *PARTI* !", "c", "")]),
  Plan("Le premier suit tes indications. Il cherche le manguier… Ah ! Il y en a trois.", mini: 6.4, dits: [("IL CHERCHE LE *MANGUIER*", "cherche", "ah"), ("IL Y EN A *TROIS* !", "y", "")]),
  Plan("Il demande à une dame, elle l'envoie à gauche. Il demande à un monsieur, il l'envoie à droite !", dits: [("À *GAUCHE* ?", "envoie", ""), ("À *DROITE* ?", "envoie#2", "")]),
  Plan("Le deuxième, lui, a ouvert ton site. Il touche l'adresse, la carte s'affiche, et il file tout droit !", dits: [("IL OUVRE *TON SITE*", "ouvert", "il"), ("IL TOUCHE L'*ADRESSE*", "touche", "carte"), ("TOUT *DROIT* !", "file", "")]),
  Plan("Il arrive. Il choisit. Il achète. Il repart !", mini: 5.6, dits: [("IL *ARRIVE*", "arrive", "choisit"), ("IL *CHOISIT*", "choisit", "achete"), ("IL *ACHÈTE*", "achete", "repart"), ("IL *REPART* !", "repart", "")]),
  Plan("Et le premier ? Il tourne encore. Il a chaud. Il rentre chez lui.", dits: [("ET LE *PREMIER* ?", "premier", "tourne"), ("IL A *CHAUD*", "chaud", "rentre"), ("IL *RENTRE* CHEZ LUI", "rentre", "")]),
  Plan("Un client perdu sur la route, c'est un client qui n'achète pas.", dits: [("UN CLIENT *PERDU*", "client", "c"), ("N'ACHÈTE *PAS*", "n", "")]),
  Plan("On te crée un site, avec ton adresse, ta carte et tes horaires. Et tes clients arrivent du premier coup ! " + appelReseaux, dits: [("ON TE CRÉE UN *SITE*", "cree", "clients"), ("DU *PREMIER COUP* !", "clients", "clique"), ("CLIQUE SUR LE LIEN EN *BIO*", "clique", "video"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("Ah, au fait… Rodrigue a déménagé. [rire]", mini: 5.5, dits: [("RODRIGUE A *DÉMÉNAGÉ*", "rodrigue", "")], haut: true, taille: 92)
], monde: monde22)
