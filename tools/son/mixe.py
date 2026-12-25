"""Pose des effets sonores réels sur une bande « voix + musique ».
   python mixe.py plan.json bande.wav minutage.json sortie.wav [rapport.json]
minutage.json : sortie du studio 3D (repères « reperes », voix « events »).
plan.json     : { "sons": { nom: {f, a, b, st, ...} }, "poses": [ {son, repere|t, dec, db, pan, coupe} ], "cascades": [...], "fondu": [début, fin] }
Règles tenues ici : la voix passe toujours devant (les effets baissent quand elle parle), jamais deux effets ponctuels à moins de 0,5 s."""
import sys, json, os, numpy as np, soundfile as sf, soxr
from scipy.signal import butter, sosfilt
SR = 48000
plan, bande, mt = json.load(open(sys.argv[1])), sys.argv[2], json.load(open(sys.argv[3]))
base = os.path.dirname(os.path.abspath(sys.argv[1]))
def lit(p):
    x, r = sf.read(p, dtype='float32', always_2d=True)
    if x.shape[1] == 1: x = np.repeat(x, 2, axis=1)
    return x[:, :2] if r == SR else soxr.resample(x[:, :2], r, SR, quality='HQ').astype(np.float32)
db = lambda v: 10 ** (v / 20)
rms = lambda x: float(np.sqrt(np.mean(np.square(x)) + 1e-12))
bed = lit(bande); N = len(bed); fx = np.zeros_like(bed); hasard = np.random.default_rng(21)
if plan.get('fondu'):   # la musique s'éteint avant le dernier gag
    a, b = (int(v * SR) for v in plan['fondu']); g = np.ones(N, np.float32); g[a:b] = 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, b - a)); g[b:] = 0; bed = bed * g[:, None]
voix = [(e['t'], e['t'] + e['d']) for e in mt['events'] if e['k'] == 'voixpro']
rv = np.concatenate([bed[int(a * SR):int(b * SR)] for a, b in voix]); niveau_voix = 20 * np.log10(rms(rv))

def fenetre(x, att=0.002, rel=0.03):
    n, a, r = len(x), int(att * SR), min(len(x) // 2, int(rel * SR)); g = np.ones(n, np.float32)
    if a: g[:a] = np.linspace(0, 1, a)
    if r: g[n - r:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, r))
    return x * g[:, None]
def ton(x, st): return x if not st else soxr.resample(x, SR * 2 ** (st / 12), SR, quality='HQ').astype(np.float32)
def filtre(x, k, f): return sosfilt(butter(2, f, k, fs=SR, output='sos'), x, axis=0).astype(np.float32)
def morceau(d):
    x = lit(os.path.join(base, d['f'])); x = x[int(d.get('a', 0) * SR):int(d['b'] * SR) if 'b' in d else None]
    if d.get('envers'): x = x[::-1].copy()
    if d.get('passe_haut'): x = filtre(x, 'highpass', d['passe_haut'])
    if d.get('passe_bas'): x = filtre(x, 'lowpass', d['passe_bas'])
    x = fenetre(ton(x, d.get('st', 0)), d.get('att', 0.002), d.get('rel', 0.04)); return x / (np.abs(x).max() + 1e-9)
def pose(x, t, g, pan=0.0):
    i = int(round(t * SR)); j = max(0, -i); i = max(0, i); x = x[j:j + N - i]
    if len(x): fx[i:i + len(x)] += x * db(g) * np.array([min(1, 1 - pan), min(1, 1 + pan)], np.float32)
sons = {k: morceau(d) for k, d in plan['sons'].items()}
rep = {}
for r in mt['reperes']: rep.setdefault(r['nom'], r['t'])
rapport = []

# effets ponctuels
der = -9
for p in sorted(plan['poses'], key=lambda p: rep[p['repere']] + p.get('dec', 0) if 'repere' in p else p['t']):
    t = rep[p['repere']] + p.get('dec', 0) if 'repere' in p else p['t']; x = sons[p['son']]
    ancre = int(np.abs(x).max(axis=1).argmax()) / SR if p.get('ancre') == 'crete' else plan['sons'][p['son']].get('ancre', 0)
    if t - der < 0.5: print(f"ATTENTION {p['son']} : à {t - der:.2f} s du précédent")
    der = t; pose(x, t - ancre, p['db'], p.get('pan', 0)); rapport.append({'t': round(t, 2), 'son': p['son'], 'role': p['role'], 'db': p['db']})

