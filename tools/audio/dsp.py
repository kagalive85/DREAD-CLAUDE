"""Small audio toolbox shared by the sound-effect and score builders."""
import os
os.environ.setdefault('OMP_NUM_THREADS', '1')
import json, zlib, numpy as np, soundfile as sf
from functools import lru_cache
from scipy import signal as sg
R = 44100; HERE = os.path.dirname(os.path.abspath(__file__)); CL = '/opt/dl/fsd/clips/'
SRC = json.load(open(HERE + '/sfx_sources.json')) if os.path.exists(HERE + '/sfx_sources.json') else {}
for _c, _x in (('squish', 172892), ('stone', 369138), ('step_stone', 422856)):   # these takes ring like a tone
    if _c in SRC: SRC[_c] = [q for q in SRC[_c] if str(q) != str(_x)]
rng = np.random.default_rng(7)
def seed(s): global rng; rng = np.random.default_rng(zlib.crc32(s.encode())); return rng
def db(x): return 10 ** (x / 20)
@lru_cache(64)
def _load(p):
    x, r = sf.read(p, dtype='float32', always_2d=True); x = x.mean(1)
    if r != R: x = sg.resample_poly(x, R // np.gcd(R, r), r // np.gcd(R, r)).astype('float32')
    m = np.abs(x).max(); return x / m if m > 0 else x
def src(c, i=0, a=0.0, b=None):
    l = SRC[c]; x = _load(f'{CL}{l[i % len(l)]}.wav'); return x[int(a * R):int(b * R) if b else None].copy()
def n(sec): return max(int(sec * R), 1)
def noise(sec): return rng.standard_normal(n(sec)).astype('float32')
def T(sec): return np.arange(n(sec)) / R
def fil(x, k, f, o=2, q=None): f = np.clip(np.asarray(f, float), 15, R * .49); return sg.sosfilt(sg.butter(o, f, k, fs=R, output='sos'), x).astype('float32')
def lp(x, f, o=2): return fil(x, 'low', f, o)
def hp(x, f, o=2): return fil(x, 'high', f, o)
def bp(x, a, b, o=2): return fil(x, 'band', [a, b], o)
def peak(x, f, g, q=1.0):
    A = db(g / 2); w = 2 * np.pi * f / R; al = np.sin(w) / 2 / q; c = np.cos(w); return sg.lfilter([1 + al * A, -2 * c, 1 - al * A], [1 + al / A, -2 * c, 1 - al / A], x).astype('float32')
def pit(x, s):                      # varispeed, semitones
    r = 2 ** (s / 12); m = int(len(x) / r); return np.interp(np.arange(m) * r, np.arange(len(x)), x).astype('float32')
def sat(x, d=2.0): return np.tanh(x * d) / np.tanh(d)
def fold(x, d): return np.sin(x * d).astype('float32')
def nrm(x, p=1.0): m = np.abs(x).max(); return x * (p / m) if m > 0 else x
def onset(x, th=.12): i = np.argmax(np.abs(x) > th * np.abs(x).max()); return x[max(i - 60, 0):]
def fade(x, a=.002, b=.03): x = x.copy(); i, o = min(n(a), len(x) // 2), min(n(b), len(x) // 2); x[:i] *= np.linspace(0, 1, i); x[len(x) - o:] *= np.linspace(1, 0, o) ** 1.5; return x
def cut(x, sec, b=None): return fade(x[:n(sec)], .001, b or sec * .4)
def dec(x, t): return x * np.exp(-np.arange(len(x)) / R / t).astype('float32')
def swell(x, p=2.0): return x * np.linspace(0, 1, len(x)) ** p
def rev(x): return x[::-1].copy()
def pad(x, sec): return np.concatenate([x, np.zeros(max(n(sec) - len(x), 0), 'float32')])
def mix(*L):                        # (x, gain dB, offset sec)
    L = [(l + (0, 0))[:3] if isinstance(l, tuple) else (l, 0, 0) for l in L]; m = max(len(x) + n(o) for x, g, o in L); y = np.zeros(m, 'float32')
    for x, g, o in L: i = int(o * R); y[i:i + len(x)] += x * db(g)
    return y
def sine(f0, f1, sec, k=6.0, t=None): t = T(sec); f = f1 + (f0 - f1) * np.exp(-t * k); y = np.sin(2 * np.pi * np.cumsum(f) / R); return (y * np.exp(-t / (t_ if (t_ := t[-1] * .35) else 1))).astype('float32')
def thump(f0=130, f1=42, sec=.35, k=22): t = T(sec); f = f1 + (f0 - f1) * np.exp(-t * k); return (np.sin(2 * np.pi * np.cumsum(f) / R) * np.exp(-t / (sec * .3))).astype('float32')
def burst(sec, a, b, t): return dec(bp(noise(sec), a, b), t)
@lru_cache(32)
def ir(sec, dark=4500, pre=.012, sd=1, w=0.0):
    r = np.random.default_rng(sd); m = n(sec * 1.15); t = np.arange(m) / R; y = np.zeros(m)
    for lo, hi, k in ((60, 250, 1.1), (250, 1000, 1.0), (1000, 3000, .72), (3000, 9000, .42)):
        if lo < dark * 1.3: y += sg.sosfilt(sg.butter(2, [lo, min(hi, 18000)], 'band', fs=R, output='sos'), r.standard_normal(m)) * np.exp(-6.9 * t / (sec * k)) * (1 if hi <= dark else .45)
    for i in range(9): y[int((pre + r.uniform(.002, .06)) * R)] += r.uniform(2, 6) * r.choice([-1, 1])
    y[:n(pre)] = 0; return (y / np.sqrt((y ** 2).sum())).astype('float32')
def conv(x, h): return sg.fftconvolve(x, h).astype('float32')
def verb(x, sec=1.6, wet=-9, dark=4500, sd=1, dry=0): return mix((x, dry), (conv(x, ir(sec, dark, sd=sd)), wet))
def loud(x, tgt=-16.0, win=.05):    # level the loudest window, then soft-limit
    w = min(n(win), len(x)); c = np.concatenate([[0.0], np.cumsum(x.astype('float64') ** 2)]); e = np.sqrt((c[w:] - c[:-w]).max() / w + 1e-12); return lim(x * db(tgt) / e)
def lim(x, c=.89): return (np.where(np.abs(x) < c * .7, x, np.sign(x) * (c * .7 + c * .3 * np.tanh((np.abs(x) - c * .7) / (c * .3))))).astype('float32')
def loopx(x, xf=1.5):               # seamless loop by equal-power crossfade of the tail into the head
    k = min(n(xf), len(x) // 3); a = np.linspace(0, 1, k); h = x[:k] * np.sqrt(a) + x[len(x) - k:] * np.sqrt(1 - a); return np.concatenate([h, x[k:len(x) - k]])
def tile(x, sec, xf=.6):            # extend a texture by overlapping copies
    k = min(n(xf), len(x) // 3); y = np.zeros(n(sec) + len(x), 'float32'); w = np.ones(len(x), 'float32'); w[:k] = np.sqrt(np.linspace(0, 1, k)); w[len(x) - k:] = np.sqrt(np.linspace(1, 0, k)); i = 0
    while i < n(sec): y[i:i + len(x)] += x * w; i += len(x) - k
    return y[:n(sec)]
def pieces(x, k=8, gap=.18, th=.25, sec=.4):   # split a take into its individual hits
    c = np.cumsum(np.abs(np.pad(x, 200))); e = (c[400:] - c[:-400])[:len(x)]; e = e / e.max(); o = []; i = 0
    while i < min(len(x), len(e)) and len(o) < k:
        if e[i] > th: o.append(fade(x[max(i - 300, 0):i + n(sec)], .001, sec * .35)); i += n(max(gap, sec * .8))
        else: i += 64
    return o or [x]
def grains(xs, sec, rate, f=lambda g: g, spread=0): # scatter hits through time
    y = np.zeros(n(sec) + R * 3, 'float32'); t = 0.0
    while t < sec: g = f(xs[rng.integers(len(xs))]); i = int(t * R); g = g[:len(y) - i]; y[i:i + len(g)] += g * rng.uniform(.4, 1); t += rng.exponential(1 / rate) + .02
    return y
def wide(x, sec=.6, wet=-10, dark=6000): return np.stack([x + conv(x, ir(sec, dark, sd=11))[:len(x)] * db(wet), x + conv(x, ir(sec, dark, sd=12))[:len(x)] * db(wet)], 1)
def st(l, r): m = max(len(l), len(r)); return np.stack([pad(l, m / R)[:m], pad(r, m / R)[:m]], 1)
def ogg(p, x, q=.45):
    os.makedirs(os.path.dirname(p), exist_ok=True); x = np.clip(x, -1, 1).astype('float32')
    with sf.SoundFile(p, 'w', R, 1 if x.ndim == 1 else x.shape[1], format='OGG', subtype='VORBIS', compression_level=1 - q) as f:
        for i in range(0, len(x), 65536): f.write(x[i:i + 65536])
def strike(x, sec, back=.2):         # start just before the loudest moment that still leaves room for the tail
    w = 900; c = np.cumsum(np.abs(np.pad(x, w // 2))); e = (c[w:] - c[:-w])[:len(x)][::100]; m = max(int((len(x) - n(sec) * .6) / 100), 1); p = int(e[:m].argmax()); j = p; lo = p - int(back * R / 100)
    while j > max(lo, 0) and e[j] > .10 * e[p]: j -= 1
    return x[max(j * 100 - 60, 0):]
