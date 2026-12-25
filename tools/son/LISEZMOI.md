# Effets sonores des vidéos

Outils installés hors du projet dans `~/.local/share/jbdigit-son/` (Python 3.12 et Earshot 1.0.0). Les sons eux-mêmes restent dans `tools/son/build/`, hors de git.

- `oreille.py` : la commande `earshot`, sans ffmpeg (fichiers WAV seulement).
- `plans/NN-….json` : quel son, à quel repère de l'image, à quel volume. Les repères viennent du studio 3D (`studio NN son`).
- `mixe.py` : pose les effets sur la bande voix + musique. Les effets baissent quand la voix parle.
- `verif.py` : sonie, crête, écart entre la voix et les effets.

`perl tools/video3d/video3d.pl son 21` refait toute la piste et l'assemble avec l'image.

## Sources de la vidéo 21

| Son | Origine | Licence |
|---|---|---|
| Dominos | « Dominos OWI », miekyj, via Openverse (freesound.org/people/miekyj/sounds/326470) | CC0 |
| Dernier domino à plat | « Light Thud 1 », sgrowe (freesound.org/people/sgrowe/sounds/342533) | CC0 |
| Le site se pose | « Wood Thud Underfoot », spookymodem (freesound.org/people/spookymodem/sounds/202106) | CC0 |
| Le site bascule | « Medium Thud 1 », sgrowe (freesound.org/people/sgrowe/sounds/342535) | CC0 |
| Souffle, clochette, pop | générés avec Earshot (`whoosh/deep`, `bell/shop`, `cork/bottle`) | libres, usage commercial compris |
