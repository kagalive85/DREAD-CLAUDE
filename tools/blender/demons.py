import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
from forge import *
import forge

def teeth_arc(c, r, n, up, L=.03, yaw=0, spread=2.4, tilt=.2):
    obs = []
    for i in range(n):
        a = -spread / 2 + spread * i / (n - 1); p = np.array(c) + np.array([math.sin(a) * r, -math.cos(a) * r, 0]); l = L * rng.uniform(.6, 1.25); d = np.array([rng.uniform(-.15, .15), -tilt, (1 if up else -1)]); d /= np.linalg.norm(d)
        obs.append(tube([p, p + d * l * .55, p + d * l], [L * .22, L * .15, L * .01], 6, 't'))
    return join(obs, 'teeth')

def drowned():
    c = Creature('drowned'); c.reshape({'spine_01': (1.12, 1, 1.25), 'upperarm_l': (.9, 1.05, .9), 'upperarm_r': (.9, 1.05, .9), 'lowerarm_l': (.88, 1.1, .88), 'lowerarm_r': (.88, 1.1, .88), 'hand_l': (1, 1.1, 1), 'hand_r': (1, 1.1, 1), 'neck_01': (.85, 1.1, .85), 'calf_l': (.9, 1, .9), 'calf_r': (.9, 1, .9)})
    b = c.body(); hz = c.H('head'); jaw = hz + np.array([0, -.085, .012]); hi, src = fuse([b], .0042, 1)
    sv, mm = scream(get_v(hi.data), hz, 1.15); set_v(hi.data, sv)
    def sculpt(v, n):
        d = fbm(v, 7, 4, 3) * .008 + fbm(v, 28, 4, 9) * .0035 + ribs(v, c, 1.42, 1.12, .007)
        for s in (-1, 1): d = d - np.exp(-np.sum(((v - (hz + [s * .032, -.092, .105])) / [.016, .03, .013]) ** 2, 1)) * .022
        return d - np.exp(-((v[:, 2] - (hz[2] + .06)) / .03) ** 2) * (np.abs(v[:, 0]) > .045) * (np.abs(v[:, 0]) < .09) * .006
    displace(hi, sculpt); paint(hi, mat_skin(base=(.34, .36, .30), pallor=(.40, .43, .37), deep=(.17, .13, .12), vein=(.08, .10, .12), wound=.25, veins=.9, dirt=.8, gloss=.42, wet=.08), blood=lambda v: np.exp(-np.sum(((v - jaw + [0, 0, .06]) / [.06, .1, .12]) ** 2, 1)) * .9, wound=lambda v: smooth(.3, .6, fbm(v, 4, 3, 21)) * .5)
    te = join([teeth_arc(jaw + [0, .040, .036], .034, 9, False, .016), teeth_arc(jaw + [0, .048, -.022], .030, 9, True, .015)]); paint(te, mat_bone('teeth', (.42, .36, .22)))
    eyes = join([sphere(hz + [s * .032, -.078, .105], .0145, 2) for s in (-1, 1)]); paint(eyes, mat_eye('eyes', (.75, .78, .72)))
    r = thicken(robe(c, hem=.28, flare=1.25, tatter=.75, sleeve_len=.62), .004); displace(r, lambda v, n: fbm(v, 9, 4, 4) * .006); paint(r, mat_cloth(col=(.030, .036, .030), col2=(.065, .07, .055)), blood=lambda v: smooth(1.1, 1.5, v[:, 2]) * .3)
    kelp = []
    for i in range(16):
        a = rng.uniform(0, 6.28); p = np.array([math.sin(a) * .17, -math.cos(a) * .10 + .01, 1.44 + rng.uniform(-.04, .05)]); L = rng.uniform(.25, .7); kelp.append(tube(spline([p, p + [math.sin(a) * .05, -math.cos(a) * .06, -L * .3], p + [math.sin(a) * .06 + rng.uniform(-.05, .05), -math.cos(a) * .09, -L]], 12), np.linspace(.013, .003, 12), 5, squash=.2))
    k = join(kelp, 'kelp'); paint(k, mat_skin('kelp', base=(.03, .045, .016), pallor=(.05, .06, .02), deep=(.015, .02, .008), wound=0, veins=.2, gloss=.25))
    finish(c, [(hi, src, 13000), (te, 'head', 900), (eyes, 'head', 300), (r, src, 6500), (k, src, 2200)])

def suppliant():
    c = Creature('suppliant'); thin = (.62, 1.0, .62)
    sp = {b: (.78, 1, .72) for b in ('spine_01', 'spine_02', 'pelvis')}; sp.update({'spine_03': (.86, 1.05, .8), 'neck_01': (.62, 1.7, .62), 'head': (.95, 1.05, .95)})
    for s in 'lr': sp.update({f'upperarm_{s}': (.60, 1.32, .60), f'lowerarm_{s}': (.58, 1.45, .58), f'hand_{s}': (.9, 1.25, .8), f'thigh_{s}': (.55, 1.12, .55), f'calf_{s}': (.55, 1.22, .55), f'foot_{s}': (.8, 1.2, .8)}); [sp.update({f'{f}_0{i}_{s}': (.75, 1.55, .75)}) for f in ('index', 'middle', 'ring', 'pinky', 'thumb') for i in (1, 2, 3)]
    c.reshape(sp); hz = c.H('head'); b = c.body(drop=['head']); sk = import_part('Skull - Realistic', 1.03, 2); xform(sk, hz + [0, -.02, .095]); c.bind(sk, 'head')
    ne = [tube(spline([c.H('neck_01') + [s * .03, dy, 0], hz + [s * .035, dy - .01, .02], hz + [s * .05, dy - .03, .07]], 10), [.012, .01, .009, .008, .008, .008, .008, .009, .01, .012], 6) for s in (-1, 1) for dy in (-.02, .03)]; [c.bind(x, 'neck_01') for x in ne]
    spi = [sphere([0, .085 + .012 * math.sin(i), z], [.012, .022, .011], 2) for i, z in enumerate(np.linspace(1.0, c.H('neck_01')[2] + .1, 17))]; [c.bind(x, 'spine_02' if get_v(x.data)[:, 2].mean() < 1.3 else 'spine_03') for x in spi]
    hi, src = fuse([b, sk] + ne + spi, .0038, 1)
    displace(hi, lambda v, n: fbm(v, 9, 4, 3) * .005 + fbm(v, 40, 3, 5) * .002 + ribs(v, c, 1.42, 1.10, .013, 9) - np.exp(-((v[:, 2] - 1.07) / .06) ** 2) * (np.abs(v[:, 0]) < .13) * (v[:, 1] < .02) * .03)
    paint(hi, mat_skin(base=(.40, .30, .25), pallor=(.46, .40, .34), deep=(.24, .07, .06), wound=.55, veins=.8, dirt=.7, gloss=.45), blood=lambda v: np.maximum(np.exp(-np.sum(((v - hz - [0, -.09, .02]) / .07) ** 2, 1)), smooth(.75, 1.0, np.abs(v[:, 0])) * .8), wound=lambda v: np.exp(-((v[:, 2] - hz[2]) / .06) ** 2) * .9)
    cl = []
    for s in 'lr':
        for f in ('thumb', 'index', 'middle', 'ring', 'pinky'): p = c.H(f'{f}_04_leaf_{s}'); d = c.J[f'{f}_04_leaf_{s}']['R'][:, 1]; q = tube([p - d * .01, p + d * .03, p + d * .07 + [0, 0, -.018]], [.007, .006, .0008], 6); c.bind(q, f'{f}_03_{s}'); cl.append(q)
    csrc = join([x for x in cl], 'claws'); c2 = csrc.copy(); c2.data = csrc.data.copy(); link(c2); paint(csrc, mat_bone('claw', (.10, .08, .06)))
    finish(c, [(hi, src, 15000), (csrc, c2, 1200)])

