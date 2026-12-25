"""Earshot sans ffmpeg : les WAV sont lus directement. S'utilise comme la commande earshot :
   python oreille.py describe son.wav      (ou : import oreille ; oreille.api.match(...))"""
import sys, os
os.environ.setdefault('EARSHOT_HOME', os.path.expanduser('~/.local/share/jbdigit-son/modeles'))
import numpy as np, soundfile as sf, soxr
from earshot import audio
def _decode(path, sr, ch):
    x, r = sf.read(path, dtype='float32', always_2d=True)
    if r != sr: x = soxr.resample(x, r, sr, quality='HQ').astype(np.float32)
    if ch == 1: return x.mean(axis=1)
    return np.repeat(x, 2, axis=1) if x.shape[1] == 1 else x[:, :2].copy()
def _probe(path):
    i = sf.info(path); return {'codec': 'pcm_s16le', 'src_rate': i.samplerate, 'channels': i.channels, 'kbps': None, 'lossy': False, 'duration': round(i.duration, 3), 'has_video': False}
audio._decode, audio.probe, audio._src_channels = _decode, _probe, lambda p: sf.info(p).channels
from earshot import api
if __name__ == '__main__':
    from earshot import cli; sys.argv[0] = 'earshot'; sys.exit(cli.main())
