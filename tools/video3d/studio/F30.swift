import SceneKit
import AppKit
// 30 · La rentrée : le soir, un parent cherche une école ; le tableau reste vide, puis la craie redessine tout. Décor dans Monde30.swift.
let film30 = Film(nom: "30-la-rentree", musique: "sunny", amb: Ambiance(haut: 0x0b1540, bas: 0x24326e, halo: 0xffe9b0, cle: 0xdfe8ff, contre: 0x7ea2ff, accent: 0xffdc4a, accent2: 0xfff2b0), couverture: ["TON ÉCOLE", "*INTROUVABLE ?*"], accroche: "Ton école introuvable ?", plans: [
  Plan("Vingt heures. Les enfants dorment. Enfin… presque.", mini: 4.8, dits: [("*20 HEURES*", "vingt", "enfants"), ("LES ENFANTS *DORMENT*…", "enfants", "enfin"), ("ENFIN… *PRESQUE*", "enfin", "")]),
  Plan("Sur le canapé, un parent cherche une école.", mini: 3.4, dits: [("UN PARENT *CHERCHE*", "parent", "ecole"), ("UNE *ÉCOLE*", "ecole", "")]),
  Plan("Il veut voir les classes, la cour, les activités, les dates d'inscription.", dits: [("LES *CLASSES*", "classes", "cour"), ("LA *COUR*", "cour", "activites"), ("LES *ACTIVITÉS*", "activites", "dates"), ("LES *INSCRIPTIONS*", "dates", "")]),
  Plan("Il tape le nom de ton école… et le tableau reste vide.", mini: 4.4, dits: [("LE NOM DE *TON ÉCOLE*…", "nom", "tableau"), ("LE TABLEAU RESTE *VIDE*", "tableau", "")]),
  Plan("Aucune photo. Aucune date. Et le bureau n'ouvre que lundi !", dits: [("AUCUNE *PHOTO*", "photo", "aucune#2"), ("AUCUNE *DATE*", "aucune#2", "bureau"), ("OUVERT… *LUNDI* !", "bureau", "")]),
  Plan("Alors il regarde l'école d'à côté. Elle, elle a un site.", mini: 4.4, dits: [("L'ÉCOLE D'*À CÔTÉ*", "ecole", "elle"), ("ELLE, ELLE A UN *SITE*", "elle", "")]),
  Plan("Allez ! On prend la craie, et on recommence !", mini: 4.6, dits: [("ON PREND LA *CRAIE*", "allez", "recommence"), ("ET ON *RECOMMENCE* !", "recommence", "")]),
  Plan("Une classe. Une cour. Des enfants qui rient. Tout prend vie !", mini: 6.2, dits: [("UNE *CLASSE*", "classe", "cour"), ("UNE *COUR*", "cour", "enfants"), ("DES ENFANTS QUI *RIENT*", "enfants", "tout"), ("TOUT PREND *VIE* !", "tout", "")]),
  Plan("On crée le site de ton école : les photos, les inscriptions, le calendrier, le contact.", mini: 6.0, dits: [("LE SITE DE *TON ÉCOLE*", "site", "photos"), ("*TOUT* EST LÀ", "photos", "")]),
  Plan("Et les parents te découvrent le soir, depuis leur canapé ! " + appelAime, mini: 7.8, dits: [("ILS TE *DÉCOUVRENT*", "decouvrent", "soir"), ("DEPUIS LEUR *CANAPÉ* !", "soir", "video"), ("LA VIDÉO T'A *PLU* ?", "video", "abonne"), ("*ABONNE-TOI*, AIME, PARTAGE", "abonne", "")], haut: true, taille: 98),
  Plan("Oh ! La cloche a sonné… même pour nous ! [rire]", mini: 6.0, dits: [("LA *CLOCHE* A SONNÉ !", "cloche", "")], haut: true, taille: 98)
], monde: monde30)