def gorger():
    c = Creature('gorger'); sp = {'pelvis': (1.35, 1, 1.4), 'spine_01': (1.65, 1.0, 1.95), 'spine_02': (1.5, 1, 1.75), 'spine_03': (1.15, 1, 1.2), 'neck_01': (1.5, .8, 1.5), 'head': (1.08, 1.0, 1.08)}
    for s in 'lr': sp.update({f'upperarm_{s}': (.95, .95, .95), f'lowerarm_{s}': (.85, 1.05, .85), f'thigh_{s}': (1.25, .92, 1.25), f'calf_{s}': (1.2, .9, 1.2)})
    c.reshape(sp); hz = c.H('head'); b = c.body(); belly = sphere([0, -.17, c.H('spine_01')[2] + .03], [.25, .24, .26], 4); c.bind(belly, 'spine_01'); goi = sphere(hz + [0, -.09, -.04], [.085, .085, .10], 4); c.bind(goi, 'neck_01')
    hi, src = fuse([b, belly, goi], .0048, 4); zt = hz[2] + .06; zb = c.H('spine_01')[2] + .02
    def maw(v): t = np.clip((v[:, 2] - zb) / (zt - zb), 0, 1); w = .012 + .055 * np.sin(np.pi * t) ** .7 * (1 + .25 * np.sin(t * 19)); inside = (v[:, 2] > zb - .02) & (v[:, 2] < zt + .02) & (v[:, 1] < .0); return np.exp(-(v[:, 0] / w) ** 4) * inside * smooth(0, .06, t) * (1 - smooth(.95, 1, t))
    def sculpt(v, n):
        m = maw(v); lip = np.exp(-((np.abs(v[:, 0]) - .078) / .02) ** 2) * (v[:, 1] < -.02) * (v[:, 2] > zb) * (v[:, 2] < zt - .03); boil = np.maximum(0, fbm(v, 13, 2, 8) - .25) * .06
        return (-m * .085 + lip * .012)[:, None] * np.array([0, -1.0, 0]) * -1 * np.array([1, -1, 1]) + (n * (fbm(v, 6, 4, 2) * .010 + fbm(v, 30, 4, 3) * .004 + boil)[:, None]) if False else n * (fbm(v, 6, 4, 2) * .010 + fbm(v, 30, 4, 3) * .004 + boil + lip * .014)[:, None] + np.outer(m * .095, [0, 1, 0])
    displace(hi, sculpt); paint(hi, mat_skin(base=(.45, .34, .20), pallor=(.50, .45, .27), deep=(.30, .10, .05), vein=(.18, .06, .12), wound=.3, veins=1.0, gloss=.38, wet=.06), blood=lambda v: maw(v) * .9 + np.exp(-(v[:, 0] / .10) ** 2) * (v[:, 1] < 0) * smooth(.8, 1.4, v[:, 2]) * .25, wound=lambda v: maw(v) * 1.2)
    te = []
    for i in range(26):
        t = (i // 2 + .5) / 13; s = 1 if i % 2 else -1; z = zb + (zt - zb) * (.06 + .88 * t); near = get_v(hi.data); q = near[(np.abs(near[:, 2] - z) < .012) & (np.abs(near[:, 0] - s * .066) < .012) & (near[:, 1] < 0)]; y = q[:, 1].min() if len(q) else -.2
        L = rng.uniform(.045, .085); p = np.array([s * .072, y + .012, z]); te.append(tube([p, p + [-s * L * .4, -L * .35, 0], p + [-s * L * .95, -L * .30, -.01]], [.011, .008, .0006], 6)); c.bind(te[-1], 'spine_01' if t < .3 else 'spine_02' if t < .6 else 'spine_03' if t < .85 else 'neck_01')
    t1 = join(te, 'teeth'); t2 = t1.copy(); t2.data = t1.data.copy(); link(t2); paint(t1, mat_bone('teeth', (.52, .42, .24), blood_amt=.8), blood=lambda v: rng.uniform(0, .6, len(v)))
    eyes = join([sphere(hz + [s * .034, -.084, .105], .013, 2) for s in (-1, 1)]); paint(eyes, mat_eye('eyes', (.70, .55, .20))); finish(c, [(hi, src, 16000), (t1, t2, 1600), (eyes, 'head', 300)])

def flagellant():
    c = Creature('flagellant'); sp = {'spine_03': (1.18, 1.03, 1.15), 'spine_02': (1.02, 1, .98), 'spine_01': (.92, 1, .9), 'neck_01': (1.2, .9, 1.2), 'head': (.98, 1, .98)}
    for s in 'lr': sp.update({f'upperarm_{s}': (1.22, 1.04, 1.22), f'lowerarm_{s}': (1.2, 1.08, 1.2), f'hand_{s}': (1.2, 1.1, 1.2), f'thigh_{s}': (1.12, 1.04, 1.12)})
    c.reshape(sp); hz = c.H('head'); hi, src = fuse([c.body()], .0042, 1)
    displace(hi, lambda v, n: fbm(v * [1, 1, .25], 32, 3, 3, True) * .0045 + fbm(v, 6, 3, 4) * .005 + ribs(v, c, 1.45, 1.15, .006, 8))
    paint(hi, mat_skin(base=(.24, .045, .032), pallor=(.36, .13, .085), deep=(.09, .010, .008), vein=(.30, .20, .13), wound=.8, veins=.5, dirt=.9, gloss=.36, wet=.05), blood=lambda v: .10 + .25 * fbm(v, 5, 3, 7), wound=lambda v: .5 + .4 * fbm(v, 3, 3, 9))
    sack = sphere(hz + [0, -.012, .085], [.105, .125, .15], 5); displace(sack, lambda v, n: fbm(v * [1, 1, .4], 22, 4, 2, True) * .010 - np.exp(-((v[:, 2] - hz[2] + .015) / .012) ** 2) * .022); 
    for s in (-1, 1): displace(sack, lambda v, n: -np.exp(-np.sum(((v - (hz + [s * .034, -.125, .10])) / [.016, .05, .014]) ** 2, 1)) * .02)
    paint(sack, mat_cloth('sack', (.16, .12, .075), (.24, .18, .11), weave=380), blood=lambda v: np.exp(-np.sum(((v - (hz + [0, -.12, .05])) / [.07, .06, .10]) ** 2, 1)) * 1.1)
    nails = join([(lambda a, z: tube([hz + [math.sin(a) * .09, -math.cos(a) * .10, z], hz + [math.sin(a) * .175, -math.cos(a) * .195, z + .02]], [.0045, .0045], 6))(a, z) for a, z in zip(rng.uniform(0, 6.28, 16), rng.uniform(.06, .19, 16))]); paint(nails, mat_metal('nail', rustiness=.6))
    ch = []
    for k, (z0, z1, tw) in enumerate(((1.02, 1.46, 1), (1.05, 1.44, -1))):
        q = c.v; pts = []
        for i in range(11):
            a = tw * (i / 10 * 7.5 + k); z = z0 + (z1 - z0) * i / 10; s = q[(np.abs(q[:, 2] - z) < .03) & (np.abs(q[:, 0]) < .20)]; rx, ry = np.abs(s[:, 0]).max() + .010, (s[:, 1].max() - s[:, 1].min()) / 2 + .012; cy = (s[:, 1].max() + s[:, 1].min()) / 2; pts.append((math.sin(a) * rx, cy - math.cos(a) * ry, z))
        ch.append(chain(pts, .048, .0062))
    for s in 'lr':
        p, q = c.H(f'lowerarm_{s}'), c.H(f'hand_{s}'); ch.append(chain([p + (q - p) * t + np.array([0, math.cos(t * 26) * .052, math.sin(t * 26) * .052]) for t in np.linspace(.25, 1, 12)], .04, .0055))
    cj = join(ch, 'chains'); paint(cj, mat_metal('chain', (.22, .20, .18), rustiness=.75), blood=lambda v: .3 + .3 * fbm(v, 9, 2, 4))
    sk = thicken(robe(c, hem=.45, flare=1.2, sleeves=False, tatter=.8, neck_z=c.H('spine_01')[2] + .06, sim=26, waist=False), .005); paint(sk, mat_cloth('kilt', (.05, .035, .025), (.09, .06, .04)), blood=lambda v: np.full(len(v), .35))
    finish(c, [(hi, src, 14000), (sack, 'head', 1500), (nails, 'head', 400), (cj, src, 7000), (sk, src, 3000)])

def shriven():
    c = Creature('shriven'); sp = {'spine_01': (.95, 1, .95)}; [sp.update({f'calf_{s}': (1.18, 1, 1.18), f'foot_{s}': (1.12, 1.05, 1.1)}) for s in 'lr']; c.reshape(sp); hz = c.H('head'); hi, src = fuse([c.body()], .0055, 2)
    displace(hi, lambda v, n: fbm(v * [1, 1, .5], 12, 4, 3) * .006 + .006); paint(hi, mat_cloth('fatigue', (.035, .036, .034), (.07, .068, .058), weave=600), blood=lambda v: smooth(.25, .6, fbm(v, 3, 3, 3)) * .4)
    gm = import_prop('old_gas_mask', 1.0); v = get_v(gm.data); print('gasmask', v.min(0), v.max(0)); set_v(gm.data, v * 1.10 + hz + [0, -.052, .100]); gm.data.materials.clear(); paint(gm, mat_cloth('mask', (.035, .033, .028), (.06, .055, .045), weave=2400))
    lens = join([sphere(hz + [q * .036, -.196, .118], [.021, .008, .021], 3) for q in (-1, 1)]); paint(lens, mat_glow('lens', (.55, .20, .06), .8))
    co = thicken(robe(c, hem=.34, flare=1.32, tatter=.5, sleeve_len=.94, folds=8, offs=.035), .006); paint(co, mat_cloth('coat', (.028, .020, .016), (.055, .038, .028), weave=1400), blood=lambda v: smooth(.2, .6, fbm(v, 3, 3, 13)) * .5)
    cw = cowl(c, r=.135); displace(cw, lambda v, n: fbm(v, 14, 4, 6) * .008); thicken(cw, .006); paint(cw, mat_cloth('hood', (.030, .022, .018), (.055, .04, .03)))
    z = c.H('pelvis')[2] + .10; q = c.v; s = q[(np.abs(q[:, 2] - z) < .03) & (np.abs(q[:, 0]) < .3)]; rx, ry, cy = np.abs(s[:, 0]).max() + .045, (s[:, 1].max() - s[:, 1].min()) / 2 + .045, (s[:, 1].max() + s[:, 1].min()) / 2
    belt = tube([(math.sin(a) * rx, cy - math.cos(a) * ry, z) for a in np.linspace(0, 2 * math.pi, 41)], .028, 8, squash=.25, cap=False); pou = []
    for a in (-1.1, -.55, .5, 1.05, 2.4): bpy.ops.mesh.primitive_cube_add(size=1); x = bpy.context.object; set_v(x.data, get_v(x.data) * [.075, .04, .095]); mod(x, 'BEVEL', width=.012, segments=3); apply_mods(x); xform(x, (math.sin(a) * (rx + .02), cy - math.cos(a) * (ry + .02), z - .02), (0, 0, a)); pou.append(x)
    cross = join([tube([(0, -.165, 1.40), (0, -.170, 1.27)], .007, 6), tube([(-.033, -.168, 1.362), (.033, -.168, 1.362)], .007, 6)]); pb = join([belt] + pou, 'belt'); paint(pb, mat_cloth('leather', (.045, .025, .014), (.08, .048, .026), weave=2000)); paint(cross, mat_metal('cross', (.45, .36, .22), rustiness=.2)); pack = join([cross], 'x')
    finish(c, [(hi, src, 6500), (gm, 'head', 3000), (lens, 'head', 300), (co, src, 6500), (cw, 'head', 1500), (pb, 'pelvis', 1400), (pack, 'spine_03', 200)], emis=True)

def shade():
    c = Creature('shade'); sp = {b: (.72, 1.06, .68) for b in ('spine_01', 'spine_02', 'pelvis', 'spine_03')}; sp['neck_01'] = (.6, 1.6, .6); sp['head'] = (.86, 1.25, .92)
    for s in 'lr': sp.update({f'upperarm_{s}': (.55, 1.25, .55), f'lowerarm_{s}': (.5, 1.35, .5), f'hand_{s}': (.8, 1.2, .7), f'thigh_{s}': (.6, 1.1, .6), f'calf_{s}': (.55, 1.1, .55)}); [sp.update({f'{f}_0{i}_{s}': (.6, 1.7, .6)}) for f in ('index', 'middle', 'ring', 'pinky', 'thumb') for i in (1, 2, 3)]
    c.reshape(sp); hz = c.H('head'); hi, src = fuse([c.body()], .0045, 3)
    def sculpt(v, n):
        d = fbm(v, 8, 4, 3) * .005 + ribs(v, c, c.H('neck_01')[2] - .08, c.H('spine_02')[2], .010, 8); f = np.exp(-np.sum(((v - (hz + [0, -.150, .10])) / [.062, .06, .10]) ** 2, 1)); return d - f * .060  # no face, only a hollow
    displace(hi, sculpt); paint(hi, mat_skin(base=(.035, .033, .042), pallor=(.06, .055, .07), deep=(.012, .01, .02), vein=(.15, .14, .2), wound=0, veins=.8, gloss=.5))
    r = thicken(robe(c, hem=.05, flare=1.5, tatter=1.15, sleeve_len=.8, folds=9), .003); displace(r, lambda v, n: fbm(v, 10, 4, 4) * .012); paint(r, mat_cloth('shroud', (.012, .012, .016), (.03, .03, .038))); cw = cowl(c, r=.125); displace(cw, lambda v, n: fbm(v, 14, 4, 6) * .012); thicken(cw, .004); paint(cw, mat_cloth('hood', (.012, .012, .016), (.028, .028, .036)))
    finish(c, [(hi, src, 9000), (r, src, 6000), (cw, 'head', 1400)], res=1024)

def congregation():
    c = Creature('congregation'); sp = {'pelvis': (1.35, 1, 1.35), 'spine_01': (1.5, 1, 1.5), 'spine_02': (1.75, 1, 1.7), 'spine_03': (1.75, 1.1, 1.65), 'neck_01': (1.6, .7, 1.6), 'head': (.95, .95, .95)}
    for s in 'lr': sp.update({f'clavicle_{s}': (1.4, 1.35, 1.4), f'upperarm_{s}': (1.95, 1.12, 1.95), f'lowerarm_{s}': (2.0, 1.2, 2.0), f'hand_{s}': (1.8, 1.4, 1.8), f'thigh_{s}': (1.65, .98, 1.65), f'calf_{s}': (1.6, .92, 1.6), f'foot_{s}': (1.5, 1.3, 1.3)}); [sp.update({f'{f}_0{i}_{s}': (1.7, 1.35, 1.7)}) for f in ('index', 'middle', 'ring', 'pinky', 'thumb') for i in (1, 2, 3)]
    c.reshape(sp); base = Creature.__new__(Creature); bv, bf, bw, bJ, bo = build_base() if False else (None,) * 5
    z = np.load(WORK + '/base.npz', allow_pickle=True); bv, bf, bw, bJ, bo = z['v'], z['f'], z['w'], z['J'].item(), list(z['order'])
    def piece(keep, M, bone, thr=.5):
        k = sum(bw[:, bo.index(b)] for b in keep) > thr; ids = np.nonzero(k)[0]; mp = {int(a): i for i, a in enumerate(ids)}; F = [tuple(mp[int(i)] for i in f) for f in bf if all(int(i) in mp for i in f)]; M = np.array(M); o = mesh_from('pc', bv[ids] @ M[:3, :3].T + M[:3, 3], F); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0); bm.to_mesh(o.data); bm.free(); mod(o, 'SUBSURF', levels=1); apply_mods(o); return c.bind(o, bone)
    HD = ['head', 'neck_01']; UP = ['head', 'neck_01', 'spine_03', 'clavicle_l', 'clavicle_r']; AR = [b + '_l' for b in ARM]
    def T(loc, rot, s=1.0, piv=(0, 0, 0)): return np.array(Matrix.Translation(loc) @ Matrix.Rotation(rot[2], 4, 'Z') @ Matrix.Rotation(rot[1], 4, 'Y') @ Matrix.Rotation(rot[0], 4, 'X') @ Matrix.Scale(s, 4) @ Matrix.Translation(-Vector(piv)))
    ph = bJ['neck_01']['h']; pa = bJ['upperarm_l']['h']; S3 = c.H('spine_03'); U = {s: c.H(f'upperarm_{s}') for s in 'lr'}; pcs = []
    for loc, rot, s, bone in ((S3 + [.20, .06, .24], (.2, .75, .5), 1.05, 'spine_03'), (S3 + [-.21, .04, .22], (.1, -.8, -.4), 1.0, 'spine_03'), (S3 + [.05, .24, .16], (-1.0, .2, 2.7), 1.1, 'spine_03'), (S3 + [-.12, -.20, -.02], (1.15, -.3, -.2), .95, 'spine_02'), (S3 + [.15, -.20, -.12], (1.35, .5, .3), .85, 'spine_02'), (U['l'] + [.14, 0, .10], (0, 1.2, .3), .9, 'upperarm_l'), (c.H('thigh_r') + [-.13, -.06, -.12], (.6, -1.2, 0), .85, 'thigh_r'), (c.H('spine_01') + [.02, -.24, .02], (1.7, .1, 0), .95, 'spine_01')): pcs.append(piece(HD, T(loc, rot, s, ph), bone, .35))
    for loc, rot, s, bone in ((S3 + [.15, .20, .05], (-.5, -.6, 1.3), 1.0, 'spine_03'), (S3 + [-.18, .20, .0], (.4, .3, 2.2), 1.0, 'spine_03'), (S3 + [-.05, .22, -.18], (.2, .8, 1.8), .95, 'spine_02'), (c.H('spine_02') + [.22, -.12, 0], (.2, .8, -.9), .85, 'spine_02'), (c.H('spine_01') + [-.23, -.08, 0], (0, 1.1, -2.2), .85, 'spine_01'), (U['r'] + [-.2, .06, .08], (0, -.6, 2.6), .8, 'upperarm_r')): pcs.append(piece(AR, T(loc, rot, s, pa), bone, .5))
    hi, src = fuse([c.body()] + pcs, .0065, 5); hz = c.H('head')
    def mouths(v):
        m = 0
        for p in pcs_c: m = m + np.exp(-np.sum(((v - p) / .028) ** 2, 1))
        return m
    pcs_c = []
    mp = bJ['head']['h'] + np.array([0, -.10, .03])
    for loc, rot, s in ((S3 + [.20, .06, .24], (.2, .75, .5), 1.05), (S3 + [-.21, .04, .22], (.1, -.8, -.4), 1.0), (S3 + [-.12, -.20, -.02], (1.15, -.3, -.2), .95), (S3 + [.15, -.20, -.12], (1.35, .5, .3), .85), (c.H('spine_01') + [.02, -.24, .02], (1.7, .1, 0), .95)): M = T(loc, rot, s, ph); pcs_c.append(M[:3, :3] @ mp + M[:3, 3])
    pcs_c.append(hz + [0, -.09, .03])
    displace(hi, lambda v, n: fbm(v, 5, 4, 2) * .016 + fbm(v, 22, 4, 6, True) * .006 - np.minimum(mouths(v), 1) * .05)
    paint(hi, mat_skin(base=(.44, .28, .22), pallor=(.45, .38, .32), deep=(.28, .06, .05), wound=.75, veins=.9, dirt=.8, gloss=.42), blood=lambda v: np.minimum(mouths(v), 1) * .9 + .12, wound=lambda v: smooth(.1, .5, fbm(v, 3.2, 3, 5)))
    st = []; hv = get_v(hi.data); hn = get_n(hi.data)
    for k in range(9):  # sutures
        i = rng.integers(len(hv)); p = hv[i]
        if p[2] < .5: continue
        t = np.cross(hn[i], rng.normal(size=3)); t /= np.linalg.norm(t); b = np.cross(hn[i], t)
        for j in range(7): q = p + t * (j - 3) * .032; near = np.argmin(((hv - q) ** 2).sum(1)); q = hv[near]; nn = hn[near]; st.append(tube([q - b * .03, q - b * .015 + nn * .012, q + b * .015 + nn * .012, q + b * .03], .003, 5))
    s1 = join(st, 'st'); paint(s1, mat_metal('wire', (.12, .10, .09), rustiness=.6)); finish(c, [(hi, src, 24000), (s1, src, 2200)])

