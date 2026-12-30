import SceneKit
import AppKit
// 29 · Tu construis des maisons. Et la tienne ? Décor dans Monde29.swift.
let film29 = Film(nom: "29-ta-maison", musique: "afro", amb: Ambiance(haut: 0x4fb4e8, bas: 0xffe3b8, halo: 0xfff4d6, cle: 0xfff0d2, contre: 0xa9d8ff, accent: 0xffd21f, accent2: 0xfff0a0), couverture: ["ET TA MAISON", "*À TOI ?*"], accroche: "Et ta maison à toi ?", plans: [
  Plan("Toi, tu construis des maisons. Regarde ça !", mini: 3.8, dits: [("TU *CONSTRUIS*", "construis", "regarde"), ("REGARDE *ÇA* !", "regarde", "")]),
  Plan("Une brique. Deux briques. Un mur. Un toit. Et voilà, c'est magnifique !", dits: [("*UNE* BRIQUE", "une", "deux"), ("*DEUX* BRIQUES", "deux", "mur"), ("UN *MUR*", "mur", "toit"), ("UN *TOIT*", "toit", "voila"), ("*MAGNIFIQUE* !", "voila", "")]),
  Plan("Maçon, menuisier, carreleur, architecte : tes mains font des merveilles.", dits: [("*MAÇON*", "macon", "menuisier"), ("*MENUISIER*", "menuisier", "carreleur"), ("*CARRELEUR*", "carreleur", "architecte"), ("*ARCHITECTE*", "architecte", "mains"), ("DES *MERVEILLES* !", "mains", "")]),
  Plan("Et tes plus beaux chantiers, ils sont où ? Dans ton téléphone !", dits: [("TES PLUS BEAUX *CHANTIERS* ?", "beaux", "dans"), ("DANS TON *TÉLÉPHONE* !", "dans", "")]),
  Plan("Entre une capture d'écran… et la photo du chat.", mini: 3.8, dits: [("UNE *CAPTURE D'ÉCRAN*…", "capture", "photo"), ("ET LA PHOTO DU *CHAT*", "photo", "")]),
  Plan("Ton prochain client, lui, veut voir ton travail avant de t'appeler.", dits: [("TON PROCHAIN *CLIENT*", "client", "voir"), ("VEUT *VOIR* TON TRAVAIL", "voir", "")]),
  Plan("Il cherche. Il ne trouve rien. Il appelle quelqu'un d'autre !", mini: 4.8, dits: [("IL *CHERCHE*", "cherche", "trouve"), ("IL NE TROUVE *RIEN*", "trouve", "appelle"), ("IL APPELLE *UN AUTRE* !", "appelle", "")]),
  Plan("Tu construis pour tout le monde. Et ta maison à toi, sur Internet ?", mini: 4.8, dits: [("POUR *TOUT LE MONDE*", "tout", "maison"), ("ET TA MAISON *À TOI* ?", "maison", "")]),
  Plan("On te la construit ! Tes chantiers en photos, tes services, ton numéro, bien en vue.", dits: [("ON TE LA *CONSTRUIT* !", "construit", "chantiers"), ("TES *CHANTIERS*", "chantiers", "services"), ("TES *SERVICES*", "services", "numero"), ("TON *NUMÉRO*", "numero", "")]),
  Plan("Tes clients entrent, ils regardent, et ils t'appellent ! " + appelAime, mini: 7.8, dits: [("ILS *ENTRENT*", "entrent", "regardent"), ("ILS *REGARDENT*", "regardent", "appellent"), ("ILS T'*APPELLENT* !", "appellent", "video"), ("LA VIDÉO T'A *PLU* ?", "video", "abonne"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("Par contre, trop tard… le chat a déjà choisi sa chambre ! [rire]", mini: 6.2, dits: [("TROP *TARD*…", "tard", "chat"), ("LE *CHAT* A CHOISI !", "chat", "")], haut: true, taille: 98)
], monde: monde29)
