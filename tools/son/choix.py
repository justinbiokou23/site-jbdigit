"""Étape 3 de la méthode de son : tous les candidats d'un moment passent par Earshot, le meilleur est retenu.
   python choix.py NUMERO openverse.json moments.json
openverse.json : { terme cherché : [résultats de l'API Openverse] }      moments.json : { moment : {dit, ov: [termes], gen: [sons Earshot], long} }
Sortie dans build/NUMERO : les sons, et choix.json (candidat retenu, origine, licence, page). Licences acceptées : CC0 et BY seulement, avec une préférence pour CC0 (aucun nom à citer)."""
import sys, os, re, json, subprocess, numpy as np, soundfile as sf
from oreille import api
ici = os.path.dirname(os.path.abspath(__file__)); D = f'{ici}/build/{sys.argv[1]}'; os.makedirs(D, exist_ok=True); os.chdir(D)
ov, mo = json.load(open(sys.argv[2])), json.load(open(sys.argv[3])); out = {}
def candidats(m):
    for t in m.get('ov', []):
        for x in ov.get(t, [])[:5]:
            if x['license'] not in ('cc0', 'by'): continue
            f = x['id'][:8] + '.wav'
            if not os.path.exists(f): subprocess.run(['curl', '-s', '-m', '30', '-o', f + '.mp3', x['url']]); subprocess.run(['afconvert', '-f', 'WAVE', '-d', 'LEI16@48000', f + '.mp3', f], capture_output=True)
            if os.path.exists(f): yield f, dict(titre=x['title'], auteur=x['creator'], licence=x['license'].upper() + ' ' + (x['license_version'] or ''), page=x['foreign_landing_url'])
    for g in m.get('gen', []):
        for k in range(1, m.get('n', 1) + 1):
            f = g.replace('/', '-') + f'_{k}.wav'
            if not os.path.exists(f): subprocess.run([sys.executable, ici + '/oreille.py', 'make', '--sound', g, '--seed', str(k), '-o', f], capture_output=True)
            if os.path.exists(f): yield f, dict(titre=g, auteur='Earshot', licence='libre, usage commercial compris', page='')
for nom, m in mo.items():
    L = []; print('##', nom, ':', m['dit'])
    for f, info in candidats(m):
        x, r = sf.read(f, always_2d=True); y = abs(x).max(1); z = api.match(f, m['dit'])['z']; p = api.realness(f)['p_real'] if len(x) / r > .4 else .5; e = 20 * np.log10(np.sqrt(np.convolve(y ** 2, np.ones(480) / 480, 'same')) + 1e-6); a = int(np.argmax(e > e.max() - 14)) / r
        note = z + 2 * p - (1 if len(x) / r > m.get('long', 6) else 0) - (.6 if info['licence'].startswith('BY') else 0); L.append((note, f, info)); print(f"   {note:5.1f}  z {z:4.1f} réel {p:.2f} {len(x) / r:5.2f}s attaque {a:.2f} pointe {np.argmax(y) / r:.2f} | {f} | {info['titre']} ({info['licence']})", flush=True)
    if L: b = max(L, key=lambda q: q[0]); out[nom] = dict(f=b[1], note=round(b[0], 1), candidats=len(L), **b[2]); print('   RETENU', b[1])
tout = json.load(open('choix.json')) if os.path.exists('choix.json') else {}; tout.update(out)   # relu juste avant d'écrire : deux lots peuvent tourner en même temps
json.dump(tout, open('choix.json', 'w'), ensure_ascii=False, indent=1)