def doorbearer():
    c = Creature('doorbearer'); sp = {'spine_03': (1.45, 1.08, 1.4), 'spine_02': (1.35, 1, 1.35), 'spine_01': (1.3, 1, 1.3), 'pelvis': (1.2, 1, 1.25), 'neck_01': (1.5, .8, 1.5), 'head': (.98, 1, .98)}
    for s in 'lr': sp.update({f'clavicle_{s}': (1.2, 1.2, 1.2), f'upperarm_{s}': (1.55, 1.08, 1.55), f'lowerarm_{s}': (1.5, 1.08, 1.5), f'hand_{s}': (1.4, 1.2, 1.4), f'thigh_{s}': (1.4, 1.06, 1.4), f'calf_{s}': (1.4, 1.06, 1.4), f'foot_{s}': (1.4, 1.2, 1.3)})
    c.reshape(sp); hz = c.H('head'); hi, src = fuse([c.body()], .006, 2); displace(hi, lambda v, n: fbm(v, 7, 4, 3) * .008 + fbm(v, 30, 3, 4) * .003); paint(hi, mat_skin(base=(.30, .24, .21), pallor=(.34, .30, .27), wound=.5, veins=.6, dirt=.9), blood=lambda v: .15 + 0 * v[:, 0])
    hl = sphere(hz + [0, -.012, .09], [.135, .15, .19], 5)
    def helm(v, n): z = v[:, 2] - hz[2]; slit = np.exp(-((z - .115) / .011) ** 2) * (v[:, 1] < -.05); bars = (np.sin(v[:, 0] * 260) > .2) * np.exp(-((z - .02) / .05) ** 2) * (v[:, 1] < -.08); keel = np.exp(-(v[:, 0] / .010) ** 2) * .012; return keel - slit * .03 - bars * .010
    displace(hl, helm); crown = [tube([hz + [math.sin(a) * .125, -.012 - math.cos(a) * .14, .19], hz + [math.sin(a) * .16, -.012 - math.cos(a) * .18, .30 + .04 * math.sin(a * 5)]], [.012, .002], 6) for a in np.linspace(0, 6.28, 14)[:-1]]
    pl = []
    for s in 'lr':
        sg = 1 if s == 'l' else -1; u = c.H(f'upperarm_{s}')
        for k in range(4): p = sphere(u + [sg * (.02 + .065 * k), 0, .035 - .012 * k], [.15 - .012 * k, .165 - .012 * k, .135 - .012 * k], 4); v = get_v(p.data); bm = bmesh.new(); bm.from_mesh(p.data); bm.verts.ensure_lookup_table(); bmesh.ops.delete(bm, geom=[x for x in bm.verts if x.co.z < u[2] - .02], context='VERTS'); bm.to_mesh(p.data); bm.free(); thicken(p, .010); c.bind(p, f'upperarm_{s}' if k else f'clavicle_{s}'); pl.append(p)
        a, b = c.H(f'calf_{s}'), c.H(f'foot_{s}'); g = tube([a + (b - a) * t for t in np.linspace(.0, .95, 10)], [.115, .12, .125, .125, .12, .115, .108, .10, .10, .115], 20, cap=False); thicken(g, .01); c.bind(g, f'calf_{s}'); pl.append(g); a, b = c.H(f'lowerarm_{s}'), c.H(f'hand_{s}'); g = tube([a + (b - a) * t for t in np.linspace(.15, 1, 10)], [.09, .092, .092, .09, .088, .085, .08, .08, .082, .092], 20, cap=False); thicken(g, .009); c.bind(g, f'lowerarm_{s}'); pl.append(g)
    q = c.v; brs = []
    for z in np.linspace(c.H('spine_01')[2] - .02, c.H('spine_03')[2] + .17, 8):
        s = q[(np.abs(q[:, 2] - z) < .03) & (np.abs(q[:, 0]) < abs(c.H('upperarm_l')[0]) + .02)]; rx, ry, cy = np.abs(s[:, 0]).max() + .02, (s[:, 1].max() - s[:, 1].min()) / 2 + .025, (s[:, 1].max() + s[:, 1].min()) / 2; rx = min(rx, abs(c.H('upperarm_l')[0]) - .01); r = tube([(math.sin(a) * rx, cy - math.cos(a) * ry, z) for a in np.linspace(0, 6.2832, 49)], .036, 8, squash=.32, cap=False, twist=0); c.bind(r, 'spine_01' if z < c.H('spine_02')[2] else 'spine_02' if z < c.H('spine_03')[2] else 'spine_03'); brs.append(r)
    [c.bind(x, 'head') for x in [hl] + crown]; plate = join([hl] + crown + pl + brs, 'plate'); psrc = plate.copy(); psrc.data = plate.data.copy(); link(psrc); displace(plate, lambda v, n: fbm(v, 11, 3, 5) * .004); paint(plate, mat_metal('plate', (.24, .23, .22), (.060, .026, .014), rustiness=.42, rough=.40), blood=lambda v: smooth(.2, .6, fbm(v, 3, 3, 8)) * .6)
    sk = thicken(robe(c, hem=.18, flare=1.25, sleeves=False, tatter=.7, neck_z=c.H('spine_01')[2] + .04, sim=26, waist=False, offs=.045), .006); paint(sk, mat_cloth('skirt', (.05, .012, .010), (.09, .025, .018)), blood=lambda v: np.full(len(v), .2)); ch = chain([c.H('spine_03') + [-.2, -.2, .1], c.H('spine_02') + [0, -.27, .0], c.H('spine_02') + [.24, -.18, -.1], c.H('spine_01') + [.2, .12, 0]], .07, .009); paint(ch, mat_metal('chain', rustiness=.8))
    finish(c, [(hi, src, 8000), (plate, psrc, 12000), (sk, src, 3000), (ch, 'spine_02', 1500)])

