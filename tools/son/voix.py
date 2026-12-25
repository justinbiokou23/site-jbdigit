"""La voix des vidéos : la voix de l'utilisateur, recréée sur ce Mac avec Qwen3-TTS (rien n'est envoyé en ligne).
   python voix.py NOM lignes.tsv dossier_sortie [prises] [numéros…]     (lignes.tsv : « ton <tab> phrase », sortie du studio 3D)
   python voix.py reference                                              (prépare les extraits modèles, gardés hors du projet)
Chaque phrase est dite plusieurs fois ; on garde la prise où tous les mots sont compris, puis la plus vivante."""
import sys, os, re, json, difflib, subprocess, unicodedata, numpy as np, soundfile as sf
from scipy.signal import butter, sosfilt, resample_poly
ici = os.path.dirname(os.path.abspath(__file__)); V = os.path.expanduser('~/.local/share/jbdigit-voix'); R = V + '/reference'; SR = 44100
os.environ['HF_HUB_OFFLINE'] = '1'
REFS = {'pose': [('2-boutique-en-ligne/04', 'Un design qui donne confiance, avec tes prix en francs CFA.'), ('3-referencement-google/07', 'Le référencement travaille pour toi, jour et nuit.'), ('3-referencement-google/03', "On t'aide à grimper dans les résultats Google."), ('2-boutique-en-ligne/02', 'Et si ta boutique vendait pour toi, même la nuit ?')],
        'vif': [('2-boutique-en-ligne/02', 'Et si ta boutique vendait pour toi, même la nuit ?'), ('3-referencement-google/01', "Si tu n'es pas sur la première page de Google…"), ('3-referencement-google/02', 'tes clients vont chez tes concurrents.'), ('3-referencement-google/03', "On t'aide à grimper dans les résultats Google.")]}
TON = {}   # « vif » partout : le modèle le plus vivant
# voix boostée (essai D, choisi le 25 décembre 2026) : ton => demi-tons, intonation, débit, sourire
BOOST = {'energie': (1.2, 1.6, 1.1, 1.02), 'sourire': (1.0, 1.55, 1.08, 1.02), 'normal': (1.0, 1.55, 1.08, 1.02), 'doute': (0.8, 1.55, 1.04, 1.02), 'grave': (0.2, 1.4, 1.02, 1.0)}
DIT = [(r'\bJBDigit\b', 'Jibé Digit'), (r'\bmanguier\b', 'manguié')]   # orthographe de lecture
rms = lambda x: float(np.sqrt((x ** 2).mean()) + 1e-9)

def reference():
    os.makedirs(R, exist_ok=True)
    for n, l in REFS.items():
        o = []
        for f, _ in l:
            x, r = sf.read(f'{ici}/../../voix-off/{f}.wav'); i = np.where(abs(x) > .02)[0]; x = x[max(0, i[0] - int(.08 * r)):i[-1] + int(.15 * r)]; o += [x * .1 / rms(x), np.zeros(int(.3 * r))]
        y = np.concatenate(o); sf.write(f'{R}/{n}.wav', y * min(1, .9 / abs(y).max()), r); open(f'{R}/{n}.txt', 'w').write(' '.join(t for _, t in l)); print(n, '%.1f s' % (len(y) / r))

def lisse(s): s = unicodedata.normalize('NFD', re.sub(r'\bha\b', 'ah', s.lower())); return re.findall(r'[a-z0-9]+', ''.join(c for c in s if not unicodedata.combining(c)))
def juste(a, b): return difflib.SequenceMatcher(None, ''.join(lisse(a)), ''.join(lisse(b))).ratio()
def hauteur(x, r):
    o = []; n = int(.04 * r)
    for i in range(0, len(x) - n, int(.01 * r)):
        w = x[i:i + n] * np.hanning(n)
        if rms(w) < .008: continue
        a = np.fft.irfft(abs(np.fft.rfft(w, 2 * n)) ** 2)[:n]; l, h = int(r / 330), int(r / 70); k = l + a[l:h].argmax()
        if a[k] / a[0] > .5: o.append(r / k)
    q = np.array(o or [100.]); s = 12 * np.log2(q / np.median(q)); return float(np.median(q)), float(np.percentile(s, 90) - np.percentile(s, 10)) / 2