# cascades : un vrai clic de domino, tiré d'un enregistrement, pour chaque chute visible à l'image
for c in plan.get('cascades', []):
    src = lit(os.path.join(base, c['f'])); src = src / np.abs(src).max(); at = c['attaques']; pool = []
    for k, a in enumerate(at):
        x = src[int((a - 0.003) * SR):int((a + c.get('dur', 0.07)) * SR)]; x = fenetre(x, 0.0015, 0.035); pool.append(x / (np.abs(x).max() + 1e-6))   # réglé sur la pointe : un clic bref paraît faible en moyenne, mais il pique
    cles = c['niveau']; ts = [r for r in mt['reperes'] if r['nom'] == c['repere'] and c['de'] <= r['t'] <= c['a']]; dernier, n, prec = -9, 0, -1
    for r in ts:
        t = r['t']
        if t - dernier < c.get('ecart', 0.03): continue
        dernier = t; g = float(np.interp(t, [q[0] for q in cles], [q[1] for q in cles]))
        for _ in range(c.get('couches', 1)):
            k = int(hasard.integers(len(pool))); k = (k + 1) % len(pool) if k == prec else k; prec = k; x = pool[k]
            if c.get('envers'): x = x[::-1]
            x = ton(x, float(hasard.uniform(-0.8, 0.8)) + c.get('st', 0))
            if c.get('passe_bas'): x = filtre(x, 'lowpass', c['passe_bas'])
            pose(x, t + (float(hasard.uniform(0, 0.05)) if c.get('couches', 1) > 1 else 0) - (len(x) / SR if c.get('envers') else 0), g + float(hasard.uniform(-2, 1.5)), float(hasard.uniform(-1, 1)) * c.get('large', 0.15)); n += 1
    if ts: rapport.append({'t': round(ts[0]['t'], 2), 'fin': round(ts[-1]['t'], 2), 'son': c['nom'], 'role': c['role'], 'clics': n})

# la voix devant : les effets baissent de « retrait » dB pendant qu'elle parle
g = np.ones(N, np.float32); q = int(0.09 * SR)
for a, b in voix: i, j = int((a - 0.05) * SR), int((b - 0.12) * SR); g[max(0, i):j] = db(-plan.get('retrait', 7))
g = np.convolve(np.pad(g, (q // 2, q - q // 2 - 1), mode='edge'), np.ones(q, np.float32) / q, 'valid'); fx *= g[:, None]
pire = max(((20 * np.log10(rms(fx[int(t * SR):int((t + 0.4) * SR)])) - niveau_voix, t) for a, b in voix for t in np.arange(a, b - 0.4, 0.2)))
mix = bed + fx; import oreille  # noqa: E402  (mesure de sonie d'Earshot)
sf.write(sys.argv[4], mix * 0.5, SR, subtype='FLOAT'); m = oreille.api.measure(sys.argv[4]); lufs = m.get('lufs') or m.get('integrated_lufs') or m['loudness']['lufs']
gain = db(plan.get('lufs', -14) - (lufs + 6.02)); y = mix * gain; c = 0.80; k = np.abs(y).max(axis=1)
# limiteur doux : enveloppe à 3 ms d'avance, relâchement 80 ms
besoin = np.minimum(1, c / np.maximum(k, 1e-6)); w = int(0.003 * SR)
from scipy.ndimage import minimum_filter1d
besoin = minimum_filter1d(besoin, 2 * w + 1); r = np.exp(-1 / (0.08 * SR)); e = np.empty(N, np.float32); v = 1.0
for i, b in enumerate(besoin.tolist()): v = b if b < v else 1 - (1 - v) * r if 1 - (1 - v) * r < b else b; e[i] = v
e = np.convolve(np.pad(e, (w // 2, w - w // 2 - 1), mode='edge'), np.ones(w, np.float32) / w, 'valid'); y = np.clip(y * e[:, None], -c, c)
sf.write(sys.argv[4], y, SR, subtype='PCM_16'); sf.write(sys.argv[4].replace('.wav', '-effets.wav'), np.clip(fx * gain, -1, 1), SR, subtype='PCM_16')
info = {'voix_db': round(niveau_voix, 1), 'effet_le_plus_fort_sous_la_voix_db': round(-float(pire[0]), 1), 'a': round(float(pire[1]), 2), 'gain_db': round(float(20 * np.log10(gain)), 1), 'limiteur_max_db': round(float(20 * np.log10(e.min())), 1)}
print(json.dumps(info, ensure_ascii=False)); [print(r) for r in sorted(rapport, key=lambda r: r['t'])]
if len(sys.argv) > 5: json.dump({'mesures': info, 'sons': sorted(rapport, key=lambda r: r['t'])}, open(sys.argv[5], 'w'), ensure_ascii=False, indent=1)
