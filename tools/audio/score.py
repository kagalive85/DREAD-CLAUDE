"""The score of DREAD: one lullaby, eight places, five demons.  usage: score.py [track ...]"""
import sys, json
from multiprocessing import Pool
from inst import *
import dsp
OUT = HERE + '/../../game/audio/music/'
PC = {'C': 0, 'C#': 1, 'Db': 1, 'D': 2, 'D#': 3, 'Eb': 3, 'E': 4, 'F': 5, 'F#': 6, 'Gb': 6, 'G': 7, 'G#': 8, 'Ab': 8, 'A': 9, 'A#': 10, 'Bb': 10, 'B': 11}
Q = {'': (0, 4, 7), 'm': (0, 3, 7), 'dim': (0, 3, 6), 'sus': (0, 5, 7), '5': (0, 7), 'm7': (0, 3, 7, 10), 'M7': (0, 4, 7, 11), 'mM': (0, 3, 7, 11), 'cl': (0, 1, 6), 'add': (0, 4, 7, 2)}
def chord(s): m = re.match(r'([A-G][#b]?)(.*)', s); return PC[m[1]], [(PC[m[1]] + i) % 12 for i in Q[m[2]]]
def voice(s, lo, hi, k=4):              # close voicing inside a range
    r, p = chord(s); o = [m for m in range(lo, hi + 1) if m % 12 in p]; return o[:k] if len(o) >= k else o
def root(s, lo): r = chord(s)[0]; return lo + (r - lo) % 12
LUL = [(76, 2), (72, 2), (69, 2), (71, 1), (72, 1), (74, 2), (71, 2), (67, 4), (76, 2), (72, 2), (69, 2), (71, 2), (69, 2), (64, 2), (None, 4)]      # sixteen bars of 2/4: her song
class Song:
    def __init__(s, bpm, bars, bpb=4): s.b = 60 / bpm; s.bars = bars; s.bpb = bpb; s.L = n(bars * bpb * s.b); s.st = {}
    def bus(s, k): return s.st.setdefault(k, {'dry': np.zeros((s.L, 2)), 'wet': np.zeros((s.L, 2)), 'amp': np.zeros((s.L, 2))})
    def put(s, B, x, beat, g=0.0, pan=0.0):     # wraps round the loop point
        if x is None or not len(x): return
        i = int(beat * s.b * R) % s.L; x = x if x.ndim == 2 else np.stack([x * np.cos((pan + 1) * np.pi / 4), x * np.sin((pan + 1) * np.pi / 4)], 1) * 1.2; x = x * db(g)
        while len(x): k = min(len(x), s.L - i); B[i:i + k] += x[:k]; x = x[k:]; i = 0
    def add(s, stem, x, beat, g=0.0, pan=0.0, wet=None): b = s.bus(stem); s.put(b['dry'], x, beat, g, pan); (s.put(b['wet'], x, beat, g + wet, pan) if wet is not None else None)
    def out(s, name, rs=3.2, dark=3600, lv=-19.0, stems=None, gtr=2.5):
        for k, b in s.st.items():
            y = b['dry'].copy()
            if np.abs(b['wet']).max() > 0:
                for c in (0, 1): h = np.zeros(s.L); q = ir(rs, dark, .03, 70 + c); h[:min(len(q), s.L)] = q[:s.L]; y[:, c] += np.fft.irfft(np.fft.rfft(b['wet'][:, c]) * np.fft.rfft(h), s.L)
            if np.abs(b['amp']).max() > 0:      # sit the guitars against the kit by loudness in the band the ear uses
                G = np.stack([amp(b['amp'][:, 0]), amp(b['amp'][:, 1])], 1); mid = lambda z: np.sqrt(np.mean(bp(z.mean(1).astype('float32'), 180, 5000) ** 2) + 1e-9); q = mid(y) / mid(G) * db(gtr); print(name, k, 'guitar gain %.1f dB' % (20 * np.log10(q))); y += G * q
            y = np.stack([hp(np.concatenate([y[-4000:, c], y[:, c]]).astype('float32'), 28)[4000:] for c in (0, 1)], 1); e = np.sqrt((y ** 2).mean() + 1e-9); y = lim(y * db((stems or {}).get(k, lv)) / e, .95); ogg(f'{OUT}{name}_{k}.ogg', y, .38)
