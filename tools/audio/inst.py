"""Sampled and synthesised instruments for the score."""
import re, glob, os
import soundfile as sf
from dsp import *
V = '/opt/dl/vsco/'; GT = '/opt/dl/kf_black-and-green-guitars/Samples/green/'
NN = dict(c=0, db=1, d=2, eb=3, e=4, f=5, gb=6, g=7, ab=8, a=9, bb=10, b=11); NN.update({'c#': 1, 'd#': 3, 'f#': 6, 'g#': 8, 'a#': 10})
def nn(s): m = re.match(r'([A-Ga-g][#b]?)(-?\d)', s); return NN[m[1].lower()] + 12 * (int(m[2]) + 1)
def f0(x, lo=25, hi=1500):
    y = x[n(.15):n(1.0)] if len(x) > n(1.0) else x; y = y - y.mean(); k = 2 ** 17; a = np.fft.irfft(np.abs(np.fft.rfft(y, k)) ** 2)[:R // lo]; a = a / a[0]; b = a.copy(); i0 = int(R / hi); b[:i0] = 0
    m = b.max(); c = [i for i in range(i0 + 1, len(b) - 1) if b[i] > .88 * m and b[i] >= b[i - 1] and b[i] >= b[i + 1]]; i = c[0] if c else int(b.argmax()); d = (b[i - 1] - b[i + 1]) / (2 * (b[i - 1] - 2 * b[i] + b[i + 1]) + 1e-9); return R / (i + d)
def good(p):
    try: return sf.info(p).frames > 900
    except Exception: return False       # some of the guitar takes were mangled upstream
class Samp:
    """notes mapped from file names; the nearest take is varispeeded to pitch"""
    def __init__(s, pat, off=12, rx=r'_([A-G]#?-?\d)_', key=None, only=None):
        s.m = {}
        for p in sorted(glob.glob(pat)):
            b = os.path.basename(p)
            if not good(p) or (only and not re.search(only, b)): continue
            k = key(b) if key else nn(re.search(rx, b)[1]) + off; s.m.setdefault(k, []).append(p)
        assert s.m, pat
        s.k = 0
    def get(s, m, vel=1.0):
        c = min(s.m, key=lambda q: abs(q - m) + (.3 if q < m else 0)); L = s.m[c]; s.k += 1; x = onset(_load_(L[s.k % len(L)]), .04); return pit(x, m - c) if m != c else x
    def note(s, m, sec, a=.01, r_=.25, vel=1.0):
        x = s.get(m, vel); need = n(sec + r_)
        if len(x) < need and sec > 1.2: h = x[:n(.35)]; body = x[n(.35):max(len(x) - n(.4), n(.8))]; x = np.concatenate([h, tile(body, sec + r_, .35)]) if len(body) > n(.5) else x
        return fade(x[:need], a, r_) * vel
def _load_(p): return dsp_load(p)
import dsp; dsp_load = dsp._load.__wrapped__; from functools import lru_cache; dsp_load = lru_cache(220)(dsp_load)
def once(f): c = {}; return lambda: c.setdefault(0, f()) if 0 not in c else c[0]
vln = once(lambda: Samp(V + 'Strings/Violin Section/susVib/*.wav')); vtr = once(lambda: Samp(V + 'Strings/Violin Section/Trem/*.wav')); vla = once(lambda: Samp(V + 'Strings/Viola Section/susvib/*.wav')); vlc = once(lambda: Samp(V + 'Strings/Cello Section/susvib/*.wav')); ctr = once(lambda: Samp(V + 'Strings/Cello Section/trem/*.wav')); spc = once(lambda: Samp(V + 'Strings/Cello Section/spic/*.wav')); vsp = once(lambda: Samp(V + 'Strings/Violin Section/Spic/*.wav')); bss = once(lambda: Samp(V + 'Strings/Solo Contrabass/SusNV/*.wav')); svl = once(lambda: Samp(V + 'Strings/Solo Violin/Arco Vib/*.wav', 0, only='_f'))
hrn = once(lambda: Samp(V + 'Brass/F Horn/sus/*.wav', only='_v[23]')); tba = once(lambda: Samp(V + 'Brass/Tuba/sus/*.wav', only='_v3')); tbn = once(lambda: Samp(V + 'Brass/Tenor Trombone/sus/*.wav', only='_v[23]')); pno = once(lambda: Samp(V + 'Keys/Upright Nr1/*.wav', 0, only='_m?f_')); pnp = once(lambda: Samp(V + 'Keys/Upright Nr1/*.wav', 0, only='_(pp|mf)_'))
orm = once(lambda: Samp(V + 'Keys/Organ/Loud/Rode_Man3Open_*.wav', key=lambda b: 23 + int(b[-6:-4]))); orp = once(lambda: Samp(V + 'Keys/Organ/Loud/Rode_Pedal_*.wav', key=lambda b: 23 + int(b[-6:-4]))); orq = once(lambda: Samp(V + 'Keys/Organ/Quiet/*.wav', key=lambda b: 23 + int(re.search(r'_\d(\d\d)[_.]', b)[1])))
gto = once(lambda: Samp(GT + 'ord/*.wav', 0, key=lambda b: nn(re.search(r'_([a-g]b?\d)_', b)[1]) - 12, only='_f_')); gts = once(lambda: Samp(GT + 'stac/*.wav', 0, key=lambda b: nn(re.search(r'_([a-g]b?\d)_', b)[1]) - 12))
P = V + 'Percussion/'; perc = lambda pat, i=0: dsp_load(sorted(glob.glob(P + pat))[i % len(glob.glob(P + pat))])
if __name__ == '__main__':
    for k in 'vln vtr vla vlc ctr bss svl hrn tba tbn pno orm orp orq gto gts'.split():
        I = globals()[k](); print(k, len(I.m), end=': ')
        for m in sorted(I.m)[::max(len(I.m) // 6, 1)]: x = onset(dsp_load(I.m[m][0])); f = f0(x); print(f'{m}->{69 + 12 * np.log2(f / 440):.1f}', end=' ')
        print()
