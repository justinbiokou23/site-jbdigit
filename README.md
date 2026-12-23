# JBDigit — site officiel

Site statique (HTML + Tailwind CSS v4 + JavaScript léger, sans framework). Le dossier `dist/` contient le site final, prêt à être mis en ligne sur n'importe quel hébergement (cPanel, Netlify, Vercel, GitHub Pages…).

## 1. Personnaliser les coordonnées

Ouvrez **`config.json`** et remplacez au minimum :

| Clé | Rôle |
|---|---|
| `whatsapp` | Numéro au format international **sans +** (ex. `22901XXXXXXXX`) : utilisé par tous les boutons WhatsApp |
| `phone_display` / `phone_e164` | Numéro affiché / numéro au format `+229…` (données structurées) |
| `email` | Adresse de contact |
| `url` | Adresse du site (canonical, sitemap, Open Graph). Aujourd'hui `https://jbdigit.pages.dev` ; s'il contient un sous-dossier, il est ajouté automatiquement aux liens. Avec un vrai domaine, mettez `https://www.votredomaine.com` |
| `street`, `hours`, réseaux sociaux | Optionnels |
| `ga_id` | Identifiant Google Analytics (`G-XXXX`) : le bandeau cookies n'apparaît que s'il est renseigné |

Complétez aussi les informations légales (RCCM, IFU, hébergeur) dans `src/pages/mentions-legales.html`.

## 2. Générer le site

L'outil Tailwind (`tools/tailwindcss`, 80 Mo) n'est pas dans le dépôt Git. Sur un nouvel ordinateur (Mac Apple Silicon),
téléchargez-le une fois :

```bash
curl -L -o tools/tailwindcss https://github.com/tailwindlabs/tailwindcss/releases/download/v4.3.5/tailwindcss-macos-arm64 && chmod +x tools/tailwindcss
```

Puis :

```bash
perl build.pl
```

Assemble les pages, génère `sitemap.xml`, `robots.txt` et le CSS Tailwind minifié dans `dist/`.

## 3. Prévisualiser en local

```bash
perl tools/serve.pl
```

Puis ouvrez http://localhost:4321 (redirige vers le sous-dossier du site s'il y en a un)

## 4. Mettre en ligne

- **Cloudflare Pages** (site principal, sans badge) : https://jbdigit.pages.dev/. Relié au dépôt GitHub : chaque `git push` sur `main` publie le dossier `dist/` (projet « jbdigit », aucune commande de build, dossier de sortie `dist`). En-têtes dans `src/static/_headers`.
- **GitHub Pages** (copie) : https://justinbiokou23.github.io/site-jbdigit/. Construite à part, avec les liens dans le sous-dossier `/site-jbdigit` et la canonical vers l'adresse de `config.json` :

```bash
sh tools/publier-github-pages.sh
```

- **Plus tard (Hostinger + domaine)** : mettre le domaine dans `url` de `config.json`, relancer `perl build.pl` et envoyer le contenu de `dist/` dans `public_html`.

Variables de `build.pl` : `JBDIGIT_DIST` (dossier de sortie, `dist` par défaut) et `JBDIGIT_BASE_PATH` (sous-dossier des liens, déduit de `url` par défaut).

## Structure

```
config.json            coordonnées de l'agence
build.pl               assemblage du site -> dist/
src/layout.html        gabarit commun (<head>, SEO, schéma de l'agence)
src/partials/          blocs réutilisés (header, footer, tarifs, méthode, portfolio, formulaire…)
src/pages/             une page = un fichier (front matter : title, description, path…)
src/styles/app.css     thème Tailwind + animations
src/assets/js/main.js  animations et interactions
src/assets/img/        visuels (maquettes SVG, favicon, image de partage)
tools/mockups.pl       régénère les maquettes SVG
tools/tailwindcss      CLI Tailwind autonome (non mis en ligne)
```

## Pages

| URL | Mot-clé principal |
|---|---|
| `/` | agence digitale Bénin |
| `/creation-site-vitrine-benin/` | création site vitrine Bénin / Cotonou |
| `/creation-site-ecommerce-benin/` | création site e-commerce Bénin, Mobile Money |
| `/referencement-seo-benin/` | référencement naturel / agence SEO Cotonou |
| `/realisations/` | portfolio |
| `/contact/` | devis site web Bénin |

## Vidéos publicitaires (Reels, TikTok, Stories)

