"""Particle and decal textures, pure numpy."""
import numpy as np, sys, importlib.util
from PIL import Image
from scipy.ndimage import gaussian_filter
O = sys.argv[1]; src = open(__file__.replace('fxtex', 'synth')).read().split("n = 512")[0]; exec(src.replace("O = sys.argv[1]; ", ""))
def save(n, rgb, a, q=1): Image.fromarray((np.clip(np.dstack([np.broadcast_to(np.array(rgb, float) if np.ndim(rgb) == 1 else rgb, a.shape + (3,)), a]), 0, 1) * 255).astype(np.uint8)).save(f'{O}/{n}.png')
n = 256; yy, xx = (np.mgrid[0:n, 0:n] + .5) / n * 2 - 1; r = np.hypot(xx, yy); an = np.arctan2(yy, xx)
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
for i in range(4):
    f = nz(fbm(n, 4, 6, 50 + i)); s = np.clip(sm(1.0, .15, r) * (.35 + f * 1.1) - .18, 0, 1); save(f'smoke{i}', np.dstack([.75 + .25 * f] * 3), s)
save('dot', [1, 1, 1], sm(1, 0, r) ** 2); save('spark', [1, 1, 1], sm(.16, 0, np.abs(yy)) * sm(1, .1, np.abs(xx))); save('ring', [1, 1, 1], sm(.18, 0, np.abs(r - .8)) * .9)
f = nz(fbm(n, 6, 5, 71)); d = sm(.8, .3, r + (f - .5) * .9); save('drop', np.dstack([.25 + .2 * f, .006 + 0 * f, .008 + 0 * f]), sm(.35, .6, d))
n = 512; yy, xx = (np.mgrid[0:n, 0:n] + .5) / n * 2 - 1
for i in range(5):
    R = np.random.default_rng(90 + i); f = fbm(n, 5, 6, 80 + i); h = np.zeros((n, n)); r = np.hypot(xx, yy); h += np.exp(-(r / .33) ** 2) * 1.5
    for k in range(46):
        a = R.uniform(0, 6.283); L = R.uniform(.2, .88) ** 1.0; x0, y0 = np.cos(a) * L, np.sin(a) * L; s = R.uniform(.012, .055) * (1.15 - L); u = (xx - x0) * np.cos(a) + (yy - y0) * np.sin(a); v = -(xx - x0) * np.sin(a) + (yy - y0) * np.cos(a); st = R.uniform(1, 4.5); h += np.exp(-((u / (s * st)) ** 2 + (v / s) ** 2)) * 1.2
        if k < 16: t = np.clip((xx * np.cos(a) + yy * np.sin(a)) / max(L, .01), 0, 1); w = .012 + .02 * (1 - t); v2 = -xx * np.sin(a) + yy * np.cos(a); h += np.exp(-(v2 / w) ** 2) * (t < 1) * (t > 0) * .8
    a = sm(.34, .62, h + f * .55); k = nz(f); col = np.dstack([.17 + .10 * k, .006 + .006 * k, .006 + .006 * k]) * (1 - .45 * sm(.62, 1.6, h))[..., None]; save(f'blood{i}', col, a * .96)
f = fbm(n, 5, 6, 99); r = np.hypot(xx, yy); save('pool', np.dstack([.12 + .03 * f, .004 + 0 * f, .005 + 0 * f]), sm(.86, .74, r + f * .5) * .97); save('gloss', [1, .10, 0], np.ones((n, n)))
g = fbm(n, 8, 6, 101); save('scorch', np.dstack([.012 + .02 * nz(g)] * 3), sm(1.0, .15, r + g * .5) * .95)
an = np.arctan2(yy, xx); cr = np.abs(np.sin(an * 3.5 + g * 7 + np.sin(an * 2) * 2)); hole = sm(.17, .11, r + g * .06); save('hole', np.dstack([.02 + .18 * sm(.12, .4, r)] * 3), np.clip(hole + sm(.42, .1, r + g * .5) * .55 + sm(.10, .0, cr) * sm(.75, .1, r) * .8, 0, 1))
lp = np.clip(1 - r, 0, 1); save('caustic', np.dstack([nz(np.clip(1 - np.abs(fbm(n, 6, 3, 120)) * 7, 0, 1))] * 3), np.ones((n, n)))
# hand print for walls
h = np.zeros((n, n)); cap = lambda x0, y0, x1, y1, w: (lambda t: np.hypot(xx - (x0 + (x1 - x0) * t), yy - (y0 + (y1 - y0) * t)) - w)(np.clip(((xx - x0) * (x1 - x0) + (yy - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1))
D = np.minimum.reduce([cap(-.12, .25, .12, .28, .22), cap(-.27, .02, -.36, -.42, .062), cap(-.10, -.02, -.12, -.60, .066), cap(.08, -.02, .12, -.56, .064), cap(.24, .06, .34, -.36, .056), cap(-.28, .30, -.58, .02, .066)]); a = sm(.03, -.03, D + f * .10) * sm(-.55, .1, f + .25) ; drag = sm(.10, 0, np.abs(((xx + .1) % .22) - .11)) * sm(.2, .5, yy) * sm(1, .5, yy) * .7 * (np.abs(xx) < .32); save('hand', [.15, .006, .006], np.clip(a + drag * nz(g), 0, 1) * .92)
print('fxtex ok')
