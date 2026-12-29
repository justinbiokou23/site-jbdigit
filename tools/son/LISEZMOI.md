# Effets sonores des vidéos

Outils installés hors du projet dans `~/.local/share/jbdigit-son/` (Python 3.12 et Earshot 1.0.0). Les sons eux-mêmes restent dans `tools/son/build/`, hors de git.

- `oreille.py` : la commande `earshot`, sans ffmpeg (fichiers WAV seulement).
- `plans/NN-….json` : quel son, à quel repère de l'image, à quel volume. Les repères viennent du studio 3D (`studio NN son`).
- `mixe.py` : pose les effets sur la bande voix + musique. Les effets baissent quand la voix parle.
- `verif.py` : sonie, crête, écart entre la voix et les effets.

`perl tools/video3d/video3d.pl son 21` refait toute la piste et l'assemble avec l'image.

## La voix (depuis la vidéo 21)

`voicebox.py` fait dire les phrases par Voicebox (voicebox.sh, logiciel libre, licence MIT), avec le profil « Ma voix » créé à partir d'un enregistrement de JBDigit. Voicebox doit être ouvert.
Aucune retouche de hauteur, de débit ou d'intonation : on coupe les silences des bords et on règle le volume, c'est tout.
Chaque phrase est dite trois fois ; `mots.swift` transcrit chaque prise sur place, et on garde la plus vivante parmi celles où tous les mots sont compris.
Les enregistrements, les prises et la voix produite restent sur le Mac et ne vont jamais sur GitHub.
`voix.py` est l'ancienne méthode ; il n'en reste d'utile que les mesures (hauteur, justesse des mots).

`perl tools/video3d/video3d.pl voix 21` génère toutes les phrases d'une vidéo.

## Sources de la vidéo 21

| Son | Origine | Licence |
|---|---|---|
| Dominos | « Dominos OWI », miekyj, via Openverse (freesound.org/people/miekyj/sounds/326470) | CC0 |
| Dernier domino à plat | « Light Thud 1 », sgrowe (freesound.org/people/sgrowe/sounds/342533) | CC0 |
| Le site se pose | « Wood Thud Underfoot », spookymodem (freesound.org/people/spookymodem/sounds/202106) | CC0 |
| Le site bascule | « Medium Thud 1 », sgrowe (freesound.org/people/sgrowe/sounds/342535) | CC0 |
| Souffle, clochette, boutons S'abonner, J'aime et Partager | générés avec Earshot (`whoosh/deep`, `bell/shop`, `cork/bottle`, `pop/bubble`, `whoosh/fast`) | libres, usage commercial compris |