def seraph(name='seraph', big=False):
    c = Creature(name); sp = {b: (.82, 1.04, .78) for b in ('spine_01', 'spine_02', 'pelvis')}; sp.update({'spine_03': (1.05, 1.06, .95), 'neck_01': (.8, 1.25, .8), 'head': (.96, 1.05, .96)})
    for s in 'lr': sp.update({f'upperarm_{s}': (.75, 1.2, .75), f'lowerarm_{s}': (.68, 1.3, .68), f'hand_{s}': (.9, 1.25, .9), f'thigh_{s}': (.72, 1.12, .72), f'calf_{s}': (.62, 1.2, .62), f'foot_{s}': (.7, 1.4, .7)}); [sp.update({f'{f}_0{i}_{s}': (.75, 1.5, .75)}) for f in ('index', 'middle', 'ring', 'pinky', 'thumb') for i in (1, 2, 3)]
    c.reshape(sp); hz = c.H('head'); xs = []; S = c.H('spine_03')
    for k, (dz, ry, rz) in enumerate(((.02, -.55, .45), (-.10, .35, .55)) if not big else ((.02, -.75, .4), (-.06, -.2, .6), (-.14, .4, .7))):
        for s, sg in (('l', 1), ('r', -1)): u = Vector(c.H(f'upperarm_{s}')); M = Matrix.Translation(u + Vector((-sg * .05, .09, dz))) @ Matrix.Rotation(sg * rz, 4, 'Z') @ Matrix.Rotation(sg * ry, 4, 'Y') @ Matrix.Scale(1.12 if not big else 1.25, 4) @ Matrix.Translation(-u); xs.append(extra_arm(c, s, 'spine_03', M, f'_x{k}'))
    b = c.body(drop=['head']); sk = import_part('Skull - Realistic', 1.02, 2); xform(sk, hz + [0, -.03, .09], (.15, 0, 0)); c.bind(sk, 'head'); hi, src = fuse([b, sk] + xs, .0045 if not big else .005, 1)
    tz = c.H('spine_02')[2]
    def chest(v): return np.exp(-np.sum(((v - [0, -.11, tz + .06]) / [.05, .08, .16]) ** 2, 1)) if big else np.zeros(len(v))
    displace(hi, lambda v, n: fbm(v, 8, 4, 3, True) * .007 + fbm(v, 34, 4, 5) * .003 + ribs(v, c, S[2] + .14, S[2] - .2, .011, 8) - chest(v) * .10); paint(hi, mat_char(glow=1.0)); halo = []
    R = .27 if not big else .36; hc = hz + [0, .06, .12]
    for r in (R, R * .86): halo.append(tube([hc + [math.sin(a) * r, 0, math.cos(a) * r] for a in np.linspace(0, 6.2832, 65)], .007, 8, cap=False))
    for i in range(24): a = i / 24 * 6.2832; L = (.10 if i % 2 else .20) * (1 if not big else 1.5); halo.append(tube([hc + [math.sin(a) * R, 0, math.cos(a) * R], hc + [math.sin(a) * (R + L), .02, math.cos(a) * (R + L)]], [.008, .0008], 5))
    hj = join(halo, 'halo'); paint(hj, mat_metal('halo', (.55, .38, .16), (.10, .03, .01), rustiness=.25)); eyes = join([sphere(hz + [s * .032, -.095, .098], .013, 2) for s in (-1, 1)]); paint(eyes, mat_glow('ember', (1, .45, .1), 1.0)); gr = [(hi, src, 19000 if not big else 26000), (hj, 'head', 2600), (eyes, 'head', 300)]
    r = thicken(robe(c, hem=.12, flare=1.35, sleeves=False, tatter=1.1, neck_z=c.H('spine_01')[2] + .05, sim=26, waist=False, offs=.02), .004); paint(r, mat_cloth('burnt', (.018, .012, .010), (.06, .03, .02))); gr.append((r, src, 3500)); finish(c, gr, emis=True)
def cantor(): seraph('cantor', True)

def helmet(hz, k=1.0):
    """copper standard-dress diving helmet"""
    o = [sphere(hz + np.array([0, -.005, .085]) * k, np.array([.165, .175, .185]) * k, 5)]
    for ang, r, z in ((0, .062, .085), (1.45, .048, .085), (-1.45, .048, .085), (0, .040, .205)):
        d = np.array([math.sin(ang), -math.cos(ang), .0 if z < .2 else .75]); d /= np.linalg.norm(d); p = hz + np.array([0, -.005, .085]) * k + d * (.165 * k) + (np.array([0, 0, .0]) if z < .2 else 0); u = np.cross(d, [0, 0, 1.0]); u /= np.linalg.norm(u); w = np.cross(u, d)
        o.append(tube([p + (math.cos(a) * u + math.sin(a) * w) * r * k for a in np.linspace(0, 6.2832, 33)], .012 * k, 8, cap=False)); o.append(tube([p - d * .03 * k, p + d * .008 * k], r * k * .98, 24))
        for i in range(8): a = i / 8 * 6.2832; q = p + (math.cos(a) * u + math.sin(a) * w) * r * 1.02 * k; o.append(tube([q, q + d * .018 * k], .006 * k, 6))
        for i in (-1, 0, 1): o.append(tube([p + u * i * r * .5 * k - w * r * .85 * k + d * .02 * k, p + u * i * r * .5 * k + w * r * .85 * k + d * .02 * k], .0045 * k, 6))
    nk = hz + np.array([0, .01, -.075]) * k; o.append(tube([nk + [0, 0, -.02 * k], nk + [0, 0, .035 * k]], [.15 * k, .145 * k], 32)); V = []; F = []
    for j in range(8):
        t = j / 7
        for i in range(48): a = i / 48 * 6.2832; r = (.15 + .10 * t ** 1.4) * k; V.append(nk + np.array([math.sin(a) * r * (1 + .25 * t), -math.cos(a) * r * .92, -.02 * k - .10 * k * t ** 1.7]))
    for j in range(7):
        for i in range(48): F.append((j * 48 + i, (j + 1) * 48 + i, (j + 1) * 48 + (i + 1) % 48, j * 48 + (i + 1) % 48))
    cp = mesh_from('cors', V, F); thicken(cp, .01 * k); o.append(cp)
    for i in range(12): a = i / 12 * 6.2832; o.append(sphere(nk + np.array([math.sin(a) * .285, -math.cos(a) * .215, -.095]) * k, .013 * k, 2))
    return o
