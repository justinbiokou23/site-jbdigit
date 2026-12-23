#!/usr/bin/env python3
# Pose la phrase et la signature sur chaque photo.   python3 compose.py <dossier photos> <dossier sortie> <dpr> [n…]
import sys, pathlib, subprocess, concurrent.futures as cf
from ecrans import shot, LOGO
N, B = '#13224a', '#faf7f0'
# n : (nom, phrase, couleur, taille)
P = {
 1:('boutique-en-poche','Ta boutique,<br>ouverte dans<br>toutes les poches.',N,84), 2:('ferme','Ta boutique ferme.<br>Ton site, jamais.',N,84), 3:('carte-de-visite','Une carte se perd.<br>Un site se retrouve.',N,84),
 4:('la-cle','Sur les réseaux,<br>tu es locataire.<br>Sur ton site, tu es chez toi.',N,70), 5:('la-chaise-vide','Ton client est passé.<br>Il n’a trouvé<br>personne.',N,84), 6:('pause-cafe','Prends ton café.<br>On s’occupe<br>de ton site.',N,84),
 7:('la-loupe','On te cherche.<br>Est-ce qu’on<br>te trouve ?',N,84), 8:('les-prospectus','Un flyer finit par terre.<br>Un site reste en ligne.',N,76), 9:('trois-heures','3 h du matin.<br>Quelqu’un regarde<br>tes produits.',B,84),
 10:('avion-en-papier','Ton message mérite<br>d’aller plus loin<br>que ta rue.',N,84), 11:('a-deux-rues','À deux rues d’ici,<br>quelqu’un<br>te cherche.',N,84), 12:('la-reception','Un hôtel sans site,<br>c’est une réception<br>sans personne.',B,84),
 13:('le-parfum','Un parfum ne se sent<br>pas en ligne.<br>Il se désire.',N,80), 14:('les-colis','Expose.<br>Vends.<br>Expédie.',N,96), 15:('assiette-vide','Un restaurant introuvable<br>en ligne, c’est une<br>assiette vide.',N,74),
 16:('la-commande','Elle a choisi.<br>Elle a commandé.<br>Tu dormais.',N,84), 17:('salon-de-coiffure','Tes mains coiffent.<br>Ton site prend<br>les rendez-vous.',N,78), 18:('la-villa','Une villa se visite<br>d’abord sur<br>un téléphone.',N,84),
 19:('les-ecoles','Les parents comparent<br>les écoles en ligne.<br>Montre la tienne.',N,78), 20:('la-confiance','La confiance commence<br>avant le premier<br>rendez-vous.',B,78), 21:('les-marches','Être sur Google,<br>c’est bien.<br>Être trouvé, c’est mieux.',N,78),
 22:('le-seul','Dix concurrents.<br>Un seul qu’on remarque.',N,78), 23:('tous-les-ecrans','Un seul site.<br>Parfait sur tous<br>les écrans.',N,84), 24:('le-sablier','Ton site charge encore ?<br>Ton client est<br>déjà parti.',N,78),
 25:('la-methode','D’abord, on écoute.<br>Ensuite, on dessine.',N,84), 26:('vers-whatsapp','De ton site<br>à WhatsApp,<br>en un clic.',N,84), 27:('laffiche','',N,0),
 28:('les-services','Trois façons<br>de te faire grandir<br>en ligne.',N,84), 29:('contact','Une idée de site ?<br>Écris-nous.',N,84), 30:('jbdigit','Parlons<br>de ton projet.',N,84)}
def une(n, src, dst, dpr):
    nom, t, c, s = P[n]; f = (pathlib.Path(src)/f'{n:02d}.jpg').resolve(); o = pathlib.Path(dst)/f'{n:02d}-{nom}.png'
    html = f'''<div style="position:relative;width:1080px;height:1350px;color:{c}"><img src="{f.as_uri()}" decoding="sync" style="position:absolute;inset:0;width:1080px;height:1350px;display:block">
<div style="position:absolute;left:76px;right:76px;top:66px;display:flex;align-items:center;font-size:25px;font-weight:600;letter-spacing:-.015em"><img src="{LOGO}" style="width:44px;height:44px;margin-right:14px"><b style="font-weight:800;font-size:29px;letter-spacing:-.04em">JBDigit</b><span style="margin-left:14px;opacity:.72">Création de sites web</span><span style="margin-left:auto">WhatsApp 01 97 30 79 77</span></div>
<div style="position:absolute;left:73px;top:158px;font-weight:700;font-size:{s}px;line-height:1.09;letter-spacing:-.045em;white-space:nowrap">{t}</div></div>'''
    shot(html, str(o), 1080, 1350, dpr); j = o.with_suffix('.jpg'); subprocess.run(['sips','-s','format','jpeg','-s','formatOptions','93',str(o),'--out',str(j)],stdout=subprocess.DEVNULL,check=True); o.unlink()
if __name__ == '__main__':
    src, dst, dpr = sys.argv[1], pathlib.Path(sys.argv[2]).resolve(), float(sys.argv[3]); dst.mkdir(parents=True, exist_ok=True); L = [int(x) for x in sys.argv[4:]] or list(P)
    with cf.ThreadPoolExecutor(4) as x: list(x.map(lambda n: une(n, src, dst, dpr), L))
    print(len(L), 'visuels')