Vidéos verticales MP4 1080 × 1920, 30 i/s, avec **voix off** (voix française « Thomas » du Mac), **musique originale**
et **effets sonores** calés sur les animations. Tout est généré sur le Mac : aucun droit d'auteur à gérer.
Le serveur local doit tourner (`perl tools/serve.pl`) : les écrans des vidéos affichent le vrai site.

```bash
perl tools/video/video.pl                       # rend toutes les vidéos dans exports/videos/
perl tools/video/video.pl 2-boutique-en-ligne   # rend une seule vidéo (environ 8 min)
perl tools/video/video.pl 2-boutique-en-ligne --son   # refait seulement le son, si textes et voix n'ont pas changé
JBDIGIT_VOIX="Jacques" perl tools/video/video.pl   # autre voix (liste : say -v '?' | grep fr_)
perl tools/video/video.pl 1-site-vitrine --frame 3 12.5   # images de contrôle, sans rendre la vidéo
```

**Créer une nouvelle vidéo** : copier un fichier de `tools/video/videos/`, le renommer (ex. `5-promo-noel.pl`)
et modifier les textes. Chaque scène s'écrit `[type => durée en secondes, { paramètres }]` ;
dans les textes, `*mot*` ou `*plusieurs mots*` passe en bleu.

- **Voix off** : ajouter `voice => 'phrase lue'` dans les paramètres d'une scène. La scène s'allonge toute seule si la phrase est plus
  longue que sa durée. Écrire les mots normalement (WhatsApp, JBDigit…) : leur prononciation est corrigée par la liste `@SAY_AS`
  de `tools/video/video.pl`, où l'on peut ajouter d'autres mots mal lus. Le numéro s'écrit en chiffres (01 97 30 79 77) : il est lu en toutes lettres.
