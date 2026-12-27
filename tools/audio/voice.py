"""DREAD voice forge: neural speech (Kokoro, Apache-2.0) + per-character DSP. usage: voice.py KOKORO_DIR OUT_DIR"""
import sys, os, json, hashlib, subprocess, numpy as np, soundfile as sf
from scipy import signal
import concurrent.futures as cf
HERE = os.path.dirname(os.path.abspath(__file__)); SR = 24000
def rb(x, semi=0.0, tempo=1.0, formant=False, fine=True):
    if abs(semi) < .01 and abs(tempo - 1) < .001: return x
    a = f'/tmp/rb_{os.getpid()}_{id(x)}'; sf.write(a + 'i.wav', x, SR); subprocess.run(['rubberband', '-q', '-3', '-p', str(semi), '-t', str(tempo)] + (['-F'] if formant else []) + [a + 'i.wav', a + 'o.wav'], check=True, stderr=subprocess.DEVNULL); y, _ = sf.read(a + 'o.wav'); os.remove(a + 'i.wav'); os.remove(a + 'o.wav'); return y
def filt(x, lo=None, hi=None, o=2):
    if lo: x = signal.sosfilt(signal.butter(o, lo, 'hp', fs=SR, output='sos'), x)
    if hi: x = signal.sosfilt(signal.butter(o, hi, 'lp', fs=SR, output='sos'), x)
    return x
def shelf(x, f, g): b = filt(x, None, f, 1); return x + b * g
def verb(x, t=1.4, wet=.25, pre=.012, hi=5000, seed=1):
    r = np.random.default_rng(seed); n = int(SR * t * 1.4); ir = r.normal(size=n) * np.exp(-6.9 * np.arange(n) / (SR * t)); ir = filt(ir, 160, hi); ir /= np.sqrt((ir ** 2).sum()); p = int(pre * SR); w = signal.fftconvolve(np.r_[x, np.zeros(n)], np.r_[np.zeros(p), ir])[:len(x) + n]; return np.r_[x, np.zeros(n)] * (1 - wet * .4) + w * wet * 1.6
def comp(x, th=.12, ratio=3.0):
    e = np.sqrt(signal.sosfilt(signal.butter(1, 14, 'lp', fs=SR, output='sos'), x ** 2).clip(1e-9)); g = np.where(e > th, (th + (e - th) / ratio) / e, 1); return x * g
def norm(x, peak=.89, rms=.13):
    x = np.tanh(x * min(rms / (np.sqrt((x[np.abs(x) > .01] ** 2).mean()) + 1e-6), 12) * 1.25); return x * peak / (np.abs(x).max() + 1e-6)
def breath(n, seed=2): r = np.random.default_rng(seed); return filt(r.normal(size=n), 900, 4200) * .02
def P_callum(x): x = rb(x, -1.6, 1.03, True); return comp(shelf(filt(x, 70), 180, .35))
def P_nell(x): x = rb(x, 4.2, 1.02); return verb(comp(filt(x, 190, 9000)), 1.6, .16)
def P_nellradio(x):
    x = rb(x, 4.2, 1.03); x = filt(x, 380, 3100, 4); r = np.random.default_rng(5); n = len(x); wob = 1 + .28 * filt(r.normal(size=n), None, 9) * 40; st = filt(r.normal(size=n), 700, 4200) * .018 * (1 + 2 * (filt(np.abs(r.normal(size=n)), None, 5) > .82)); return np.tanh((x * np.clip(wob, .35, 1.6) + st) * 3) * .4
def P_anselm(x): x = rb(x, -2.2, 1.12, True); return verb(comp(filt(x, 75, 8500)), 2.0, .16)
def P_maud(x): x = rb(x, -1.0, 1.0, True); return verb(comp(filt(x, 100)), 1.3, .12)
def P_devil(x):
    """the Answerer: calm, close, with something enormous underneath"""
    a = rb(x, -3.0, 1.10, True); b = rb(x, -12, 1.10); c = rb(x, 5, 1.10); n = min(map(len, (a, b, c))); w = np.roll(a[:n], int(.021 * SR)) * .3; y = a[:n] * .85 + filt(b[:n], 40, 900) * .62 + filt(c[:n], 900, 6000) * .10 + w; rv = verb(y[::-1], 1.2, .5)[::-1]; m = len(rv); z = np.zeros(m); z[m - n:] = y; return verb(comp(shelf(z + rv * .22, 120, .5)), 3.2, .22, hi=3500)
