"""Contrôle final : python verif.py final.wav effets.wav minutage.json rapport.json — sonie, saturation, voix devant, et écoute Earshot des instants clés."""
import sys, json, numpy as np, soundfile as sf, os
import oreille; from oreille import api
f, e, mt, rp = sys.argv[1], sys.argv[2], json.load(open(sys.argv[3])), json.load(open(sys.argv[4]))
x, r = sf.read(f, always_2d=True); y, _ = sf.read(e, always_2d=True); m = lambda v: 20 * np.log10(np.sqrt((v ** 2).mean()) + 1e-6)
q = api.measure(f); print({k: v for k, v in q.items() if not isinstance(v, (list, dict))})
print('crête', round(float(abs(x).max()), 3), '| échantillons au plafond', int((abs(x) > .889).sum()))
b = x - y; pire = []
from scipy.signal import butter, sosfilt
bande = lambda v: sosfilt(butter(2, [1000, 6000], 'bandpass', fs=r, output='sos'), v, axis=0)   # là où se comprend la parole
bc, yc = bande(b), bande(y); clair = []
for v in mt['events']:
    if v['k'] != 'voixpro': continue
    for t in np.arange(v['t'] + .1, v['t'] + v['d'] - .5, .1):
        i, j = int(t * r), int((t + .4) * r)
        if m(b[i:j]) > -30: pire.append((round(float(m(b[i:j]) - m(y[i:j])), 1), round(float(t), 2))); clair.append((round(float(m(bc[i:j]) - m(yc[i:j])), 1), round(float(t), 2)))
print('écart voix / effets, les 8 moments les plus serrés (dB, s) :', sorted(pire)[:8])
print('même écart dans la bande de la parole (1 à 6 kHz) :', sorted(clair)[:8], '| médiane', round(float(np.median([c[0] for c in clair if c[0] < 40])), 1))
print('pointe maximale des effets sous la voix (dB) :', round(max(20 * np.log10(abs(y[int(v['t'] * r):int((v['t'] + v['d']) * r)]).max() + 1e-6) for v in mt['events'] if v['k'] == 'voixpro'), 1))
for s in rp['sons']:
    i, j = int(s['t'] * r), int((s['t'] + .3) * r); print(f"{s['t']:6.2f}  {s['son']:26s} effet {m(y[i:j]):6.1f} dB, pointe {20 * np.log10(abs(y[i:j]).max() + 1e-6):5.1f} | reste {m(b[i:j]):6.1f} dB")
