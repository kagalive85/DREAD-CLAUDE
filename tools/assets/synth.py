"""Tileable noise + living flesh texture, pure numpy."""
import numpy as np, sys
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree
O = sys.argv[1]; R = np.random.default_rng(4)
def fbm(n, f0, oct, seed, ridged=False, rough=.5):
    r = np.random.default_rng(seed); out = np.zeros((n, n)); amp = 1; tot = 0
    yy, xx = np.mgrid[0:n, 0:n] / n
    for o in range(oct):
        f = f0 * 2 ** o
        if f > n // 2: break
        g = r.uniform(0, 2 * np.pi, (f, f)); gx, gy = np.cos(g), np.sin(g); x, y = xx * f, yy * f; x0, y0 = x.astype(int), y.astype(int); fx, fy = x - x0, y - y0; u, v = fx * fx * fx * (fx * (fx * 6 - 15) + 10), fy * fy * fy * (fy * (fy * 6 - 15) + 10)
        d = lambda i, j: gx[(y0 + j) % f, (x0 + i) % f] * (fx - i) + gy[(y0 + j) % f, (x0 + i) % f] * (fy - j)
        k = (d(0, 0) * (1 - u) + d(1, 0) * u) * (1 - v) + (d(0, 1) * (1 - u) + d(1, 1) * u) * v
        k = (1 - np.abs(k) * 2.2) if ridged else k; out += k * amp; tot += amp; amp *= rough
    return out / tot
def nz(a, lo=1, hi=99): l, h = np.percentile(a, [lo, hi]); return np.clip((a - l) / (h - l), 0, 1)
n = 512; Image.fromarray((np.stack([nz(fbm(n, 4, 7, 1)), nz(fbm(n, 6, 6, 2)), nz(fbm(n, 5, 5, 3))], -1) * 255).astype(np.uint8)).save(O + '/noise.png')
def voro(n, k, seed, warp=None):
    r = np.random.default_rng(seed); p = r.uniform(0, 1, (k, 2)); q = np.concatenate([p + [i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)]); yy, xx = np.mgrid[0:n, 0:n] / n; x = np.stack([xx, yy], -1).reshape(-1, 2)
    if warp is not None: x = x + warp.reshape(-1, 2)
    d, i = cKDTree(q).query(x, k=2, workers=3); return d[:, 0].reshape(n, n), d[:, 1].reshape(n, n), (i[:, 0] % k).reshape(n, n)
n = 1024; w = np.stack([fbm(n, 4, 4, 11), fbm(n, 4, 4, 12)], -1) * .16; a, b, i = voro(n, 90, 5, w); e = b - a; a2, b2, _ = voro(n, 900, 6, w * .6); e2 = b2 - a2
fib = nz(fbm(n, 24, 5, 21, True)); big = nz(fbm(n, 3, 6, 22)); fine = nz(fbm(n, 64, 4, 23)); vein = np.clip(1 - np.abs(fbm(n, 5, 5, 31)) * 26, 0, 1) ** 1.2; vein2 = np.clip(1 - np.abs(fbm(n, 9, 4, 33)) * 22, 0, 1)
h = np.clip(e * 26, 0, 1) ** .6 * .55 + np.clip(e2 * 60, 0, 1) * .10 + fib * .14 + big * .30 + vein * .30 + vein2 * .12; h = nz(gaussian_filter(h, 1.0, mode='wrap'), .5, 99.5)
c = lambda *x: np.array(x)[None, None]; m = lambda t, x, y: x * (1 - t[..., None]) + y * t[..., None]
col = m(big, c(.30, .055, .045), c(.44, .17, .13)); col = m(np.clip(1 - e * 22, 0, 1) * .85, col, c(.09, .006, .008)); col = m(fib * .4, col, c(.50, .22, .16)); col = m(vein * .75, col, c(.16, .02, .07)); col = m(vein2 * .5, col, c(.40, .03, .03)); col = m(np.clip(big * 2 - 1.3, 0, 1) * .6, col, c(.62, .46, .30)); col *= (.55 + .55 * h[..., None])
Image.fromarray((np.clip(col, 0, 1) ** (1 / 1.35) * 255).astype(np.uint8)).save(O + '/flesh_col.png')
gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 13; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 13; N = np.stack([-gx, gy, np.ones_like(h)], -1); N /= np.linalg.norm(N, axis=-1, keepdims=True)
Image.fromarray((np.dstack([N * .5 + .5, h]) * 255).astype(np.uint8)).save(O + '/flesh_nor.png'); print('ok')