def P_shriven(x): x = rb(x, -2.5, .97, True); x = filt(x, 260, 3400, 3); y = np.tanh(x * 5) * .3; d = int(.004 * SR); y = y + np.roll(y, d) * .5; return comp(y + breath(len(y)) * .8)
def P_boss(x): a = rb(x, -7, 1.18); b = rb(x, -13, 1.18); n = min(len(a), len(b)); y = np.tanh((a[:n] + b[:n] * .8) * 2.2) * .5; return verb(comp(y), 3.6, .34, hi=3200)
def P_monk(x): return verb(comp(filt(rb(x, -.8, 1.08, True), 90, 6000)), 2.6, .26)
def P_fathom(x):
    """her real words, drowned past recognition. The ending plays them clean."""
    a = rb(x, -13, 3.1); b = rb(x, -20, 3.1); n = min(len(a), len(b)); y = a[:n] + b[:n] * .9; lfo = 1 + .35 * np.sin(2 * np.pi * 3.1 * np.arange(n) / SR); y = np.tanh(filt(y * lfo, 30, 1500) * 3) * .5; return verb(y, 4.5, .45, hi=1800)
def P_nellgrown(x): return verb(comp(filt(rb(x, .6, 1.0, True), 100)), 2.2, .14)
def P_whisper(x):
    """LPC whisperisation: same mouth, no voice"""
    r = np.random.default_rng(3); f, t, Z = signal.stft(x, SR, nperseg=512, noverlap=384); N = signal.stft(r.normal(size=len(x)), SR, nperseg=512, noverlap=384)[2][:, :Z.shape[1]]; env = signal.savgol_filter(np.abs(Z), 15, 2, axis=0).clip(0); _, y = signal.istft(N / (np.abs(N) + 1e-6) * env, SR, nperseg=512, noverlap=384); return verb(filt(y, 500, 8000), 1.8, .3)
def P_tape(x): x = filt(x, 300, 3600, 3); r = np.random.default_rng(9); n = len(x); wow = np.interp(np.arange(n) + 26 * np.sin(2 * np.pi * .7 * np.arange(n) / SR) + 5 * np.sin(2 * np.pi * 6 * np.arange(n) / SR), np.arange(n), x); return np.tanh((wow + filt(r.normal(size=n), 900, 6000) * .012) * 2.6) * .4
CH = {'tape': ('bf_isabella', 1.02, P_tape), 'callum': ('bm_george', .92, P_callum), 'nell': ('bf_lily', .92, P_nell), 'nellradio': ('bf_lily', .90, P_nellradio), 'anselm': ('bm_fable', .82, P_anselm), 'maud': ('bf_isabella', .97, P_maud), 'devil': ('bm_lewis', .82, P_devil), 'shriven': ('am_onyx', 1.12, P_shriven), 'abbot': ('bm_daniel', .85, P_boss), 'cantor': ('bf_emma', .85, P_boss), 'organist': ('am_michael', .85, P_boss), 'raft': ('bf_alice', .85, P_boss), 'monk': ('bm_daniel', .9, P_monk), 'fathom': ('bf_emma', .85, P_fathom), 'nellgrown': ('bf_emma', .88, P_nellgrown), 'whisper': ('bf_lily', .85, P_whisper)}
if __name__ == '__main__':
    from kokoro_onnx import Kokoro
    kd, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True); lines = json.load(open(HERE + '/script.json')); part, parts = (int(a) for a in (sys.argv[3:5] or (0, 1))); todo = []
    for i, (lid, who, text) in enumerate(lines):
        h = hashlib.md5((who + text + open(__file__).read()[-2600:]).encode()).hexdigest()[:8]; p = f'{out}/{lid}.ogg'; hp = f'{kd}/cache/{lid}.{h}'
        if i % parts == part and not (os.path.exists(p) and os.path.exists(hp)): todo.append((lid, who, text, p, hp))
    os.makedirs(kd + '/cache', exist_ok=True); K = Kokoro(f'{kd}/kokoro.onnx', f'{kd}/voices.bin') if todo else None
    for lid, who, text, p, hp in todo:
        v, sp, fx = CH[who]; segs = []
        for j, s in enumerate(text.split('|')):  # '|' = dramatic pause
            if j: segs.append(np.zeros(int(SR * .55)))
            if s.strip(): x, sr = K.create(s.strip(), voice=v, speed=sp, lang='en-gb' if v[0] == 'b' else 'en-us'); assert sr == SR; segs.append(np.asarray(x, float))
        x = norm(fx(np.concatenate(segs))); n = int(.01 * SR); x[:n] *= np.linspace(0, 1, n); x[-n:] *= np.linspace(1, 0, n); sf.write(p, x.astype(np.float32), SR, format='OGG', subtype='VORBIS'); open(hp, 'w').write('')
    print(part, len(todo), 'voiced')
