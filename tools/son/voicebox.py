"""La voix des vidéos, faite dans Voicebox avec le profil « Ma voix » (essai 3 choisi le 29 décembre 2026).
   python voicebox.py dit NOM lignes.tsv [graines] [numéros…]     (graines : « 3,13,23 » ; Voicebox doit être ouvert)
   python voicebox.py choisit NOM lignes.tsv dossier_sortie [numéros…]   (« 4=23 » impose la prise 23 ; sinon toutes les prises écoutées, la meilleure gardée)
   python voicebox.py mots NOM lignes.tsv dossier                 (instant de chaque mot, pour caler l'image)
Aucune retouche : ni hauteur, ni débit, ni intonation, ni effet. On coupe les silences des bords et on règle le volume, rien d'autre.
Tout reste sur le Mac : Voicebox tourne en local, les prises vont dans ~/.local/share/jbdigit-voix/prises."""
import sys, os, re, glob, json, time, difflib, subprocess, urllib.request as web, numpy as np, soundfile as sf
from scipy.signal import resample_poly
from voix import juste, lisse, hauteur, rms, SR, DIT
ici = os.path.dirname(os.path.abspath(__file__)); B = 'http://127.0.0.1:17493'; PROFIL = 'Ma voix'; HAUTEUR = 149   # hauteur de sa vraie voix (Hz)

def api(p, d=None): return json.load(web.urlopen(web.Request(B + p, data=json.dumps(d).encode() if d else None, headers={'Content-Type': 'application/json'}), timeout=60))
def lignes(f): return [l.rstrip('\n').split('\t', 1)[1] for l in open(f, encoding='utf8') if l.strip()]
def propre(t):
    t = re.sub(r'[.!…]?\s*\[(petit)?rire\]', ' ! Ha ha ha !', t).replace('? …', '?')
    for a, b in DIT: t = re.sub(a, b, t)
    return t
def dit(P, L, graines, seuls):
    pid = next(p['id'] for p in api('/profiles') if p['name'] == PROFIL)
    for g in graines:   # une seule phrase à la fois : 16 Go de mémoire
        for n in seuls:
            f = f'{P}/{n:02d}-{g}.wav'
            if os.path.exists(f): continue
            t = time.time(); i = api('/generate', dict(profile_id=pid, text=propre(L[n - 1]), language='fr', seed=g, model_size='1.7B', engine='qwen', normalize=True, require_downloaded=True, effects_chain=[]))['id']
            while (h := api('/history/' + i))['status'] not in ('completed', 'failed') and time.time() - t < 400: time.sleep(1)
            if h['status'] == 'completed': open(f, 'wb').write(web.urlopen(B + '/audio/' + i, timeout=60).read())
            print(f"{n:02d}-{g} {h['status']} {h['duration']:.1f}s en {time.time() - t:.0f}s {h['error'] or ''}", flush=True)