def fathom():
    c = Creature('fathom'); sp = {'spine_01': (.88, 1.25, .85), 'spine_02': (.95, 1.25, .92), 'spine_03': (1.12, 1.15, 1.05), 'pelvis': (.95, 1, .95), 'neck_01': (.7, 1.5, .7), 'head': (1.0, 1, 1.0)}
    for s in 'lr': sp.update({f'clavicle_{s}': (1, 1.15, 1), f'upperarm_{s}': (.88, 1.65, .88), f'lowerarm_{s}': (.85, 1.8, .85), f'hand_{s}': (1.2, 1.7, 1.1), f'thigh_{s}': (.88, 1.42, .88), f'calf_{s}': (.9, 1.45, .9), f'foot_{s}': (1.4, 1.35, 1.6)}); [sp.update({f'{f}_0{i}_{s}': (1.05, 2.0, 1.05)}) for f in ('index', 'middle', 'ring', 'pinky', 'thumb') for i in (1, 2, 3)]
    c.reshape(sp); hz = c.H('head'); print('fathom height', hz[2]); hi, src = fuse([c.body(drop=['head'])], .0065, 2)
    hand = lambda v: smooth(abs(c.H('hand_l')[0]) - .02, abs(c.H('hand_l')[0]) + .02, np.abs(v[:, 0]))
    def sculpt(v, n):
        w = fbm(v * [1, 1, 1], 5, 4, 3) * .018; fold = np.sin(v[:, 2] * 46 + fbm(v, 6, 3, 2) * 5) * .007 * (1 - hand(v)) + np.sin(np.abs(v[:, 0]) * 52 + fbm(v, 6, 3, 9) * 5) * .006 * (np.abs(v[:, 0]) > .25) * (1 - hand(v)); return (w + fold + .014) * (1 - hand(v)) + fbm(v, 26, 4, 4) * .003
    displace(hi, sculpt); sm = mat_skin('suit', base=(.34, .28, .18), pallor=(.24, .25, .19), deep=(.12, .11, .08), vein=(.03, .04, .03), wound=0, veins=.5, dirt=.8, gloss=.62, wet=.10); paint(hi, sm)
    h1 = join(helmet(hz + [0, 0, .0], 1.06), 'helm'); displace(h1, lambda v, n: fbm(v, 9, 4, 3) * .004); paint(h1, mat_metal('copper', (.55, .27, .13), (.09, .24, .19), (.05, .12, .10), rustiness=.38, rough=.34)); lens = join([sphere(hz + np.array([0, -.005, .085]) + [0, -.168, 0], [.058, .012, .058], 4)]); paint(lens, mat_glow('port', (.03, .05, .05), .0))
    S = c.H('spine_03'); lamp = join([tube([S + [0, -.13, -.06], S + [0, -.24, -.06]], [.07, .085], 24)] + [tube([S + [math.sin(a) * .088, -.245, -.06 + math.cos(a) * .088] for a in np.linspace(0, 6.2832, 25)], .010, 8, cap=False)]); paint(lamp, mat_metal('lampm', (.28, .17, .09), (.03, .09, .07), rustiness=.6)); glow = sphere(S + [0, -.235, -.06], [.072, .02, .072], 3); paint(glow, mat_glow('lampg', (.95, .85, .55), 1.0))
    weed = []
    for i in range(46):
        a = rng.uniform(0, 6.28); zz = rng.choice([S[2] + .22, S[2], c.H('pelvis')[2] + .1, hz[2] + .15]); r = (.24, .16) if zz < hz[2] else (.17, .17); p = np.array([math.sin(a) * r[0], -math.cos(a) * r[1] * .8 + .01, zz]); L = rng.uniform(.4, 1.3); weed.append(tube(spline([p, p + [math.sin(a) * .06, -math.cos(a) * .08, -L * .25], p + [math.sin(a) * .07 + rng.uniform(-.08, .08), -math.cos(a) * .10, -L]], 14), np.linspace(.020, .003, 14), 5, squash=.18))
    for s in 'lr':
        p, q = c.H(f'upperarm_{s}'), c.H(f'hand_{s}')
        for t in np.linspace(.15, .95, 11): x = p + (q - p) * t; L = rng.uniform(.2, .6); o_ = 1 if s == 'l' else -1; weed.append(tube(spline([x + [0, 0, -.03], x + [o_ * L * .42, rng.uniform(-.05, .05), -.07 - L * .10], x + [o_ * L * .92, rng.uniform(-.08, .08), -.08 - L * .22]], 10), np.linspace(.016, .003, 10), 5, squash=.2))
    w = join(weed, 'weed'); paint(w, mat_skin('weed', base=(.06, .075, .03), pallor=(.09, .10, .04), deep=(.025, .03, .012), wound=0, veins=.1, gloss=.22)); z = c.H('pelvis')[2] + .1
    rp = []; pts = [(math.sin(a) * (.235 + .008 * math.sin(7 * a)), .01 - math.cos(a) * .185, z + .012 * a / 6.28 * 3 - .02) for a in np.linspace(0, 6.2832 * 3, 90)]; rp.append(tube(pts, .016, 8)); d = tube(spline([(.1, .2, z), (.14, .28, z - .4), (.05, .30, z - .9), (.12, .42, .03), (.05, 1.0, .02), (.2, 1.8, .02)], 60), .016, 8); rp.append(d); r = join(rp, 'rope'); paint(r, mat_cloth('rope', (.16, .12, .07), (.24, .18, .11), weave=260)); belt = join([(lambda a: xform(sphere((0, 0, 0), [.05, .025, .04], 2), (math.sin(a) * .25, .01 - math.cos(a) * .20, z - .07), (0, 0, a)))(a) for a in np.linspace(0, 6.28, 9)[:-1]]); paint(belt, mat_metal('lead', (.14, .14, .15), rustiness=.3))
    finish(c, [(hi, src, 12000), (h1, 'head', 7000), (lens, 'head', 200), (lamp, 'spine_03', 700), (glow, 'spine_03', 200), (w, src, 6000), (r, 'pelvis', 3000), (belt, 'pelvis', 600)], emis=True)

def abbot():
    c = Creature('abbot'); sp = {'pelvis': (1.7, 1, 1.75), 'spine_01': (2.1, 1.05, 2.3), 'spine_02': (2.05, 1.05, 2.15), 'spine_03': (1.7, 1.1, 1.6), 'neck_01': (1.9, .9, 1.9), 'head': (1.1, 1.1, 1.1)}
    for s in 'lr': sp.update({f'clavicle_{s}': (1.4, 1.45, 1.4), f'upperarm_{s}': (1.6, 1.45, 1.6), f'lowerarm_{s}': (1.5, 1.55, 1.5), f'hand_{s}': (1.5, 1.5, 1.5), f'thigh_{s}': (1.7, .95, 1.7), f'calf_{s}': (1.6, .9, 1.6), f'foot_{s}': (1.5, 1.3, 1.4)}); [sp.update({f'{f}_0{i}_{s}': (1.4, 1.7, 1.4)}) for f in ('index', 'middle', 'ring', 'pinky', 'thumb') for i in (1, 2, 3)]
    c.reshape(sp); hz = c.H('head'); b = c.body(drop=['head']); belly = sphere([0, -.26, c.H('spine_01')[2] + .02], [.36, .30, .36], 4); c.bind(belly, 'spine_01'); hi, src = fuse([b, belly], .0065, 4)
    displace(hi, lambda v, n: fbm(v, 5, 4, 2) * .014 + fbm(v, 26, 4, 3) * .004 + np.maximum(0, fbm(v, 11, 2, 8) - .3) * .06); paint(hi, mat_skin(base=(.42, .34, .27), pallor=(.45, .42, .35), deep=(.27, .08, .07), wound=.45, veins=1.0, dirt=.8, gloss=.4), blood=lambda v: np.exp(-((v[:, 2] - hz[2]) / .12) ** 2) * (np.abs(v[:, 0]) < .3), wound=lambda v: smooth(.2, .5, fbm(v, 3, 3, 5)) * .8)
    # the head is a bell grown over the neck
    prof = [(.0, .52), (.06, .52), (.12, .50), (.155, .45), (.165, .36), (.175, .26), (.20, .14), (.245, .04), (.29, -.02), (.30, -.05), (.275, -.055), (.25, -.02), (.19, .10), (.15, .3), (.0, .42)]; V = []; F = []; seg = 64
    for r, z in prof:
        for i in range(seg): a = i / seg * 6.2832; V.append((math.sin(a) * r, .0 - math.cos(a) * r, z))
    for j in range(len(prof) - 1):
        for i in range(seg): F.append((j * seg + i, j * seg + (i + 1) % seg, (j + 1) * seg + (i + 1) % seg, (j + 1) * seg + i))
    bell = mesh_from('bell', np.array(V) + hz + [0, -.03, -.02], F); mod(bell, 'SUBSURF', levels=2); apply_mods(bell); displace(bell, lambda v, n: fbm(v, 7, 4, 3) * .006 + (np.abs(np.sin((v[:, 2] - hz[2]) * 40)) > .985) * .006 - np.exp(-np.sum(((v - (hz + [.09, -.22, .2])) / [.02, .2, .16]) ** 2, 1)) * .03); paint(bell, mat_metal('bronze', (.32, .22, .11), (.04, .10, .08), (.03, .025, .015), rustiness=.65, rough=.34), blood=lambda v: smooth(.12, -.05, v[:, 2] - hz[2]) * .9)
    ton = tube(spline([hz + [0, -.05, .25], hz + [0, -.12, .02], hz + [.03, -.30, -.12], hz + [-.02, -.36, -.32], hz + [.02, -.33, -.48]], 22), np.r_[np.linspace(.05, .045, 16), np.linspace(.055, .075, 4), [.06, .02]], 14); displace(ton, lambda v, n: fbm(v, 22, 4, 4) * .008); paint(ton, mat_skin('tongue', base=(.40, .10, .09), pallor=(.45, .18, .15), deep=(.2, .02, .02), wound=.4, gloss=.25), blood=lambda v: .3 + 0 * v[:, 0]); fr = join([teeth_arc(hz + [0, -.03, -.06], .255, 34, False, .07, spread=6.1, tilt=0)]); paint(fr, mat_bone('fang', (.5, .4, .24), blood_amt=.9))
    r = thicken(robe(c, hem=.06, flare=1.22, tatter=.7, sleeve_len=.72, folds=13, offs=.05, sim=40), .008); displace(r, lambda v, n: fbm(v, 6, 4, 4) * .010); paint(r, mat_cloth('vestment', (.075, .012, .012), (.13, .035, .022)), blood=lambda v: np.exp(-(v[:, 0] / .2) ** 2) * (v[:, 1] < 0) * .7); st = []
    for sg in (-1, 1): st.append(chain([(sg * .20, -.10, c.H('spine_03')[2] + .22), (sg * .22, -.48, c.H('spine_02')[2]), (sg * .10, -.62, c.H('spine_01')[2] - .02), (0, -.60, c.H('pelvis')[2] - .1)], .085, .011))
    cj = join(st, 'ch'); paint(cj, mat_metal('gold', (.42, .30, .13), rustiness=.45)); finish(c, [(hi, src, 14000), (bell, 'head', 4500), (ton, 'head', 1200), (fr, 'head', 1500), (r, src, 7000), (cj, 'spine_02', 2500)])

