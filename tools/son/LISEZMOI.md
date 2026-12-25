# Effets sonores des vidéos

Outils installés hors du projet dans `~/.local/share/jbdigit-son/` (Python 3.12 et Earshot 1.0.0). Les sons eux-mêmes restent dans `tools/son/build/`, hors de git.

- `oreille.py` : la commande `earshot`, sans ffmpeg (fichiers WAV seulement).
- `plans/NN-….json` : quel son, à quel repère de l'image, à quel volume. Les repères viennent du studio 3D (`studio NN son`).
- `mixe.py` : pose les effets sur la bande voix + musique. Les effets baissent quand la voix parle.
- `verif.py` : sonie, crête, écart entre la voix et les effets.

`perl tools/video3d/video3d.pl son 21` refait toute la piste et l'assemble avec l'image.

## La voix (depuis la vidéo 21)

`voix.py` fait dire les phrases à la voix de JBDigit, recréée sur le Mac avec Qwen3-TTS (Apache 2.0, dans `~/.local/share/jbdigit-voix/`).
Les enregistrements modèles, les prises et la voix produite restent sur le Mac et ne vont jamais sur GitHub.
`mots.swift` transcrit chaque prise sur place, pour garder celle où tous les mots sont compris.

`perl tools/video3d/video3d.pl voix 21` génère toutes les phrases d'une vidéo.

## Sources de la vidéo 21

| Son | Origine | Licence |
|---|---|---|
| Dominos | « Dominos OWI », miekyj, via Openverse (freesound.org/people/miekyj/sounds/326470) | CC0 |
| Dernier domino à plat | « Light Thud 1 », sgrowe (freesound.org/people/sgrowe/sounds/342533) | CC0 |
| Le site se pose | « Wood Thud Underfoot », spookymodem (freesound.org/people/spookymodem/sounds/202106) | CC0 |
| Le site bascule | « Medium Thud 1 », sgrowe (freesound.org/people/sgrowe/sounds/342535) | CC0 |
| Souffle, clochette, boutons S'abonner, J'aime et Partager | générés avec Earshot (`whoosh/deep`, `bell/shop`, `cork/bottle`, `pop/bubble`, `whoosh/fast`) | libres, usage commercial compris |
