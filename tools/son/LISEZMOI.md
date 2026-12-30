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

`choix.py` fait l'étape 3 de la méthode : chaque candidat est noté par Earshot (ressemblance avec le son voulu, réalisme) et le meilleur est retenu, avec une préférence pour la licence CC0.

## Sources de la vidéo 22

| Son | Origine | Licence |
|---|---|---|
| Les zems démarrent | « Motorcycle Start Engine », spenceomatic, via Openverse (cdn freesound 119774) | CC0 |
| Le deuxième zem file, puis repart | « Motorcycle2 », bsumusictech (freesound 83486) | CC0 |
| La caisse | « Cash register », MaoDin204 (freesound 721774) | CC0 |
| Le klaxon du camion | « Truck Horn », danlucaz (freesound.org/people/danlucaz/sounds/513741) | CC0 |
| Surprise, toucher, souffle, boutons | générés avec Earshot (`cork/bottle`, `tap/tone`, `whoosh/heavy`, `pop/bubble`, `whoosh/fast`) | libres, usage commercial compris |

## Sources de la vidéo 23

| Son | Origine | Licence |
|---|---|---|
| La porte de la machine | « washmachine close », samplecat, via Openverse (id 439d902d) | CC0 |
| La boule de papier | « Paper Crumpled 001 », razrox, via Openverse (id 13c3b941) | CC0 |
| L'eau sur le site | « water splashing », ssierra1202, via Openverse (id 46712ee7) | CC0 |
| Tambour, poche, bulles, pièces, presse, toucher, étincelles, boutons | générés avec Earshot (`washing_machine/spin`, `cloth/rustle`, `bubble/rise`, `coins/floor`, `heavy_drop/floor`, `tap/tone`, `sparkle/burst`…) | libres, usage commercial compris |

## Sources de la vidéo 24

| Son | Origine | Licence |
|---|---|---|
| La glace se détache | « Ice Crack 6 », ecfike, via Openverse (freesound.org/people/ecfike/sounds/177216) | CC0 |
| Plongeon, la page coule, saut du plongeur | « water splashing », ssierra1202, via Openverse (id 46712ee7) | CC0 |
| Fond de l'eau, chronomètre, cadenas, résultat trouvé, dents, bouton, boutons de fin | générés avec Earshot (`underwater/deep`, `clock/ticktock`, `lock/key`, `success/rise`, `teeth/chatter`, `pop/bubble`, `cork/bottle`, `whoosh/fast`) | libres, usage commercial compris |

## Sources de la vidéo 25

| Son | Origine | Licence |
|---|---|---|
| La porte de la boutique | « Door Bell Old Store », dbache, via Openverse (id 133cc135) | CC0 |
| Pas, mauvaises réponses, choc, toucher, murs qui bougent, murs cassés, site, ligne droite, boutons de fin | générés avec Earshot (`step/tile`, `buzzer/deny`, `error/knock`, `punch/body`, `tap/tone`, `garage_door/open`, `explosion/near`, `success/rise`, `shine/sweep`…) | libres, usage commercial compris |

## Sources de la vidéo 26

Openverse n'a rien donné d'utilisable pour « coin insert » ni « arcade win » : tous les sons viennent d'Earshot.

| Son | Origine | Licence |
|---|---|---|
| Jeton, moteur de la pince, gain, perdu, toucher, remontée, réussite, boutons de fin | générés avec Earshot (`coin/cup`, `drill/electric`, `purchase/chime`, `lose/descend`, `tap/tone`, `whoosh/airy`, `success/rise`, `pop/bubble`…) | libres, usage commercial compris |

## Sources de la vidéo 27

| Son | Origine | Licence |
|---|---|---|
| Crayon, sauce, pages, porte, vent, arrêt net, rangement, toucher, caisse, boutons de fin | générés avec Earshot (`pencil/write`, `water/plop`, `page/turn`, `door/creak`, `wind/window`, `record/scratch`, `swoosh/in`, `tap/tone`, `cash_register/open`, `pop/bubble`…) | libres, usage commercial compris |

## Sources de la vidéo 28

| Son | Origine | Licence |
|---|---|---|
| Marteau du juge, sonnerie, tampon, portes, applaudissements, ronflement, boutons de fin | générés avec Earshot (`gavel/strike`, `phone/ring`, `stamp/press`, `door/creak`, `applause/audience`, `snore/person`, `pop/bubble`…) | libres, usage commercial compris |

## Sources de la vidéo 29

| Son | Origine | Licence |
|---|---|---|
| Le miaulement | « Cat meow », philsapphire, via Openverse (id d1f3fc1f) | CC0 |
| Briques, marteau, blocs, aspiration, photo, téléphone, ronronnement, boutons de fin | générés avec Earshot (`step/stone`, `hammer/nail`, `drop/sack`, `impact/suck`, `camera/shutter`, `phone/ring`, `cat/purr`, `pop/bubble`…) | libres, usage commercial compris |

## Sources de la vidéo 30

| Son | Origine | Licence |
|---|---|---|
| La cloche de l'école | « School Bell », civvy, via Openverse (id c4fd6328) | CC0 |
| Lit, craie, croix, site, éponge, rires, magie, boutons de fin | générés avec Earshot (`jump/spring`, `pencil/write`, `error/knock`, `success/rise`, `cloth/rustle`, `laugh/crowd`, `magic/cast`, `pop/bubble`…) | libres, usage commercial compris |
