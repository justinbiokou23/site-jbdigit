import SceneKit
import AppKit
// 28 · Affaire n° 1 : le client contre ton numéro. Décor dans Monde28.swift.
let film28 = Film(nom: "28-affaire-numero-un", musique: "agence", amb: Ambiance(haut: 0x0f3d3a, bas: 0x2a1410, halo: 0xffe2a8, cle: 0xffedd0, contre: 0x7fb8ff, accent: 0xffd23f, accent2: 0xffedb0), couverture: ["TON NUMÉRO", "*AU TRIBUNAL*"], accroche: "Ton numéro au tribunal", plans: [
  Plan("Silence dans la salle ! L'audience est ouverte.", mini: 4.0, dits: [("*SILENCE* !", "silence", "audience"), ("L'AUDIENCE EST *OUVERTE*", "audience", "")]),
  Plan("Affaire numéro un : le client, contre ton numéro !", mini: 4.4, dits: [("AFFAIRE *N° 1*", "affaire", "client"), ("LE *CLIENT*", "client", "contre"), ("CONTRE *TON NUMÉRO* !", "contre", "")]),
  Plan("Le client a appelé lundi. Ça sonne… personne.", mini: 4.8, dits: [("*LUNDI*, IL APPELLE", "lundi", "sonne"), ("ÇA *SONNE*…", "sonne", "personne"), ("*PERSONNE*.", "personne", "")]),
  Plan("Il a rappelé mardi. Ça sonne… toujours personne !", mini: 4.8, dits: [("*MARDI*, IL RAPPELLE", "mardi", "sonne"), ("ÇA *SONNE*…", "sonne", "toujours"), ("TOUJOURS *PERSONNE* !", "toujours", "")]),
  Plan("Pièce à conviction : douze messages. Douze fois « vu ». Zéro réponse !", dits: [("*12* MESSAGES", "messages", "fois"), ("12 FOIS *« VU »*", "fois", "zero"), ("*ZÉRO* RÉPONSE !", "zero", "")]),
  Plan("Accusé, qu'avez-vous à dire ? … Rien ? Évidemment !", mini: 5.0, dits: [("QU'AVEZ-VOUS À *DIRE* ?", "avez", "rien"), ("*RIEN* ?", "rien", "evidemment"), ("*ÉVIDEMMENT* !", "evidemment", "")]),
  Plan("Mais attendez ! La défense a un témoin. Faites entrer… le site !", mini: 5.6, dits: [("*ATTENDEZ* !", "attendez", "defense"), ("LA DÉFENSE A UN *TÉMOIN*", "defense", "faites"), ("FAITES ENTRER… *LE SITE* !", "faites", "")]),
  Plan("Lui, il est là même à minuit. Il montre tes produits, tes horaires, ton adresse. Même quand tu dors !", dits: [("LÀ MÊME À *MINUIT*", "minuit", "montre"), ("IL *MONTRE* TOUT", "montre", "dors"), ("MÊME QUAND TU *DORS* !", "dors", "")]),
  Plan("Le verdict est tombé : ton numéro a droit à de l'aide !", mini: 4.4, dits: [("LE *VERDICT* !", "verdict", "numero"), ("IL A DROIT À DE L'*AIDE* !", "numero", "")]),
  Plan("On te crée un site qui accueille tes clients, jour et nuit. " + appelAime, dits: [("TES CLIENTS *ACCUEILLIS*", "accueille", "jour"), ("*JOUR* ET *NUIT*", "jour", "video"), ("LA VIDÉO T'A *PLU* ?", "video", "abonne"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("L'accusé n'a rien entendu… il est sur silencieux ! [rire]", mini: 6.0, dits: [("IL EST SUR *SILENCIEUX* !", "silencieux", "")], haut: true, taille: 98)
], monde: monde28)