def lamprey():
    """a column of drowned arms with a ring mouth; its own spine chain"""
    c = Creature('lamprey'); z0 = np.load(WORK + '/base.npz', allow_pickle=True); bv, bf, bw, bo, bJ = z0['v'], z0['f'], z0['w'], list(z0['order']), z0['J'].item(); c.order = ['root']; c.J = {'root': c.J['root']}; c.w = np.zeros((len(c.v), 1)); n = 9; H = 2.3
    for i in range(n): c.add_bone(f's{i}', 'root' if i == 0 else f's{i-1}', (0, 0, H * i / n), (0, 0, H * (i + 1) / n))
    core = tube([(0.03 * math.sin(z * 4), .03 * math.cos(z * 3), z) for z in np.linspace(-.3, H, 40)], [.17 + .03 * math.sin(i * .8) - .05 * (i / 39) + (.10 * max(0, (i - 34) / 5)) for i in range(40)], 28); AR = [b + '_l' for b in ARM]; k = sum(bw[:, bo.index(b)] for b in AR) > .5; ids = np.nonzero(k)[0]; mp = {int(a): i for i, a in enumerate(ids)}; F = [tuple(mp[int(i)] for i in f) for f in bf if all(int(i) in mp for i in f)]; pa = bJ['upperarm_l']['h']; arms = [core]
    for i in range(22): a = i * 2.4; z = .15 + 1.75 * i / 22; M = np.array(Matrix.Translation((math.sin(a) * .08, -math.cos(a) * .08, z)) @ Matrix.Rotation(a - math.pi / 2, 4, 'Z') @ Matrix.Rotation(rng.uniform(-.9, -.35), 4, 'Y') @ Matrix.Rotation(rng.uniform(-1, 1), 4, 'X') @ Matrix.Scale(rng.uniform(.7, .95), 4) @ Matrix.Translation(-Vector(pa))); arms.append(mesh_from('a', bv[ids] @ M[:3, :3].T + M[:3, 3], F))
    def wt(o):
        z = np.clip(get_v(o.data)[:, 2] / H * n - .5, 0, n - 1.001); i = np.floor(z).astype(int); f = z - i; w = {f's{k}': np.where(i == k, 1 - f, 0) + np.where(i == k - 1, f, 0) for k in range(n)}; return c.bind(o, w)
    for a in arms:
        bm = bmesh.new(); bm.from_mesh(a.data); bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0); bm.to_mesh(a.data); bm.free(); wt(a)
    hi, src = fuse(arms, .0062, 4); displace(hi, lambda v, m: fbm(v, 7, 4, 3) * .012 + fbm(v, 30, 4, 4) * .004 - np.exp(-np.sum(((v - [0, 0, H + .02]) / [.13, .13, .12]) ** 2, 1)) * .20); paint(hi, mat_skin(base=(.26, .29, .26), pallor=(.33, .37, .33), deep=(.12, .09, .09), vein=(.05, .08, .10), wound=.4, veins=1.0, gloss=.28, wet=.08), wound=lambda v: smooth(H - .12, H, v[:, 2])); te = []
    for r, m, L in ((.17, 22, .10), (.13, 18, .08), (.09, 12, .06)):
        for i in range(m): a = i / m * 6.2832 + r * 9; p = np.array([math.sin(a) * r, -math.cos(a) * r, H - .02 - (.17 - r) * .7]); te.append(tube([p, p + [-math.sin(a) * L * .3, math.cos(a) * L * .3, L * .6], p + [-math.sin(a) * L * .9, math.cos(a) * L * .9, L * .8]], [.013, .009, .0008], 6))
    t = join(te, 'teeth'); wt(t); paint(t, mat_bone('teeth', (.5, .44, .3), blood_amt=.7)); finish(c, [(hi, src, 17000), (t, f's{n-1}', 2400)], res=2048)

def raft():
    """boss: a hill of the drowned, holding on to each other. Rises from the cistern."""
    c = Creature('raft'); z0 = np.load(WORK + '/base.npz', allow_pickle=True); bv, bf, bw, bo, bJ = z0['v'], z0['f'], z0['w'], list(z0['order']), z0['J'].item(); c.order = ['root']; c.J = {'root': c.J['root']}; c.w = np.zeros((len(c.v), 1))
    for i in range(6): c.add_bone(f's{i}', 'root' if i == 0 else f's{i-1}', (0, 0, .75 * i), (0, 0, .75 * (i + 1)))
    AR = [b + '_l' for b in ARM]; UP = ['head', 'neck_01', 'spine_03', 'spine_02', 'clavicle_l', 'clavicle_r'] + AR + [b + '_r' for b in ARM]
    def cut(keep, thr=.5): k = sum(bw[:, bo.index(b)] for b in keep) > thr; ids = np.nonzero(k)[0]; mp = {int(a): i for i, a in enumerate(ids)}; return bv[ids], [tuple(mp[int(i)] for i in f) for f in bf if all(int(i) in mp for i in f)]
    A_, U_ = cut(AR), cut(UP); prs = []; hill = tube([(.12 * math.sin(z * 2), .10 * math.cos(z * 2.4), z) for z in np.linspace(-.6, 4.0, 30)], [1.15 - .62 * (i / 29) ** .8 + .10 * math.sin(i * 1.3) for i in range(30)], 36); prs.append(hill); heads = []
    for i in range(26):
        a = i * 2.4 + rng.uniform(-.2, .2); z = .2 + 3.5 * (i / 26); r = 1.15 - .62 * ((z + .6) / 4.6) ** .8 - .12; tilt = rng.uniform(.5, 1.35); M = np.array(Matrix.Translation((math.sin(a) * r, -math.cos(a) * r, z)) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Rotation(tilt, 4, 'X') @ Matrix.Rotation(rng.uniform(-.7, .7), 4, 'Z') @ Matrix.Scale(rng.uniform(.95, 1.25), 4) @ Matrix.Translation((0, 0, -1.2))); prs.append(mesh_from('u', U_[0] @ M[:3, :3].T + M[:3, 3], U_[1])); h = bJ['head']['h'] + [0, -.10, .03]; heads.append(M[:3, :3] @ h + M[:3, 3])
    pa = bJ['upperarm_l']['h']
    for i in range(38): a = i * 2.4 + 1; z = .1 + 3.7 * (i / 38); r = 1.15 - .62 * ((z + .6) / 4.6) ** .8 - .08; M = np.array(Matrix.Translation((math.sin(a) * r, -math.cos(a) * r, z)) @ Matrix.Rotation(a - math.pi / 2, 4, 'Z') @ Matrix.Rotation(rng.uniform(-1.1, .2), 4, 'Y') @ Matrix.Rotation(rng.uniform(-1, 1), 4, 'X') @ Matrix.Scale(rng.uniform(1.1, 1.6), 4) @ Matrix.Translation(-Vector(pa))); prs.append(mesh_from('a', A_[0] @ M[:3, :3].T + M[:3, 3], A_[1]))
    top = import_part('Skull - Realistic', 5.2, 2); xform(top, (0, -.34, 4.2), (.25, 0, 0)); prs.append(top)
    def wt(o): z = np.clip(get_v(o.data)[:, 2] / .75 - .5, 0, 4.999); i = np.floor(z).astype(int); f = z - i; return c.bind(o, {f's{k}': np.where(i == k, 1 - f, 0) + np.where(i == k - 1, f, 0) for k in range(6)})
    for a in prs:
        bm = bmesh.new(); bm.from_mesh(a.data); bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0); bm.to_mesh(a.data); bm.free(); wt(a)
    hi, src = fuse(prs, .013, 3)
    def md(v): m = 0; [None for _ in ()]; 
    def mouths(v):
        m = np.zeros(len(v))
        for p in heads: m = np.maximum(m, np.exp(-np.sum(((v - p) / .036) ** 2, 1)))
        return m
    displace(hi, lambda v, n: fbm(v, 3, 5, 3) * .035 + fbm(v, 14, 4, 5) * .010 - mouths(v) * .07); paint(hi, mat_skin(base=(.27, .30, .27), pallor=(.35, .39, .35), deep=(.13, .10, .10), vein=(.05, .08, .10), wound=.45, veins=.8, dirt=.95, gloss=.32, wet=.08), blood=lambda v: mouths(v) * .6, wound=lambda v: smooth(3.7, 4.2, v[:, 2]) * .5)
    ey = join([sphere((s * .165, -.60, 4.30), .075, 3) for s in (-1, 1)]); paint(ey, mat_glow('deep', (.35, .85, .75), 1.0)); forge_prev = None; finish(c, [(hi, src, 42000), (ey, 's5', 400)], emis=True)

def organist():
    """boss: a player fused into the instrument; six arms, a fan of pipes for a spine"""
    c = Creature('organist'); sp = {'spine_01': (.8, 1.25, .8), 'spine_02': (.9, 1.3, .85), 'spine_03': (1.15, 1.2, 1.0), 'neck_01': (.7, 1.9, .7), 'head': (1.0, 1.05, 1.0), 'pelvis': (1, 1, 1)}
    for s in 'lr': sp.update({f'upperarm_{s}': (.72, 1.7, .72), f'lowerarm_{s}': (.66, 1.8, .66), f'hand_{s}': (1.0, 1.5, .9), f'thigh_{s}': (.8, 1.2, .8), f'calf_{s}': (.75, 1.2, .75)}); [sp.update({f'{f}_0{i}_{s}': (.8, 1.9, .8)}) for f in ('index', 'middle', 'ring', 'pinky', 'thumb') for i in (1, 2, 3)]
    c.reshape(sp); hz = c.H('head'); xs = []
    for k, (dz, ry, rz) in enumerate(((-.08, -.45, .3), (-.24, .35, .2))):
        for s, sg in (('l', 1), ('r', -1)): u = Vector(c.H(f'upperarm_{s}')); M = Matrix.Translation(u + Vector((-sg * .05, .04, dz))) @ Matrix.Rotation(sg * rz, 4, 'Z') @ Matrix.Rotation(sg * ry, 4, 'Y') @ Matrix.Translation(-u); xs.append(extra_arm(c, s, 'spine_03', M, f'_x{k}'))
    b = c.body(drop=['head']); sk = import_part('Skull - Realistic', 1.05, 2); xform(sk, hz + [0, -.03, .09], (.2, 0, 0)); c.bind(sk, 'head'); hi, src = fuse([b, sk] + xs, .0055, 1); S = c.H('spine_03')
    displace(hi, lambda v, n: fbm(v * [1, 1, .3], 24, 4, 3, True) * .005 + fbm(v, 7, 3, 4) * .006 + ribs(v, c, S[2] + .16, S[2] - .28, .014, 8)); paint(hi, mat_skin(base=(.30, .22, .19), pallor=(.36, .31, .28), deep=(.16, .04, .035), wound=.8, veins=.6, dirt=.95, gloss=.38), blood=lambda v: np.exp(-((v[:, 2] - hz[2]) / .1) ** 2) * .7, wound=lambda v: smooth(0, .4, fbm(v, 3, 3, 5))); pp = []
    for i in range(17):
        t = (i - 8) / 8; a = t * 1.05; L = 1.55 - .75 * abs(t) + .08 * (i % 2); r = .055 - .022 * abs(t); p = S + [t * .16, .12, -.22]; d = np.array([math.sin(a), .22, math.cos(a)]); d /= np.linalg.norm(d); q = p + d * L; pp.append(tube([p, p + d * L * .25, q], [r * .5, r, r], 18, cap=False)); pp.append(tube([q - d * .02, q + d * .012], [r * 1.12, r * 1.12], 18, cap=False)); m = p + d * L * .3; pp.append(sphere(m + [0, -r, 0], [r * .7, r * .3, r * .5], 2))
    j = join(pp, 'pipes'); mod(j, 'SOLIDIFY', thickness=.005); apply_mods(j); displace(j, lambda v, n: fbm(v, 9, 3, 3) * .003); paint(j, mat_metal('pipe', (.34, .30, .24), rustiness=.45, rough=.33), blood=lambda v: smooth(S[2] + .3, S[2] - .2, v[:, 2]) * .8); tb = []
    for i in range(18): a = rng.uniform(-1.6, 1.6); p = S + [math.sin(a) * .16, .10, rng.uniform(-.35, .1)]; q = c.H('pelvis') + [math.sin(a) * .12, .10, rng.uniform(-.05, .1)]; tb.append(tube(spline([p, (p + q) / 2 + [math.sin(a) * .14, .16, 0], q], 16), rng.uniform(.008, .018), 7))
    t = join(tb, 'tubes'); paint(t, mat_skin('gut', base=(.24, .06, .05), pallor=(.32, .13, .10), deep=(.09, .01, .01), wound=.3, gloss=.22)); r = thicken(robe(c, hem=.04, flare=1.7, sleeves=False, tatter=.6, neck_z=c.H('spine_01')[2] + .06, sim=28, waist=False), .006); paint(r, mat_cloth('coat', (.02, .016, .018), (.045, .035, .036)), blood=lambda v: np.full(len(v), .25)); finish(c, [(hi, src, 26000), (j, 'spine_03', 6000), (t, 'spine_02', 3000), (r, src, 4000)])