def booste(x, r, ton, f):
    t = f + '.brut.wav'; sf.write(t, resample_poly(x, SR // 300, r // 300) * .95, SR, subtype='PCM_16'); a, b, c, d = BOOST.get(ton, BOOST['normal'])
    open(t + '.tsv', 'w').write(f'dit\t{t}\t{a}\t{b}\t{c}\t{d}\t0\t0.02\t0\n'); subprocess.run([ici + '/../video3d/build/voixfx', t + '.b.wav', t + '.tsv'], check=True, capture_output=True); y, _ = sf.read(t + '.b.wav')
    for q in ('', '.tsv', '.b.wav'): os.remove(t + q)
    return y
def finit(x, r):
    x = resample_poly(x, SR // 300, r // 300); i = np.where(abs(x) > .012)[0]; x = x[max(0, i[0] - int(.04 * SR)):i[-1] + int(.14 * SR)]
    x = sosfilt(butter(2, 75, 'highpass', fs=SR, output='sos'), x); x = x + .22 * sosfilt(butter(1, 3200, 'highpass', fs=SR, output='sos'), x)   # un peu de clarté
    h = int(.012 * SR); e = np.sqrt(np.convolve(x ** 2, np.ones(h) / h, 'same')) + 1e-6; s = .5 * rms(x[abs(x) > .01]); g = np.minimum(1, (e / s) ** -.35); x = x * np.convolve(g, np.ones(h) / h, 'same')   # compression douce
    a = x[abs(x) > .02 * abs(x).max()]; x = x * 10 ** (-14.5 / 20) / rms(a); t = .65; x = np.where(abs(x) > t, np.sign(x) * (t + (.88 - t) * np.tanh((abs(x) - t) / (.88 - t))), x)
    k = int(.01 * SR); x[:k] *= np.linspace(0, 1, k); k = int(.1 * SR); x[-k:] *= np.linspace(1, 0, k); return x

if __name__ == '__main__':
    if sys.argv[1] == 'reference': reference(); sys.exit()
    import mlx.core as mx; from mlx_audio.tts.utils import load_model
    nom, L, sortie, K = sys.argv[1], [l.rstrip('\n').split('\t', 1) for l in open(sys.argv[2], encoding='utf8') if l.strip()], sys.argv[3], int(sys.argv[4]) if len(sys.argv) > 4 else 4
    seuls = [int(v) for v in sys.argv[5:]] or range(1, len(L) + 1); os.makedirs(sortie, exist_ok=True); P = f'{V}/prises/{nom}'; os.makedirs(P, exist_ok=True)
    mx.set_cache_limit(512 * 1024 ** 2); m = load_model(V + '/directs/Qwen3-TTS-12Hz-1.7B-Base-8bit')
    for n in seuls:
        ton, dit = L[n - 1]; ref = TON.get(ton, 'vif'); texte = re.sub(r'[.!…]?\s*\[(petit)?rire\]', ' ! Ha ha ha !', dit)
        for a, b in DIT: texte = re.sub(a, b, texte)
        c = []
        for k in range(K):
            mx.random.seed(n * 100 + k); f = f'{P}/{n:02d}-{k + 1}.wav'
            x = np.concatenate([np.array(q.audio) for q in m.generate(text=texte, lang_code='french', ref_audio=f'{R}/{ref}.wav', ref_text=open(f'{R}/{ref}.txt').read(), temperature=1.05, max_tokens=int((len(lisse(texte)) / 1.7 + 3) * 12.5))]); sf.write(f, finit(booste(x, m.sample_rate, ton, f), SR), SR, subtype='PCM_16'); c.append(f); mx.clear_cache()   # une seule copie du modèle à la fois : 16 Go de mémoire
        T = {q[0]: q[1:] for q in (l.split('\t') for l in subprocess.run([ici + '/build/mots', *c], capture_output=True, text=True).stdout.splitlines())}; N = []
        for f in c:
            x, r = sf.read(f); h, i = hauteur(x, r); j = juste(texte, T.get(f, [''])[0]); deb = len(lisse(texte)) / (len(x) / r); N.append((min(j, .97) * 40 + 1.5 * min(i, 6) - 1.5 * abs(deb - 3.5) - (8 if h > 175 or h < 85 else 0), f, j, h, i, len(x) / r))
        N.sort(reverse=True); b = N[0]; x, r = sf.read(b[1]); sf.write(f'{sortie}/{n:02d}.wav', x, r, subtype='PCM_16')
        print(f'{n:02d} {os.path.basename(b[1])} mots {b[2]:.2f} hauteur {b[3]:.0f} intonation ±{b[4]:.1f} {b[5]:.1f}s | {T.get(b[1], ["", ""])[0].strip()} | {T.get(b[1], ["", ""])[1] if len(T.get(b[1], [])) > 1 else ""}', flush=True)