def amp(x, drive=26.0):                          # high-gain head into a 4x12
    x = np.concatenate([x[-R // 2:], x]).astype('float32'); x = peak(hp(x, 95), 750, 5, .8); x = np.tanh(x * drive + .12 * np.tanh(x * drive * .4)); x = x - x.mean(); x = peak(peak(peak(lp(lp(hp(x, 72), 5200, 3), 7200), 115, 5, 1.1), 420, -5, .8), 2700, 4, 1.0); return x[R // 2:] * .30
# ------------------------------------------------------------------ voices made of air
VOW = dict(a=((700, 1, 90), (1120, .55, 110), (2550, .22, 160), (3400, .10, 220)), o=((420, 1, 80), (780, .5, 90), (2450, .10, 160), (3200, .05, 220)), u=((320, 1, 70), (640, .28, 90), (2250, .05, 160)), e=((420, 1, 80), (1850, .4, 130), (2500, .28, 160), (3300, .10, 220)), i=((280, 1, 70), (2150, .3, 130), (2900, .2, 170)), m=((240, 1, 70), (900, .06, 150)))
def reson(x, vow, sh=1.0): return sum(sg.lfilter(*sg.iirpeak(min(f * sh, 15000), f / bw * .7, fs=R), x) * g for f, g, bw in VOW[vow]).astype('float32')
def choir(line, b, size=6, sh=1.0, brt=.75, vib=.18, a=.18, rel=.8, breath=.02):   # line: [(midi or None, beats, vowel)]
    tot = sum(q[1] for q in line) * b + rel; N = n(tot); L = np.zeros(N, 'float32'); Rr = np.zeros(N, 'float32'); f = np.zeros(N); g = np.zeros(N); t = 0.0; last = next(q[0] for q in line if q[0]); W = {v: np.zeros(N) for v in {q[2] for q in line if q[0]}}
    for k, (m, d, v) in enumerate(line):
        i, j = int(t * R), min(int((t + d * b) * R), N); nxt = line[k + 1][0] if k + 1 < len(line) else None; t += d * b; m2 = m or last; f[i:] = m2; last = m2
        if m: g[i:j] = 1; W[v][i:] = 1; [W[z].__setitem__(slice(i, None), 0) for z in W if z != v]
    s1 = sg.butter(1, 9, fs=R); f = sg.lfilter(*s1, f - f[0]) + f[0]; g = sg.lfilter(*sg.butter(1, 1 / (a * 4), fs=R), g); W = {v: sg.lfilter(*sg.butter(1, 5, fs=R), w) for v, w in W.items()}
    for q in range(size):
        r1 = dsp.rng; dt = r1.normal(0, .055); ph = r1.uniform(0, 6.28); vr = r1.uniform(4.6, 5.8); drift = np.interp(np.arange(N), np.linspace(0, N, 24), r1.normal(0, .05, 24)); fr = 440 * 2 ** ((f + dt + drift + vib * .5 * np.sin(2 * np.pi * vr * np.arange(N) / R + ph) - 69) / 12); p = np.cumsum(fr) / R + r1.uniform(); d0 = p % 1; e = fr / R
        saw = 2 * d0 - 1; bl = np.where(d0 < e, 2 * d0 / e - (d0 / e) ** 2 - 1, np.where(d0 > 1 - e, ((d0 - 1) / e) ** 2 + 2 * (d0 - 1) / e + 1, 0)); x = (saw - bl).astype('float32'); x = lp(x, 900 + 2600 * brt, 1) + noise(tot)[:N] * breath * 3; y = sum(reson(x, v, sh * (1 + r1.normal(0, .02))) * w for v, w in W.items()); pn = (q + .5) / size * 1.5 - .75; L += (y * g * np.cos((pn + 1) * np.pi / 4)).astype('float32'); Rr += (y * g * np.sin((pn + 1) * np.pi / 4)).astype('float32')
    y = np.stack([L, Rr], 1); return y / (np.abs(y).max() + 1e-6)
def drone(ms, sec, cutoff=300, mv=.06):
    N = n(sec); t = np.arange(N) / R; y = np.zeros((N, 2))
    for m in ms:
        for k in range(3): f = 440 * 2 ** ((m + dsp.rng.normal(0, .06) - 69) / 12); p = f * t + dsp.rng.uniform(); y[:, k % 2] += (2 * (p % 1) - 1) * (.6 + .4 * np.sin(2 * np.pi * mv * (k + 1) * t + k)); y[:, 1 - k % 2] += .5 * np.sin(2 * np.pi * p)
    y = np.stack([lp(y[:, c].astype('float32'), cutoff, 3) for c in (0, 1)], 1); return fade2(y / np.abs(y).max(), 1.5, 2.5)
def fade2(y, a, b): return np.stack([fade(y[:, 0], a, b), fade(y[:, 1], a, b)], 1)
# ------------------------------------------------------------------ the kit
def kick(v=1.0): return sat(mix((thump(165, 46, .30, 34), 2), (cut(perc('BDrumNewhit_v6*', 0), .22), -3), (burst(.03, 1800, 6500, .005), -3)), 2.2) * v
def bigk(i=0): return mix((cut(perc('BDrumNewhit_v7*', i), 1.6), 2), (thump(80, 32, .7, 9), 2))
def snare(i=0): return sat(mix((cut(perc('Snare2-HitSN_v[45]*', i), .32), 0), (burst(.22, 1400, 9000, .055), -5), (thump(230, 170, .12, 30), 0)), 2)
def hat(i=0, o=0): return cut(hp(perc('susCymb1-hitstick*', i), 6500), .35 if o else .06)
def crash(i=0): return cut(perc('cymbal-crash1*', i), 3.2)
def tom(m=0, i=0): return mix((pit(cut(perc('BDrumNewhit_v7*', i), .8), 5 + m), 0), (thump(150 * 2 ** (m / 12), 80 * 2 ** (m / 12), .3, 18), 2))
def anvil(i=0): return cut(perc('Anvil_Hit1_v3*', 0) if i % 2 == 0 else perc('BrakeDrum1_Hammer_v3*', 0), 1.4)
def timp(m, i=0): return pit(cut(perc('Timpani/Timpani2_Hit_v4*', i), 2.6), m - 43)
def scrape(i=0): return perc('susCymb1-bow*', i)
def gongh(i=0): return perc('gongHit*', i)
def bell(m=-9, i=1): return pit(strike(src('churchbell', [0, 3][i % 2]), 6, .1)[:n(6)], m)
def pattern(S, stem, fn, pat, bar0, bars, step=.25, g=0.0, pan=0.0, wet=None, hum=.9):
    pat = pat.replace(' ', '').replace('|', '')
    for b in range(bars):
        for i in range(int(S.bpb / step)):
            c = pat[(b * int(S.bpb / step) + i) % len(pat)]
            if c in '.-': continue
            v = {'x': 0, 'X': 3, 'o': -5, '1': -9}.get(c, 0); S.add(stem, fn(b * 7 + i), (bar0 + b) * S.bpb + i * step + dsp.rng.normal(0, .004), g + v - dsp.rng.uniform(0, 1.2), pan, wet)
# ------------------------------------------------------------------ writing helpers
def pads(S, stem, inst, prog, lo, hi, k=4, g=-8.0, wet=-4, a=.5, spread=.6, each=None, oct=0):
    B = (S.bars * S.bpb) / len(prog)
    for i, c in enumerate(prog):
        vs = voice(c, lo, hi, k)
        for j, m in enumerate(vs): S.add(stem, inst.note(m + oct, B * S.b, a, 1.2), i * B, g, (j / max(len(vs) - 1, 1) - .5) * 2 * spread, wet)
def bassl(S, stem, inst, prog, lo, g=-6.0, wet=-10, a=.2, r_=.8, div=1):
    B = (S.bars * S.bpb) / len(prog)
    for i, c in enumerate(prog):
        for d in range(div): S.add(stem, inst.note(root(c, lo), B / div * S.b, a, r_), i * B + d * B / div, g, 0, wet)
def chorale(S, stem, prog, lo, hi, vow='ooau', g=-6.0, wet=-2, k=3, size=4, sh=1.0, brt=.6, bar0=0):
    B = (S.bars * S.bpb) / len(prog); prev = None; lines = [[] for _ in range(k)]
    for i, c in enumerate(prog):
        if c == '-': [l.append((None, B, 'o')) for l in lines]; continue
        vs = [m for m in range(lo, hi + 1) if m % 12 in chord(c)[1]]
        if prev is None: cur = [vs[int((j + .5) / k * len(vs))] for j in range(k)]
        else: cur = [min(vs, key=lambda m, p=p: abs(m - p) + dsp.rng.uniform(0, .4)) for p in prev]
        prev = cur; [l.append((m, B, vow[i % len(vow)])) for l, m in zip(lines, cur)]
    for l in lines: S.add(stem, choir(l, S.b, size, sh, brt), bar0 * S.bpb, g, 0, wet)
def melody(S, stem, inst, line, beat, tr=0, g=-6.0, wet=-4, pan=0, st=1.0, a=.04, r_=.5, sc=1.0):
    t = beat
    for m, d in line:
        if m is not None: S.add(stem, inst.note(m + tr, d * sc * S.b * st, a, r_), t, g, pan, wet)
        t += d * sc
def box(S, stem, line, beat, tr=0, g=-12.0, wet=-2, sc=1.0, wow=.12, sec=2.6):
    from sfx import mb, note as hz
    t = beat
    for m, d in line:
        if m is not None: S.add(stem, pit(mb(hz(m + tr), sec), dsp.rng.normal(0, wow)), t, g, dsp.rng.uniform(-.3, .3), wet)
        t += d * sc
def riff(S, stem, pat, bar0, bars, base, step=.5, g=0.0, five=True):    # pat: list of per-step entries: None, (semitone, len, 'c'hug / 'o'pen)
    b = S.bus(stem)
    for bar in range(bars):
        for i in range(int(S.bpb / step)):
            q = pat[(bar * int(S.bpb / step) + i) % len(pat)]
            if q is None: continue
            s, d, k = q; m = base + s; at = (bar0 + bar) * S.bpb + i * step
            for side in (0, 1):
                I = gts() if k == 'c' else gto(); x = I.note(m, d * step * S.b * (.62 if k == 'c' else .97), .001, .05)
                if five and k != 'c': x = mix((x, 0), (I.note(m + 7, d * step * S.b * .97, .001, .05), -1), (I.note(m + 12, d * step * S.b * .97, .001, .05), -4))
                elif five: x = mix((x, 0), (I.note(m + 7, d * step * S.b * .6, .001, .04), -5))
                y = np.zeros((len(x), 2), 'float32'); y[:, side] = x; S.put(b['amp'], y, at + dsp.rng.normal(0, .006), g)
def dbass(S, stem, pat, bar0, bars, base, step=.5, g=-6.0):             # growling synth bass that shadows the riff
    for bar in range(bars):
        for i in range(int(S.bpb / step)):
            q = pat[(bar * int(S.bpb / step) + i) % len(pat)]
            if q is None: continue
            s, d, k = q; f = 440 * 2 ** ((base + s - 69) / 12); t = T(d * step * S.b * (.8 if k == 'c' else .98)); x = lp((2 * ((f * t) % 1) - 1 + np.sin(2 * np.pi * f * t) * 1.2).astype('float32'), 620); S.add(stem, fade(sat(x, 3) + hp(sat(x, 9), 700) * .18, .003, .03), (bar0 + bar) * S.bpb + i * step, g)
def ost(S, stem, inst, notes, bar0, bars, step=.25, g=-8.0, wet=-9, pan=0, prog=None, lo=36, acc='X...x...'):
    k = 0; B = S.bars / len(prog) if prog else 1
    for bar in range(bars):
        for i in range(int(S.bpb / step)):
            q = notes[k % len(notes)]; k += 1
            if q is None: continue
            m = (root(prog[int((bar0 + bar) / B) % len(prog)], lo) if prog else lo) + q; S.add(stem, inst.note(m, step * S.b * .9, .002, .12), (bar0 + bar) * S.bpb + i * step, g + (2.5 if acc[i % len(acc)] == 'X' else 0) - dsp.rng.uniform(0, 1.5), pan, wet)
def swells(S, stem, fn, every, g=-10.0, off=0.0, wet=-3, k=4):
    t = off; i = 0
    while t < S.bars * S.bpb: x = fn(i); S.add(stem, fade(x, min(.8, len(x) / R / 3), len(x) / R / 3), t, g, [-.5, .5, 0][i % 3], wet); t += every; i += 1
def heart(S, stem, every=2.0, g=-4.0): [S.add(stem, mix((thump(70, 40, .25, 16), 0), (thump(60, 36, .25, 16), -4, .24)), t, g) for t in np.arange(0, S.bars * S.bpb, every)]
def tape(x, w=.004, f=.6): N = len(x); t = np.arange(N); y = np.stack([np.interp(np.clip(t + w * R * (np.sin(2 * np.pi * f * t / R) + .4 * np.sin(2 * np.pi * f * 3.7 * t / R)), 0, N - 1), t, x[:, c]) for c in (0, 1)], 1); return y
c = lambda s, d=1: (s, d, 'c'); o = lambda s, d=2: (s, d, 'o'); _ = None
# ------------------------------------------------------------------ places
def menu():
    S = Song(56, 24); P_ = ['Am', 'F', 'Dm', 'E', 'Am', 'F', 'C', 'E', 'Am', 'Dm', 'E', 'Am']; S.add('a', drone([33, 45], S.L / R, 260), 0, -9); chorale(S, 'a', ['Am5' if 0 else x for x in P_], 45, 64, 'ouoa', -9, -1, 3, 5); pads(S, 'a', vlc(), P_, 40, 60, 3, -15, -4, 1.2); bassl(S, 'a', bss(), P_, 28, -11, -6, .6)
    melody(S, 'a', pnp(), LUL, 16, 0, -7, -1, .1, 1.4, .001, 1.8); melody(S, 'a', pnp(), LUL[:8], 64, 0, -8, -1, -.1, 1.4, .001, 1.8); melody(S, 'a', svl(), LUL[8:], 80, 0, -12, 0, .2, 1.0, .12, .8); box(S, 'a', LUL[:8], 48, 12, -24, 0); swells(S, 'a', scrape, 24, -22, 8); S.add('a', bell(-9), 0, -14, 0, -2); S.add('a', bell(-9), 48, -18, 0, -2); S.out('menu', 4.5, 3200, -20)
def abbey():
    S = Song(68, 20); P_ = ['Dm', 'Dm', 'Eb', 'Dm', 'Gm', 'Eb', 'Cm', 'Dm', 'Bb', 'A']; S.add('a', drone([26, 38, 45], S.L / R, 220), 0, -8); chorale(S, 'a', ['Dm', '-', 'Eb', '-', 'Gm', 'Eb', '-', 'Dm', '-', 'A'], 38, 57, 'ouo', -8, 0, 3, 5, .96, .4); swells(S, 'a', scrape, 17, -19, 6); swells(S, 'a', lambda i: pit(src('didge', i)[:n(6)], -5), 26, -17, 11); S.add('a', bell(-12), 32, -18, .3, 0)
    pads(S, 't', ctr(), P_, 36, 52, 2, -10, -8, .5); heart(S, 't', 2, -5); pattern(S, 't', lambda i: timp(38, i), 'x.......|......o.|x.......|....o.o.', 0, 20, .5, -7, 0, -6); melody(S, 't', vtr(), [(62, 8), (63, 8), (62, 8), (60, 8), (67, 8), (63, 8), (60, 8), (62, 8), (65, 8), (64, 8)], 0, 0, -16, -4)
    p = [c(0), c(0), _, c(0), _, c(1), c(0), _, c(0), c(0), _, c(3), _, c(1), c(0), _]; riff(S, 'c', p, 0, 20, 38 - 12 + 12 - 12, .5, -2); dbass(S, 'c', p, 0, 20, 26, .5, -5); pattern(S, 'c', kick, 'x...x.x.|x...x..x', 0, 20, .5, -3); pattern(S, 'c', snare, '....X...', 0, 20, .5, -4, 0, -12); pattern(S, 'c', lambda i: hat(i, i % 4 == 2), 'xoxo', 0, 20, .5, -16, .3); pattern(S, 'c', lambda i: anvil(i), '......x.|........', 0, 20, .5, -15, -.4, -8); ost(S, 'c', spc(), [0, 0, 12, 0, 1, 0, 12, 13], 0, 20, .5, -8, -9, -.2, P_, 38); bassl(S, 'c', tba(), P_, 34, -10, -8, .05); S.add('c', crash(0), 0, -9); S.add('c', crash(1), 40, -9); S.out('abbey', 4.2, 2800, -20, dict(a=-23, t=-21, c=-17.5))
def hub():
    S = Song(60, 20); P_ = ['Am', 'F', 'C', 'G', 'Am', 'F', 'Dm', 'E', 'Am', 'Am']; S.add('a', drone([33, 40], S.L / R, 180), 0, -14); pads(S, 'a', vla(), P_, 52, 69, 3, -16, -4, 1.4); bassl(S, 'a', vlc(), P_, 36, -13, -6, .8)
    for i, ch in enumerate(P_): v = [root(ch, 45)] + voice(ch, 52, 67, 3); [S.add('a', pnp().note(v[k], 3 * S.b, .001, 1.4), i * 8 + j, -12 - (j > 0) * 3, -.2, -4) for j, k in enumerate((0, 1, 2, 3, 2, 1, 2, 1))]
    melody(S, 'a', pnp(), LUL, 16, 0, -7, -2, .15, 1.3, .001, 1.6); melody(S, 'a', vlc(), LUL[8:], 56, -12, -10, -3, -.15, 1, .15, .6); S.out('hub', 2.8, 4200, -23)
def ossuary():
    S = Song(72, 20); DI = [(65, 1, 'i'), (64, 1, 'e'), (65, 1, 'i'), (62, 1, 'e'), (64, 1, 'i'), (60, 1, 'a'), (62, 2, 'a'), (None, 4, 'a'), (65, 1, 'o'), (65, 1, 'e'), (67, 1, 'e'), (65, 1, 'u'), (64, 1, 'u'), (62, 1, 'a'), (64, 2, 'a'), (None, 4, 'a')]; P_ = ['Dm', 'Dm', 'Gm', 'Dm', 'Bb', 'Gm', 'A', 'Dm', 'Cm', 'Dm']
    S.add('a', drone([26, 38], S.L / R, 240), 0, -9); [S.add('a', choir([(m - 12 if m else None, d, v) for m, d, v in DI], S.b, 7, .97, .55), k, -6 if k < 40 else -9, 0, -1) for k in (8, 48)]; S.add('a', choir([(38, 8, 'o'), (38, 8, 'm'), (39, 8, 'o'), (38, 8, 'm')], S.b, 4, .9, .4), 40, -10, 0, -2); swells(S, 'a', lambda i: pit(src('wind', i)[:n(8)], -7), 20, -20, 2)
    pattern(S, 't', lambda i: cut(perc('LogDrumLo*v3*', i), .6), 'x..o..x.|o.x..oo.|x..o..x.|x.o.x.xo', 0, 20, .5, -12, -.3, -5); pattern(S, 't', lambda i: cut(perc('Claves1_Hit_v3*', i), .3), '..x.....|.....x..', 0, 20, .5, -20, .5, -3); pads(S, 't', ctr(), P_, 38, 54, 2, -12, -8); pattern(S, 't', lambda i: bigk(i), 'x.......|........', 0, 20, .5, -6, 0, -8)
    p = [c(0), c(0), c(0), _, o(3, 1), o(1, 1), c(0), c(0), c(0), c(0), c(0), _, o(-2, 2), _, c(0), c(0)]; riff(S, 'c', p, 0, 20, 38, .5, -2); dbass(S, 'c', p, 0, 20, 26, .5, -5); pattern(S, 'c', kick, 'x.xx..x.|x.x...xx', 0, 20, .5, -3); pattern(S, 'c', snare, '....X...|....X..o', 0, 20, .5, -4, 0, -12); pattern(S, 'c', lambda i: tom(-3, i), '........|......xx', 0, 20, .5, -7, -.4, -10); pattern(S, 'c', lambda i: hat(i, 0), 'x', 0, 20, .5, -17, .3); [S.add('c', choir([(m, d, v) for m, d, v in DI], S.b, 6, 1, .9), k, -9, 0, -6) for k in (0, 32)]; bassl(S, 'c', tbn(), P_, 38, -11, -8, .04); S.add('c', crash(0), 0, -9); S.add('c', crash(2), 32, -9); S.add('c', crash(1), 64, -9); S.out('ossuary', 3.6, 3000, -20, dict(a=-22, t=-21.5, c=-17.5))
def house():
    S = Song(58, 20); S.add('a', drone([33, 34], S.L / R, 150), 0, -13); box(S, 'a', LUL, 8, 0, -9, -1, 1, .22); box(S, 'a', LUL[:8], 52, 0, -12, 0, 1.15, .38); pads(S, 'a', vln(), ['Am', 'F', 'Dm', 'Ecl', 'Am', 'Bb', 'F', 'Ecl'], 64, 82, 2, -24, -1, 2.0); S.add('a', lp(tile(src('static', 2), S.L / R), 2600), 0, -34); S.bus('a')['dry'][:] = tape(S.bus('a')['dry']); S.bus('a')['wet'][:] = tape(S.bus('a')['wet'], .006, .4)
    pads(S, 't', vtr(), ['Acl', 'Acl', 'Bbcl', 'Acl', 'Bcl', 'Bbcl', 'Ebcl', 'Ecl'], 62, 78, 3, -15, -3, 1.0); heart(S, 't', 1.5, -5); swells(S, 't', lambda i: rev(pit(pno().note(33, 3), [0, 1, 6, -2][i % 4])), 10, -10, 4); melody(S, 't', pno(), [(28, 5), (29, 5), (28, 5), (34, 5)] * 4, 0, 0, -7, -5, 0, 1.4, .001, 2)
    p = [c(0), _, c(0), _, c(1), _, c(0), c(0)] ; dbass(S, 'c', p, 0, 20, 33 - 12 + 12, .5, -5); pattern(S, 'c', kick, 'x.x.x.x.|x.x.x.xx', 0, 20, .5, -3); pattern(S, 'c', lambda i: cut_door(i), '....X...', 0, 20, .5, -5, 0, -10); ost(S, 'c', pno(), [0, 1, 0, 6, 0, 1, 0, 7], 0, 20, .5, -10, -8, 0, None, 33); ost(S, 'c', vsp(), [0, 0, 1, 0, 0, 0, 6, 0] , 0, 20, .25, -14, -8, .3, None, 69); riff(S, 'c', [o(0, 4), _, _, _, o(1, 4), _, _, _, o(0, 4), _, _, _, o(6, 2), _, o(5, 2), _], 0, 20, 33, .5, -6); box(S, 'c', LUL, 0, 12, -14, -4); box(S, 'c', LUL, 40, 12, -14, -4); S.out('house', 2.2, 4000, -21, dict(a=-24, t=-22, c=-18))
def cut_door(i): return sat(mix((pit(strike(src('door', i), .6)[:n(.6)], -5), 0), (thump(150, 60, .2), 0), (cut(perc('Snare2-HitSN_v5*', i), .25), -6)), 1.8)
def cisterns():
    S = Song(63, 16); P_ = ['Cm', 'Cm', 'Db', 'Cm', 'Fm', 'Cm', 'Ab', 'G']; S.add('a', drone([24, 36, 43], S.L / R, 170), 0, -7); chorale(S, 'a', ['Cm', '-', 'Db', '-', 'Fm', '-', 'Ab', '-'], 48, 67, 'uuo', -11, 1, 3, 5, 1.05, .25); swells(S, 'a', lambda i: pit(tba().note([36, 37, 34, 41][i % 4], 5, 1.2, 2), -7), 13, -10, 3, 0); swells(S, 'a', lambda i: pit(src('foghorn', i)[:n(4)], -9), 24, -18, 9, 1); swells(S, 'a', scrape, 21, -23, 15)
    pattern(S, 't', lambda i: bigk(i), 'x.....o.|........', 0, 16, .5, -5, 0, -5); S.add('t', loopx(tile(lp(pit(src('scrape', 0), -8), 900), S.L / R), 1), 0, -22, 0, -6); pads(S, 't', ctr(), P_, 36, 50, 2, -10, -8, .8); melody(S, 't', hrn(), [(48, 6), (49, 2), (48, 8), (44, 6), (43, 2), (48, 8)], 0, 0, -13, -2, .2, 1, .3, 1); melody(S, 't', hrn(), [(48, 6), (49, 2), (48, 8), (44, 6), (43, 2), (48, 8)], 32, 0, -13, -2, .2, 1, .3, 1)
    p = [c(0), _, c(0), c(0), _, c(0), c(1), _, c(0), _, c(0), c(0), _, o(3, 1), o(1, 2), _]; riff(S, 'c', p, 0, 16, 36, .25, -2); dbass(S, 'c', p, 0, 16, 24, .25, -4); pattern(S, 'c', kick, 'x..x..x.x..x..x.|x..x..x.x.xx..xx', 0, 16, .25, -3); pattern(S, 'c', snare, '....X.......X...', 0, 16, .25, -4, 0, -11); pattern(S, 'c', lambda i: tom(-5, i), '..x....x..x....x', 0, 16, .25, -9, .4, -10); ost(S, 'c', spc(), [0, _, 0, 1, 0, _, 0, 3], 0, 16, .25, -9, -9, -.3, P_, 36); bassl(S, 'c', tba(), P_, 34, -8, -8, .04, .6, 2); pattern(S, 'c', lambda i: anvil(1), '............x...', 0, 16, .25, -18, -.4, -6); S.add('c', crash(0), 0, -9); S.add('c', crash(1), 32, -9); S.out('cisterns', 5.0, 2200, -20, dict(a=-21.5, t=-20.5, c=-17.5))
def cathedral():
    S = Song(76, 20); P_ = ['Gm', 'Eb', 'Cm', 'D', 'Gm', 'Bb', 'Cm', 'D', 'Eb', 'D']; S.add('a', drone([31, 43], S.L / R, 220), 0, -13); pads(S, 'a', orq() if len(orq().m) > 3 else orm(), P_, 55, 72, 3, -13, -3, .1, .3); chorale(S, 'a', P_, 60, 79, 'aaou', -11, 1, 3, 5, 1.15, .7); swells(S, 'a', lambda i: pit(src('fireloop', 1)[:n(8)], -7), 14, -24, 0)
    bassl(S, 't', orp(), P_, 31, -7, -6, .03, .5, 2); pattern(S, 't', lambda i: timp(43, i), 'x...x.x.|x.....oo', 0, 20, .5, -9, 0, -6); pads(S, 't', vtr(), P_, 58, 74, 2, -14, -6); ost(S, 't', spc(), [0, 0, 7, 0, 3, 0, 7, 0], 0, 20, .5, -11, -8, .2, P_, 43)
    p = [c(0), c(0), c(0), c(0), o(3, 2), _, c(0), c(0), c(0), c(0), o(-4, 2), _, o(-5, 2), _, c(0), c(0)]; riff(S, 'c', p, 0, 20, 43, .5, -2); dbass(S, 'c', p, 0, 20, 31, .5, -5); pattern(S, 'c', kick, 'xx.xx.xx|xxxx..xx', 0, 20, .5, -3); pattern(S, 'c', snare, '..X...X.', 0, 20, .5, -4, 0, -12); pattern(S, 'c', lambda i: hat(i, i % 2), 'x', 0, 20, .5, -16, .3); pads(S, 'c', orm(), P_, 55, 74, 4, -12, -6, .01, .5); chorale(S, 'c', P_, 57, 76, 'aa', -9, -4, 3, 5, 1.05, .95); bassl(S, 'c', tbn(), P_, 38, -10, -8, .03, .4, 2); [S.add('c', crash(k), k * 16, -9) for k in range(5)]; S.out('cathedral', 4.6, 3400, -20, dict(a=-22, t=-21, c=-17.3))
def choirworks():
    S = Song(104, 28); P_ = ['Em', 'Em', 'F', 'Em', 'Dm', 'Em', 'F']; S.add('a', drone([28, 40], S.L / R, 420, .11), 0, -9); pattern(S, 'a', lambda i: lp(cut(pit(src('machine', 1)[n(.3 * (i % 5)):], -4), .5), 1500), 'x...x...x...x.x.', 0, 28, .25, -12, -.2, -8); pattern(S, 'a', lambda i: cut(hp(src('steam', i), 600), .35), '........x.......|................', 0, 28, .25, -20, .4, -5); chorale(S, 'a', ['Em', '-', 'F', '-', 'Dm', '-', '-'], 40, 57, 'oe', -12, -1, 3, 5, .88, .7)
    pattern(S, 't', lambda i: anvil(i), '....x.......x..x|....x..x....x...', 0, 28, .25, -15, .3, -8); pattern(S, 't', kick, 'x.......x.......', 0, 28, .25, -5); p2 = [c(0), _, c(0), _, c(0), c(0), _, c(0)]; dbass(S, 't', p2, 0, 28, 28, .5, -7); pads(S, 't', ctr(), P_, 40, 53, 2, -13, -9)
    p = [c(0), c(0), _, c(0), c(0), _, c(0), c(0), _, c(0), c(0), _, o(1, 2), _, o(6, 2), _, c(0), c(0), _, c(0), c(0), _, c(0), c(0), _, c(0), c(0), _, o(3, 1), o(1, 1), c(0), _]; riff(S, 'c', p, 0, 28, 40, .25, -1); dbass(S, 'c', p, 0, 28, 28, .25, -5); pattern(S, 'c', kick, 'x.xx.xx.x.xx.xx.|x.xx.xx.xx.xx.xx', 0, 28, .25, -3); pattern(S, 'c', snare, '....X.......X...|....X.......X.oo', 0, 28, .25, -3, 0, -13); pattern(S, 'c', lambda i: hat(i, i % 4 == 2), 'x.o.', 0, 28, .25, -15, .3); pattern(S, 'c', lambda i: anvil(0), '................|............x...', 0, 28, .25, -14, -.4, -8); [S.add('c', choir([(52, 1.5, 'a'), (53, 1.5, 'a'), (52, 1, 'o'), (None, 4, 'a')], S.b, 6, .95, 1), k * 16, -7, 0, -6) for k in range(7)]; [S.add('c', crash(k), k * 16, -10) for k in range(7)]; S.out('choirworks', 2.4, 3600, -20, dict(a=-21, t=-20, c=-17))
def door():
    S = Song(50, 16); P_ = ['Am', 'F', 'Dm', 'E', 'Am', 'F', 'E', 'Am']; S.add('a', drone([21, 33, 45], S.L / R, 140), 0, -8); melody(S, 'a', svl(), LUL, 8, 0, -10, 1, .15, 1, .2, .9); melody(S, 'a', pnp(), [(69, 4), (65, 4), (62, 4), (64, 4)] * 2, 32, -12, -14, 0, -.2, 1.3, .001, 2); swells(S, 'a', scrape, 23, -26, 5); pads(S, 't', vla(), P_, 52, 67, 3, -13, -3, 1.5); heart(S, 't', 2, -3); chorale(S, 't', P_, 45, 64, 'uo', -11, 0, 3, 5, 1, .3); S.out('door', 4.8, 2800, -22, dict(a=-23, t=-21))
# ------------------------------------------------------------------ demons
def b_abbot():
    S = Song(66, 20); P_ = ['Dm', 'Eb', 'Dm', 'Cm', 'Bb', 'Gm', 'Eb', 'A', 'Dm', 'Dm']; chorale(S, 'a', P_, 38, 57, 'oa', -6, -2, 3, 6, .92, .8); S.add('a', drone([26], S.L / R, 300), 0, -10); [S.add('a', bell(-9), k * 16, -5, 0, -4) for k in range(5)]; pads(S, 'a', orp(), P_, 26, 38, 1, -11, -6, .05)
    pattern(S, 't', lambda i: bigk(i), 'x.....x.|x...o.x.', 0, 20, .5, -4, 0, -7); pattern(S, 't', lambda i: timp(38, i), 'x..x..x.|....xxxx', 0, 20, .5, -8, 0, -7); bassl(S, 't', tba(), P_, 34, -7, -8, .04, .5, 2); pads(S, 't', ctr(), P_, 38, 54, 3, -12, -8)
    p = [o(0, 3), _, _, c(0), o(1, 2), _, c(0), c(0), o(0, 3), _, _, c(0), o(6, 2), _, o(5, 2), _]; riff(S, 'c', p, 0, 20, 38, .5, 0); dbass(S, 'c', p, 0, 20, 26, .5, -4); pattern(S, 'c', kick, 'x..xx.x.|x..xx..x', 0, 20, .5, -2); pattern(S, 'c', snare, '....X...|....X..x', 0, 20, .5, -3, 0, -10); pattern(S, 'c', lambda i: hat(i, 1), 'x.', 0, 20, .5, -13, .3); [S.add('c', crash(k), k * 8, -8) for k in range(10)]; melody(S, 'c', hrn(), [(50, 4), (51, 4), (50, 4), (48, 4), (46, 4), (43, 4), (51, 4), (45, 4), (50, 8)] * 2, 0, 0, -8, -5, .1, 1, .05); S.out('b_abbot', 3.8, 3200, -18, dict(a=-21, t=-20, c=-16.5))
def b_raft():
    S = Song(116, 32, 3); P_ = ['Cm', 'Cm', 'Db', 'Cm', 'Ab', 'Fm', 'Db', 'G']; S.add('a', drone([24, 36], S.L / R, 260), 0, -9); swells(S, 'a', lambda i: pit(src('agony', i)[:n(2.4)], -9), 15, -14, 2, -1); pads(S, 'a', ctr(), P_, 36, 55, 3, -10, -5); melody(S, 'a', vlc(), [(60, 2), (61, 1), (60, 3), (56, 2), (55, 1), (48, 3)] * 8, 0, 0, -10, -4, -.2, 1, .08)
    pattern(S, 't', lambda i: bigk(i), 'x..', 0, 32, 1, -4, 0, -8); pattern(S, 't', lambda i: cut(perc('LogDrumLo*v3*', i), .5), '.xx', 0, 32, 1, -12, .3, -6); bassl(S, 't', tba(), P_, 34, -6, -8, .04, .4, 4); swells(S, 't', lambda i: pit(src('harpoonrope', 1)[:n(3)], -5), 12, -16, 5)
    p = [o(0, 2), _, c(0), c(0), c(0), c(0), o(1, 2), _, c(0), c(0), o(0, 1), o(-2, 1)]; riff(S, 'c', p, 0, 32, 36, .5, 0); dbass(S, 'c', p, 0, 32, 24, .5, -4); pattern(S, 'c', kick, 'x..x.x|x.xx.x', 0, 32, .5, -2); pattern(S, 'c', snare, '..X...|..X..o', 0, 32, .5, -3, 0, -11); pattern(S, 'c', lambda i: tom(-4 + i % 3, i), '....xx', 0, 32, .5, -8, -.3, -9); ost(S, 'c', vsp(), [0, 1, 0, 3, 1, 0], 0, 32, .5, -9, -8, .3, P_, 60); [S.add('c', crash(k), k * 12, -9) for k in range(8)]; swells(S, 'c', lambda i: pit(src('scream_f', i)[:n(1.6)], -5), 24, -14, 11, -2); S.out('b_raft', 3.6, 3000, -18, dict(a=-20.5, t=-20, c=-16.5))
def b_cantor():
    S = Song(144, 32); P_ = ['Em', 'F', 'Em', 'Dm', 'C', 'Am', 'F', 'B']; AR = [(64, 1.5, 'a'), (65, .5, 'a'), (68, 1, 'e'), (65, 1, 'a'), (64, 2, 'o'), (71, 2, 'a'), (72, 1.5, 'a'), (71, .5, 'a'), (68, 1, 'e'), (65, 1, 'a'), (64, 4, 'o')]
    chorale(S, 'a', P_, 52, 72, 'aoa', -8, -2, 3, 5, 1.1, .8); [S.add('a', choir([(m + 12, d, v) for m, d, v in AR], S.b, 2, 1.25, .8, .35), k * 16, -8, .1, -1) for k in (0, 2, 4, 6)]; S.add('a', drone([28, 40], S.L / R, 260), 0, -12); pads(S, 'a', orm(), P_, 52, 68, 3, -17, -5)
    pattern(S, 't', lambda i: timp(40, i), 'x...x...|x...x.xx', 0, 32, .5, -8, 0, -7); ost(S, 't', spc(), [0, 0, 1, 0, 4, 0, 1, 0], 0, 32, .5, -8, -8, -.2, P_, 40); bassl(S, 't', bss(), P_, 28, -9, -8, .04, .3, 4)
    p = [c(0), c(0), c(0), c(0), c(1), c(0), c(0), c(4), c(0), c(0), c(0), c(0), o(1, 2), _, o(0, 2), _]; riff(S, 'c', p, 0, 32, 40, .5, 0); dbass(S, 'c', p, 0, 32, 28, .5, -5); pattern(S, 'c', kick, 'x.x.x.x.x.x.xxxx', 0, 32, .25, -3); pattern(S, 'c', snare, '....X.......X...', 0, 32, .25, -3, 0, -12); pattern(S, 'c', lambda i: hat(i, i % 4 == 2), 'x.x.', 0, 32, .25, -16, .3); pattern(S, 'c', lambda i: cut(perc('BellTree*', i), 2), 'x' + '.' * 63, 0, 32, .25, -14, -.4, -5); [S.add('c', crash(k), k * 16, -9) for k in range(8)]; bassl(S, 'c', tbn(), P_, 40, -9, -9, .03, .3, 4); S.out('b_cantor', 3.8, 3800, -18, dict(a=-19.5, t=-20.5, c=-17))
def b_organist():
    S = Song(132, 32); P_ = ['Dm', 'Gm', 'A', 'Dm', 'Bb', 'Eb', 'A', 'Dm']; I = orm()
    for bar in range(32):
        ch = P_[(bar // 4) % 8]; v = voice(ch, 62, 86, 6); q = [0, 1, 2, 3, 4, 3, 2, 1, 5, 3, 4, 2, 3, 1, 2, 0]
        for i, k in enumerate(q): S.add('a', I.note(v[min(k, len(v) - 1)] + (1 if (i % 16 == 7 and bar % 4 == 3) else 0), .25 * S.b, .003, .12), bar * 4 + i * .25, -9, .15, -5)
    for i, ch in enumerate(P_): [S.add('a', I.note(m, 14 * S.b, .01, .5), i * 16, -13, -.2, -5) for m in voice(ch, 50, 64, 3)]
    bassl(S, 't', orp(), P_, 26, -4, -6, .02, .3, 8); pattern(S, 't', lambda i: bigk(i), 'x...x...', 0, 32, .5, -6, 0, -8); pattern(S, 't', lambda i: timp(38, i), 'x..x..x.|........', 0, 32, .5, -9, 0, -7)
    p = [c(0), c(0), c(0), o(3, 1), c(0), c(0), o(1, 1), c(0), c(0), c(0), o(0, 2), _, o(-1, 2), _, o(-4, 2), _]; riff(S, 'c', p, 0, 32, 38, .5, 0); dbass(S, 'c', p, 0, 32, 26, .5, -5); pattern(S, 'c', kick, 'x.xxx.xxx.xxx.xx', 0, 32, .25, -3); pattern(S, 'c', snare, '....X.......X...|....X.......X.xx', 0, 32, .25, -3, 0, -12); pattern(S, 'c', lambda i: hat(i, 0), 'x.', 0, 32, .25, -16, .3); chorale(S, 'c', P_, 50, 69, 'ao', -8, -6, 3, 5, .98, 1); [S.add('c', crash(k), k * 16, -9) for k in range(8)]; pattern(S, 'c', lambda i: anvil(0), '........|......x.', 0, 32, .5, -14, -.4, -8); S.out('b_organist', 3.8, 3800, -18, dict(a=-19, t=-19.5, c=-17))
def b_answerer():
    S = Song(92, 32); P_ = ['Am', 'F', 'Dm', 'E', 'Am', 'F', 'Bb', 'E']; L2 = LUL + LUL; chorale(S, 'a', P_, 45, 66, 'oau', -9, -2, 3, 5, .9, .7); S.add('a', drone([21, 33], S.L / R, 300), 0, -8); box(S, 'a', LUL, 0, 12, -10, -2, 2.0); box(S, 'a', LUL, 64, 12, -10, -2, 2.0)
    pattern(S, 't', lambda i: bigk(i), 'x...x.x.', 0, 32, .5, -5, 0, -7); ost(S, 't', spc(), [0, 12, 0, 7, 0, 8, 0, 7], 0, 32, .5, -8, -8, -.2, P_, 45); bassl(S, 't', bss(), P_, 28, -8, -8, .04, .4, 4); pads(S, 't', vtr(), P_, 57, 76, 3, -14, -6)
    p = [c(0), c(0), _, c(0), o(0, 1), c(0), c(0), _, c(0), c(0), _, c(0), o(1, 2), _, o(8, 2), _]; riff(S, 'c', p, 0, 32, 33, .5, 1); dbass(S, 'c', p, 0, 32, 33, .5, -6); pattern(S, 'c', kick, 'x.x...x.x.x..xx.|x.x...x.xxxx.xx.', 0, 32, .25, -2); pattern(S, 'c', snare, '....X.......X...', 0, 32, .25, -3, 0, -10); pattern(S, 'c', lambda i: hat(i, 1), 'x...', 0, 32, .25, -13, .3); [S.add('c', crash(k), k * 8, -9) for k in range(16)]; melody(S, 'c', hrn(), LUL, 0, -12, -5, -4, .15, 1, .05, .4, 2.0); melody(S, 'c', tbn(), LUL, 0, -24 + 12, -9, -5, -.15, 1, .05, .4, 2.0); melody(S, 'c', vln(), LUL, 64, 0, -7, -4, .2, 1, .05, .4, 2.0); melody(S, 'c', hrn(), LUL, 64, -12, -6, -4, -.1, 1, .05, .4, 2.0); chorale(S, 'c', P_, 57, 77, 'aa', -9, -4, 3, 5, 1.05, .95); S.out('b_answerer', 4.4, 3400, -17, dict(a=-20, t=-20, c=-16.2))
def end():
    S = Song(58, 32); P_ = ['Am', 'F', 'C', 'G', 'Am', 'F', 'Dm', 'E', 'F', 'C', 'G', 'Am', 'F', 'G', 'C', 'C']; [S.add('a', pnp().note(([root(ch, 45)] + voice(ch, 52, 67, 3))[k], 3 * S.b, .001, 1.6), i * 8 + j, -11 - (j > 0) * 3, -.15, -4) for i, ch in enumerate(P_) for j, k in enumerate((0, 1, 2, 3, 2, 1, 2, 1))]; melody(S, 'a', pnp(), LUL, 0, 0, -6, -2, .1, 1.4, .001, 1.8); melody(S, 'a', vlc(), LUL, 32, -12, -8, -3, -.15, 1, .15, .7); melody(S, 'a', vln(), LUL[:8] + [(76, 2), (79, 2), (77, 2), (74, 2), (72, 8)], 64, 0, -9, -2, .2, 1, .15, .8); pads(S, 'a', vla(), P_, 52, 69, 3, -16, -4, 1.4); chorale(S, 'a', ['-'] * 8 + P_[8:], 48, 67, 'uoa', -12, 0, 3, 5, 1.05, .4); bassl(S, 'a', bss(), P_, 28, -12, -6, .5); box(S, 'a', LUL[:8] + [(76, 2), (79, 2), (77, 2), (74, 2), (72, 8)], 96, 12, -14, 0); S.out('end', 3.4, 4200, -20)
TR = [menu, abbey, hub, ossuary, house, cisterns, cathedral, choirworks, door, b_abbot, b_raft, b_cantor, b_organist, b_answerer, end]
def go(f):
    import time; t = time.time(); dsp.seed(f.__name__)
    try: f(); return f'{f.__name__} {time.time() - t:.0f}s'
    except Exception: import traceback; return 'BAD ' + f.__name__ + traceback.format_exc()[-700:]
if __name__ == '__main__':
    print(len(gto().m), len(gts().m), len(orq().m))
    with Pool(4) as p:
        for r_ in p.imap_unordered(go, [f for f in TR if len(sys.argv) < 2 or f.__name__ in sys.argv[1:]]): print(r_, flush=True)