def answerer():
    """the Devil's true shape: a crowned colossus with a door where its chest should be"""
    c = Creature('answerer'); sp = {'pelvis': (1.0, 1, 1), 'spine_01': (.85, 1.15, .85), 'spine_02': (1.15, 1.15, 1.05), 'spine_03': (1.55, 1.2, 1.25), 'neck_01': (.9, 1.3, .9), 'head': (.92, 1, .92)}
    for s in 'lr': sp.update({f'clavicle_{s}': (1.3, 1.4, 1.3), f'upperarm_{s}': (1.05, 1.5, 1.05), f'lowerarm_{s}': (1.0, 1.65, 1.0), f'hand_{s}': (1.3, 1.6, 1.2), f'thigh_{s}': (1.0, 1.3, 1.0), f'calf_{s}': (.9, 1.3, .9), f'foot_{s}': (1.1, 1.3, 1.1)}); [sp.update({f'{f}_0{i}_{s}': (1.1, 1.8, 1.1)}) for f in ('index', 'middle', 'ring', 'pinky', 'thumb') for i in (1, 2, 3)]
    c.reshape(sp); hz = c.H('head'); b = c.body(drop=['head']); sk = import_part('Skull - Realistic', 1.05, 3); xform(sk, hz + [0, -.03, .09], (.12, 0, 0)); c.bind(sk, 'head'); hn = []
    for s in (-1, 1):
        for k, (L, up) in enumerate(((.62, .55), (.42, .15), (.34, .8))): p = hz + [s * (.055 + .012 * k), .01 + .03 * k, .165 - .03 * k]; h = tube(spline([p, p + [s * L * .45, .04, L * .10 * (1 + up)], p + [s * L * .75, .02 - .1 * k, L * (.35 + up * .5)], p + [s * L * .55, -.10, L * (.7 + up * .6)]], 22), np.linspace(.034 - .006 * k, .003, 22) * (1 + .12 * np.sin(np.arange(22) * 2.2)), 12); c.bind(h, 'head'); hn.append(h)
    hi, src = fuse([b, sk] + hn, .005, 1); S = c.H('spine_03'); dc = np.array([0, -.12, S[2] - .02])
    def door(v): x = np.abs(v[:, 0]) / .085; z = (v[:, 2] - dc[2]) / .17; top = np.sqrt(np.maximum(0, 1 - x ** 2)) * .35 + .65; return (x < 1) * (z < top) * (z > -1) * (v[:, 1] < -.02) * 1.0
    displace(hi, lambda v, n: fbm(v, 6, 5, 3, True) * .010 + fbm(v * [1, 1, .3], 26, 4, 5) * .005 + ribs(v, c, S[2] + .18, S[2] - .26, .012, 8) * (1 - door(v))); displace(hi, lambda v, n: np.outer(door(v) * .10, [0, 1, 0])); paint(hi, mat_char(glow=.8, base=(.030, .022, .022))); fm = []
    arch = [dc + [math.sin(a) * .098, -.06, .11 + math.cos(a) * .085] for a in np.linspace(-1.57, 1.57, 17)]; pts = [dc + [-.098, -.06, -.18]] + arch + [dc + [.098, -.06, -.18]]; fm.append(tube(pts, .016, 8)); fm += [tube([dc + [s * .135, -.03, -.20], dc + [s * .125, -.05, .2], dc + [0, -.06, .30]], [.012, .014, .010], 8) for s in (-1, 1)]; f = join(fm, 'frame'); displace(f, lambda v, n: fbm(v, 30, 3, 3) * .003); paint(f, mat_bone('doorframe', (.45, .36, .24), blood_amt=.6)); g = mesh_from('glow', [dc + [-.09, .01, -.17], dc + [.09, .01, -.17], dc + [.09, .01, .19], dc + [-.09, .01, .19]], [(0, 1, 2, 3)]); paint(g, mat_glow('dg', (1, .55, .2), 1.0)); eyes = join([sphere(hz + [s * .033, -.10, .10], .014, 2) for s in (-1, 1)]); paint(eyes, mat_glow('ember', (1, .6, .25), 1.0))
    r = thicken(robe(c, hem=.02, flare=1.6, sleeves=False, tatter=.9, neck_z=c.H('spine_01')[2] + .05, sim=30, waist=False, offs=.02), .005); paint(r, mat_cloth('pall', (.012, .010, .012), (.035, .026, .028))); finish(c, [(hi, src, 30000), (f, 'spine_03', 1500), (g, 'spine_03', 10), (eyes, 'head', 300), (r, src, 4500)], emis=True)

def anselm():
    c = Creature('anselm'); sp = {b: (.9, .97, .88) for b in ('spine_01', 'spine_02', 'pelvis', 'spine_03')}; sp.update({'neck_01': (.72, 1.05, .75), 'head': (.96, 1.02, .97)}); [sp.update({f'upperarm_{s}': (.78, 1, .78), f'lowerarm_{s}': (.75, 1, .75), f'hand_{s}': (.9, 1.05, .85)}) for s in 'lr']; c.reshape(sp); hz = c.H('head'); hi, src = fuse([c.body()], .0038, 0)
    def sculpt(v, n): f = np.exp(-np.sum(((v - (hz + [0, -.05, .09])) / [.09, .10, .12]) ** 2, 1)); ck = sum(np.exp(-np.sum(((v - (hz + [s * .052, -.065, .055])) / [.016, .04, .026]) ** 2, 1)) for s in (-1, 1)); return fbm(v * [1, 1, 3.0], 34, 4, 3, True) * .0022 * f - ck * .011 + fbm(v, 9, 3, 2) * .002
    displace(hi, sculpt); paint(hi, mat_skin(base=(.47, .34, .26), pallor=(.50, .42, .34), deep=(.30, .15, .11), vein=(.25, .20, .24), wound=0, veins=.35, dirt=.6, gloss=.52)); bl = thicken(band([hz + [math.sin(a) * .1045, -.056 - math.cos(a) * .1115, .112 + .006 * math.sin(3 * a)] for a in np.linspace(0, 6.2832, 48, endpoint=False)], .044), .004); displace(bl, lambda v, n: fbm(v * [1, 1, 3], 30, 3, 2) * .003); paint(bl, mat_cloth('blind', (.22, .19, .15), (.30, .26, .20)), blood=lambda v: np.maximum(*[np.exp(-np.sum(((v - (hz + [s * .034, -.165, .108])) / .018) ** 2, 1)) for s in (-1, 1)]) * .9); brd = []
    for i in range(130): a = rng.uniform(-1.15, 1.15); p = hz + [math.sin(a) * .058, -.055 - math.cos(a) * .046, rng.uniform(-.002, .035)]; L = rng.uniform(.10, .22); brd.append(tube([p, p + [math.sin(a) * .015, -.022, -L * .4], p + [math.sin(a) * .004 + rng.uniform(-.012, .012), -.02, -L]], [.0045, .0035, .0006], 4))
    bj = join(brd, 'beard'); paint(bj, mat_cloth('beard', (.32, .30, .27), (.48, .46, .42), weave=2000)); r = thicken(robe(c, hem=.06, flare=1.3, tatter=.25, sleeve_len=.92, folds=11), .006); paint(r, mat_cloth('habit', (.075, .055, .038), (.12, .09, .062))); cw = cowl(c, r=.15); v = get_v(cw.data); bm = bmesh.new(); bm.from_mesh(cw.data); bmesh.ops.delete(bm, geom=[x for x in bm.verts if x.co.z > hz[2] + .015], context='VERTS'); bm.to_mesh(cw.data); bm.free(); thicken(cw, .01); paint(cw, mat_cloth('cowl', (.07, .05, .035), (.11, .085, .058))); z = c.H('pelvis')[2] + .09; rp = join([tube([(math.sin(a) * .20, .01 - math.cos(a) * .155, z) for a in np.linspace(0, 6.2832, 41)], .013, 8, cap=False), tube(spline([(.05, -.17, z), (.06, -.20, z - .2), (.05, -.19, z - .5)], 16), .011, 8)]); paint(rp, mat_cloth('rope', (.30, .25, .16), (.38, .32, .22), weave=240)); keys = chain([(-.15, -.13, z), (-.17, -.17, z - .15), (-.12, -.19, z - .22)], .035, .005); paint(keys, mat_metal('keys', rustiness=.4)); finish(c, [(hi, src, 14000), (bl, 'head', 500), (bj, 'head', 3500), (r, src, 6500), (cw, 'spine_03', 1200), (rp, 'pelvis', 1000), (keys, 'pelvis', 600)])