def bords(f, niveau=-17):
    x, r = sf.read(f); x = x if x.ndim == 1 else x.mean(1); i = np.where(abs(x) > .012)[0]; x = x[max(0, i[0] - int(.05 * r)):i[-1] + int(.16 * r)].copy()
    k = int(.01 * r); x[:k] *= np.linspace(0, 1, k); k = int(.08 * r); x[-k:] *= np.linspace(1, 0, k)
    a = x[abs(x) > .02 * abs(x).max()]; return resample_poly(x * min(10 ** (niveau / 20) / rms(a), .92 / abs(x).max()), SR // 300, r // 300)
def choisit(P, L, sortie, seuls, impose={}):
    import oreille; os.makedirs(sortie, exist_ok=True); F = sorted(f for n in seuls for f in glob.glob(f'{P}/{n:02d}-*.wav'))
    T = {q[0]: q[1:] for q in (l.split('\t') for l in subprocess.run([ici + '/build/mots', *F], capture_output=True, text=True).stdout.splitlines())}
    for n in seuls:
        t = L[n - 1]; N = []
        for f in (f for f in F if os.path.basename(f).startswith(f'{n:02d}-')):
            x, r = sf.read(f); h, i = hauteur(x, r); j = juste(propre(t), T.get(f, [''])[0])
            v = oreille.api.match(f, 'an excited enthusiastic person speaking with energy and joy')['z'] - oreille.api.match(f, 'a calm monotone person reading a text')['z']
            N.append((min(j, .985) * 40 + v - max(0, abs(h - HAUTEUR) - 15) / 10 + (99 if impose.get(n) == os.path.basename(f)[3:-4] else 0), f, j, h, i, v))   # mots justes d'abord, puis l'énergie, sans s'éloigner de sa hauteur
            print(f"   {os.path.basename(f)} mots {j:.2f} hauteur {h:.0f} intonation ±{i:.1f} énergie {v:+.1f} {len(x) / r:.1f}s | {T.get(f, [''])[0].strip()}", flush=True)
        b = max(N); y = bords(b[1]); sf.write(f'{sortie}/{n:02d}.wav', y, SR, subtype='PCM_16'); print(f'{n:02d} GARDÉE {os.path.basename(b[1])} {len(y) / SR:.2f}s | {T.get(b[1], ["", ""])[-1]}', flush=True)

def reperes(L, sortie):
    """mots.json : l'instant de chaque mot du texte, même si la transcription l'écrit autrement (le studio 3D s'y cale)."""
    M = {}; F = [f'{sortie}/{n:02d}.wav' for n in range(1, len(L) + 1)]; q = [l.split('\t') for l in subprocess.run([ici + '/build/mots', *F], capture_output=True, text=True).stdout.splitlines()]
    for n, (t, l) in enumerate(zip(L, q), 1):
        t = t.replace('œ', 'oe'); l[2] = l[2].replace('œ', 'oe')
        d = sf.info(F[n - 1]).duration; a = lisse(re.sub(r'\[.*?\]', '', t).replace('’', ' ')); e = [(w, float(k.rsplit('@', 1)[1])) for k in l[2].split() for w in lisse(k.rsplit('@', 1)[0].replace('_', ' '))]
        p = [None] * len(a)
        for op, i, j, u, v in difflib.SequenceMatcher(None, a, [w for w, _ in e], autojunk=False).get_opcodes():
            if op == 'equal' or (op == 'replace' and j - i == v - u):
                for k in range(j - i): p[i + k] = e[u + k][1]
        c = np.cumsum([0] + [len(w) + 1 for w in a]); s = [(c[k], p[k]) for k in range(len(a)) if p[k] is not None]; x, y = zip(*([(-1, 0.)] + s + [(c[-1], d)]))
        M[n] = [[w, round(float(p[k] if p[k] is not None else np.interp(c[k], x, y)), 2)] for k, w in enumerate(a)]; f = sum(v is None for v in p)
        if f: print(f'phrase {n} : {f} mot(s) placés par estimation :', [w for w, v in zip(a, p) if v is None])
    json.dump({str(k): v for k, v in M.items()}, open(sortie + '/mots.json', 'w'), ensure_ascii=False)

if __name__ == '__main__':
    P = os.path.expanduser('~/.local/share/jbdigit-voix/prises/voicebox-' + sys.argv[2]); os.makedirs(P, exist_ok=True); L = lignes(sys.argv[3])
    if sys.argv[1] == 'dit': dit(P, L, [int(g) for g in (sys.argv[4] if len(sys.argv) > 4 else '3,13,23').split(',')], [int(n) for n in sys.argv[5:]] or range(1, len(L) + 1))
    elif sys.argv[1] == 'mots': reperes(L, sys.argv[4])
    else: q = [a.partition('=') for a in sys.argv[5:]]; choisit(P, L, sys.argv[4], [int(a[0]) for a in q] or range(1, len(L) + 1), {int(a[0]): a[2] for a in q if a[2]})