- **Ta propre voix** : enregistre chaque phrase de `voix-off/<vidéo>/texte-a-lire.txt` (app Dictaphone du Mac ou de l'iPhone),
  nomme les fichiers `01.m4a`, `02.m4a`… et dépose-les dans ce même dossier, puis relance la vidéo. Les blancs sont coupés et le
  volume ajusté automatiquement ; une phrase sans fichier garde la voix du Mac. `perl tools/video/video.pl --textes` recrée les fiches.
  Plus simple : **un seul enregistrement** avec ~2 s de pause entre les phrases, débruité puis découpé automatiquement :

  ```bash
  afconvert -f WAVE -d LEI16@44100 -c 1 ~/Downloads/Boutique.m4a /tmp/brut.wav
  swift tools/video/debruit.swift /tmp/brut.wav /tmp/propre.wav        # réduit le souffle / bruit de fond (3e argument : force, 1 par défaut)
  perl tools/video/decoupe.pl /tmp/propre.wav 7 voix-off/2-boutique-en-ligne   # 7 = nombre de phrases
  ```

  Les enregistrements restent sur le Mac : ils sont exclus du dépôt Git (public).
- **Voix naturelles du Mac** (voix Siri, plus humaines que « say ») : `JBDIGIT_VOIX=naturelle-1` (homme, grave), `naturelle-2`
  ou `naturelle-3` (neurale, la plus récente) ; débit avec `JBDIGIT_DEBIT=0.5`. Lues par `tools/video/tts.swift`.
- **Musique** : `music => 'vitrine'` (pop électro), `'boutique'` ou `'afro'` (amapiano), `'seo'` ou `'pulse'` (électro tech),
  `'agence'` ou `'sunny'` (pop énergique).
  Les effets sonores (clavier, bulles WhatsApp, paiement, whoosh…) sont ajoutés automatiquement selon le type de scène.
- **Design « pro »** (vidéos 5 à 10) : ajouter `design => 'pro'` au scénario. On obtient une caméra qui dérive en 3D, des
  transitions variées avec reflet lumineux, du grain, des **sous-titres** en option (`soustitres => 1` au scénario :
  les mots s'allument au rythme de la voix ; texte de `voice`, ou `caption`) et, par scène, une étiquette en haut : `tag => 'ERREUR 1/5'` (rouge, ou bleue avec
  `tagc => 'blue'`). Styles dans `tools/video/pro.css`. Scènes en plus : `hook` (mot géant en écho), `browser` (page 404
  ou capture de site en 3D), `photo` (photo floue tamponnée), `post` (page de réseau social abandonnée ou supprimée), `waclick`
  (bouton « Commander sur WhatsApp » touché), `notifs` (écran verrouillé), `stories` (statut qui expire), `share` (un lien
  partagé partout), `versus`, `counters` (chiffres qui tombent à zéro), `badge`, `funnel`, `stamp` (FAUX !), `map` (carte
  avec restaurants), `reviews` (avis), `launch` (mise en ligne) et `outro` (blague de fin + marque). Exemples : `videos/5-*.pl` à `10-*.pl`.
- **Jeu de voix** (voix du Mac retravaillée par `tools/video/voixfx.swift`) : `ton => 'sourire'` sur une scène pour toute la
  phrase, et des repères dans le texte pour changer en cours de phrase :
  `voice => "Et change ton mot de passe. [bas] Sérieusement. [rire]"`. Tons : `normal`, `sourire` (plus haut, plus clair),
  `energie`, `fort` (plus de volume), `bas` (confidence, volume baissé), `grave` (sérieux), `lent`, `doute`. Repères en plus :
  `[rire]`, `[petitrire]`, `[pause]`. Les repères n'apparaissent pas dans `texte-a-lire.txt`.

| Type de scène | Ce qu'elle montre | Paramètres |
|---|---|---|
| `search` | recherche Google sur téléphone + accroche | `query`, `alert`, `text` |
| `text` | une phrase plein écran | `text`, `size`, `top`, `sub` |
| `checklist` | liste à cocher (ou à barrer avec `cross => 1`) | `title`, `items` |
| `sketch` | croquis qui devient un vrai site | `image`, `l1`, `l2` |
| `carousel` | exemples de sites qui défilent | `images`, `texts` |
| `devices` | le site JBDigit sur ordinateur + téléphone, mots qui tournent | `text`, `words` |
| `services` | cartes de services | `title`, `items` (`[icône, titre, détail]`) |
| `steps` | étapes numérotées | `title`, `items` |
| `stat` | prix ou chiffre mis en avant | `pre`, `big`, `post` |
| `chat` | conversation WhatsApp | `msgs` (`['in', …]` client, `['out', …]` JBDigit), `text`, `gap` |
| `checkout` | commande + paiement Mobile Money sur mobile | `text` |
| `ranking` | une entreprise qui grimpe dans Google | `query`, `name`, `text` |
| `growth` | courbe de croissance | `text`, `labels` |
| `cta` | logo, appel à l'action, numéro WhatsApp | `l1`, `l2`, `sub` |

Images disponibles pour `sketch` et `carousel` : `src/assets/img/exemples/exemple-*.jpg`.
Le numéro WhatsApp et le logo viennent de `config.json` et du site.

### Vidéos 3D (11 à 20)

Les vidéos 11 à 20 sont en vraie 3D (SceneKit, le moteur 3D du Mac) : rien à installer, pas besoin du serveur local.

```bash
perl tools/video3d/video3d.pl compile        # une fois, ou après une modification
perl tools/video3d/video3d.pl voix 11 12     # voix du Mac, puis intonation, chaleur, souffle et rire (voix.swift)
perl tools/video3d/video3d.pl rendu 11 12    # vidéos dans exports/videos/, couvertures dans exports/couvertures/
tools/video3d/build/studio 11 planche /tmp/planche.jpg   # planche de contrôle, sans rendre la vidéo
```

- Un scénario = un fichier `tools/video3d/studio/F11.swift` … `F20.swift` (phrases, ton de la voix, titres, objets 3D), à ajouter dans `Liste.swift`.
- Tons de voix : `normal`, `sourire`, `energie`, `grave`, `bas`, `doute`, `lent` ; `[rire]` à la fin d'une phrase ajoute un rire.
- La couverture est aussi la toute première image de la vidéo : TikTok et Instagram ne montrent jamais une image vide.

## Photos publicitaires (`tools/affiches/`)

30 visuels 4:5 dans `exports/photos/`, légendes dans `exports/legendes-photos.md`. Les images sont des mises en scène 3D calculées sur le Mac (lancer de rayons), pas des photos prises à l'appareil.

```bash
cd tools/affiches && mkdir -p build/produits build/hd
swiftc -O studio/*.swift -o build/studio                # le studio photo
cd build && ./studio 101,102,103,104,105 600 64 produits # produits des écrans (puis renommer parfum, vase, tasse, bougie, bol)
python3 ../ecrans.py                                     # écrans, cartes, affiches posés dans les scènes
./studio 1,2,3 1620 110 hd                               # photos : numéros, largeur, qualité, dossier
python3 ../compose.py hd ../../../exports/photos 2 1 2 3 # phrase et signature
```

- Scènes (objets, lumière, cadrage) : `studio/Scenes.swift` ; phrases : `compose.py`.