def maud():
    c = Creature('maud'); sp = {'spine_03': (.80, .97, .84), 'spine_02': (.84, .97, .86), 'spine_01': (.86, .95, .88), 'pelvis': (.98, .97, .98), 'neck_01': (.72, 1.02, .74), 'head': (.92, .95, .93)}; [sp.update({f'clavicle_{s}': (.85, .86, .85), f'upperarm_{s}': (.80, .94, .80), f'lowerarm_{s}': (.80, .94, .80), f'hand_{s}': (.88, .95, .88), f'thigh_{s}': (.95, .95, .95), f'calf_{s}': (.88, .95, .88)}) for s in 'lr']; c.reshape(sp); hz = c.H('head'); hi, src = fuse([c.body()], .0038, 2)
    displace(hi, lambda v, n: fbm(v, 12, 3, 2) * .0012); paint(hi, mat_skin(base=(.48, .34, .26), pallor=(.52, .42, .35), deep=(.32, .16, .12), wound=0, veins=.15, dirt=.7, gloss=.5)); ve = sphere(hz + [0, .008, .085], [.108, .125, .145], 5); bm = bmesh.new(); bm.from_mesh(ve.data); bmesh.ops.delete(bm, geom=[x for x in bm.verts if (x.co.y < hz[1] - .055 and abs(x.co.x) < .066 and x.co.z < hz[2] + .165) or x.co.z < hz[2] - .04], context='VERTS'); bm.to_mesh(ve.data); bm.free(); thicken(ve, .008); paint(ve, mat_cloth('coif', (.30, .27, .23), (.42, .38, .32))); vl = cowl(c, r=.142); bm = bmesh.new(); bm.from_mesh(vl.data); bmesh.ops.delete(bm, geom=[x for x in bm.verts if x.co.y < hz[1] - .03], context='VERTS'); bm.to_mesh(vl.data); bm.free(); displace(vl, lambda v, n: fbm(v * [1, 1, .4], 18, 3, 4) * .008); thicken(vl, .005); paint(vl, mat_cloth('veil', (.018, .018, .022), (.04, .04, .046))); eyes = join([sphere(hz + [s * .030, -.139, .104], .0130, 2) for s in (-1, 1)]); paint(eyes, mat_eye('eyes', (.55, .52, .48)))
    r = thicken(robe(c, hem=.05, flare=1.4, tatter=.1, sleeve_len=.66, folds=12), .005); paint(r, mat_cloth('habit', (.022, .022, .027), (.05, .05, .057))); z = c.H('pelvis')[2]; V = []; F = []; q = get_v(r.data)
    for j in range(26):
        zz = c.H('spine_03')[2] + .06 - j / 25 * (c.H('spine_03')[2] - .32); w = .13 if zz > z + .1 else .20
        for i in range(15): x = (i / 14 * 2 - 1) * w; s = q[(np.abs(q[:, 2] - zz) < .03) & (np.abs(q[:, 0] - x) < .03)]; y = (s[:, 1].min() if len(s) else -.2) - .012; V.append((x, y, zz))
    for j in range(25):
        for i in range(14): k = j * 15 + i; F.append((k, k + 15, k + 16, k + 1))
    ap = mesh_from('apron', V, F); mod(ap, 'SMOOTH', factor=.5, iterations=4); apply_mods(ap); thicken(ap, .008); paint(ap, mat_cloth('leather', (.09, .045, .022), (.15, .08, .04), weave=2200), blood=lambda v: smooth(.2, .5, fbm(v, 5, 3, 4)) * .35); finish(c, [(hi, src, 13000), (eyes, 'head', 300), (ve, 'head', 1400), (vl, 'head', 1400), (r, src, 6500), (ap, src, 1200)])

def diver():
    """Callum's own shape, worn by something else"""
    c = Creature('diver'); hz = c.H('head'); hi, src = fuse([c.body(drop=['head'])], .0045, 1); hv = lambda v: smooth(abs(c.H('hand_l')[0]) - .02, abs(c.H('hand_l')[0]) + .01, np.abs(v[:, 0]))
    displace(hi, lambda v, n: (fbm(v, 8, 4, 3) * .006 + np.sin(v[:, 2] * 70 + fbm(v, 7, 3, 2) * 5) * .003 + .010) * (1 - hv(v)))
    paint(hi, mat_skin('drysuit', base=(.030, .034, .040), pallor=(.045, .05, .055), deep=(.014, .015, .018), vein=(.02, .02, .025), wound=0, veins=.1, dirt=.7, gloss=.42, wet=.14)); hd = Creature.body(c); v = get_v(hd.data); bm = bmesh.new(); bm.from_mesh(hd.data); bmesh.ops.delete(bm, geom=[x for x in bm.verts if x.co.z < c.H('neck_01')[2] - .01], context='VERTS'); bm.to_mesh(hd.data); bm.free(); mod(hd, 'SUBSURF', levels=1); apply_mods(hd)
    displace(hd, lambda v, n: fbm(v, 10, 3, 2) * .0014 - sum(np.exp(-np.sum(((v - (hz + [s * .032, -.158, .108])) / [.017, .03, .012]) ** 2, 1)) for s in (-1, 1)) * .012); paint(hd, mat_skin('face', base=(.36, .33, .30), pallor=(.42, .42, .40), deep=(.20, .15, .16), vein=(.12, .12, .18), wound=.0, veins=.6, dirt=.8, gloss=.62, wet=.0)); hsrc = hd.copy(); hsrc.data = hd.data.copy(); link(hsrc); eyes = join([sphere(hz + [s * .032, -.143, .108], .0140, 3) for s in (-1, 1)]); paint(eyes, mat_eye('eyes', (.03, .03, .035)))
    hr = []
    for i in range(420): a = rng.uniform(0, 6.28); e = rng.uniform(.25, 1.35); d = np.array([math.cos(e) * math.sin(a), -math.cos(e) * math.cos(a), math.sin(e)]); 
    st = join([tube(spline([(s * .09, -.02, c.H('neck_01')[2]), (s * .12, -.14, 1.36), (s * .13, -.13, 1.15), (s * .12, -.10, 1.02)], 14), .018, 8, squash=.3) for s in (-1, 1)] + [tube([(math.sin(a) * .19, .012 - math.cos(a) * .15, 1.03) for a in np.linspace(0, 6.2832, 33)], .02, 8, squash=.35, cap=False)] + [tube([(0, .20, 1.02), (0, .20, 1.48), (0, .17, 1.53)], [.085, .085, .03], 24)]); paint(st, mat_metal('rig', (.16, .15, .12), rustiness=.4)); finish(c, [(hi, src, 10000), (hd, hsrc, 9000), (eyes, 'head', 300), (st, 'spine_03', 2500)])

def arms():
    """first person: drysuit sleeves, rubber cuffs, bare working hands, wedding ring, dive watch"""
    c = Creature('arms'); c.reshape({**{f'hand_{s}': (1.04, 1, 1.06) for s in 'lr'}}); lx = lambda v: np.abs(v[:, 0]); el = abs(c.H('lowerarm_l')[0]); wr = abs(c.H('hand_l')[0]); sh = abs(c.H('upperarm_l')[0])
    bd = c.body(sub=3); bm = bmesh.new(); bm.from_mesh(bd.data); bmesh.ops.delete(bm, geom=[x for x in bm.verts if abs(x.co.x) < sh + .02], context='VERTS'); bm.to_mesh(bd.data); bm.free(); src = bd.copy(); src.data = bd.data.copy(); link(src)
    hn = bd.copy(); hn.data = bd.data.copy(); link(hn); bm = bmesh.new(); bm.from_mesh(hn.data); bmesh.ops.delete(bm, geom=[x for x in bm.verts if abs(x.co.x) < wr - .055], context='VERTS'); bm.to_mesh(hn.data); bm.free(); mod(hn, 'SUBSURF', levels=1); apply_mods(hn); displace(hn, lambda v, n: fbm(v, 60, 4, 3, True) * .0007 + fbm(v, 20, 3, 5) * .0008); paint(hn, mat_skin('hand', base=(.50, .34, .26), pallor=(.55, .42, .35), deep=(.34, .15, .12), vein=(.24, .19, .24), blood=(.07, .006, .004), wound=.10, veins=.25, dirt=.9, gloss=.56), blood=lambda v: smooth(.2, .7, fbm(v, 9, 4, 8)) * .42)
    sl = bd; bm = bmesh.new(); bm.from_mesh(sl.data); bmesh.ops.delete(bm, geom=[x for x in bm.verts if abs(x.co.x) > wr - .012], context='VERTS'); bm.to_mesh(sl.data); bm.free(); mod(sl, 'SUBSURF', levels=2); apply_mods(sl)
    def fold(v, n): x = lx(v); w = np.exp(-((x - el) / .075) ** 2) + .45 * np.exp(-((x - wr + .06) / .03) ** 2) + .25; return .0125 + w * (np.sin(x * 190 + fbm(v, 9, 3, 2) * 7) * .0036) + fbm(v, 15, 4, 4) * .005 - smooth(wr - .042, wr - .02, x) * .006
    displace(sl, fold); paint(sl, mat_cloth('sleeve', (.018, .021, .025), (.040, .044, .050), weave=1500), blood=lambda v: smooth(.1, .6, fbm(v, 6, 3, 9)) * .35)
    rings = []; HJ = {s: c.H(f'hand_{s}') for s in 'lr'}
    def ringat(s, d, r0, r1, pad): sg = 1 if s == 'l' else -1; q = c.v[(np.abs(c.v[:, 0] - sg * (wr - d)) < .010)]; cy, cz = (q[:, 1].min() + q[:, 1].max()) / 2, (q[:, 2].min() + q[:, 2].max()) / 2; ry, rz = (q[:, 1].max() - q[:, 1].min()) / 2 + pad, (q[:, 2].max() - q[:, 2].min()) / 2 + pad; return tube([(sg * (wr - d), cy + math.cos(a) * ry, cz + math.sin(a) * rz) for a in np.linspace(0, 6.2832, 41)], r0, 10, squash=r1, cap=False), (sg * (wr - d), cy, cz + rz)
    cu = join([ringat(s, d, .0052, 1.0, .006)[0] for s in 'lr' for d in (.014, .023, .032)]); paint(cu, mat_metal('cuff', (.02, .02, .022), (.03, .025, .02), (.01, .01, .01), rustiness=.1, rough=.7)); wa, wp = ringat('l', .085, .012, .22, .018); face = tube([np.array(wp) + [0, 0, -.004], np.array(wp) + [0, 0, .010]], .0215, 28); dial = tube([np.array(wp) + [0, 0, .010], np.array(wp) + [0, 0, .0108]], .0175, 24); wt = join([wa, face]); paint(wt, mat_metal('watch', (.12, .115, .10), rustiness=.3)); paint(dial, mat_glow('dial', (.35, .75, .45), .5))
    q = c.v[(np.abs(c.v[:, 0] - (c.H('ring_01_l')[0] + .022)) < .006) & (np.linalg.norm(c.v[:, 1:] - c.H('ring_01_l')[1:], axis=1) < .014)]; cc = q.mean(0) if len(q) else c.H('ring_01_l') + [.022, 0, 0]; rg = tube([cc + [0, math.cos(a) * .0112, math.sin(a) * .0112] for a in np.linspace(0, 6.2832, 25)], .0022, 8, cap=False); paint(rg, mat_metal('ring', (.75, .55, .22), rustiness=0, rough=.25)); finish(c, [(hn, src, 16000), (sl, src, 9000), (cu, src, 2400), (wt, 'lowerarm_l', 1200), (dial, 'lowerarm_l', 80), (rg, 'ring_01_l', 300)], emis=True, ao_samples=24)

if __name__ == '__main__':
    os.makedirs(WORK + '/prev', exist_ok=True); build_base()
    for n in sys.argv[sys.argv.index('--') + 1:]:
        forge._MATS.clear(); globals()[n]()
