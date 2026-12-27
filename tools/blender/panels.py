"""Tileable baked wall panels: 'bonewall' (stacked skulls and femurs) and 'biomech' (ribs, vertebrae, cable, bone and metal)."""
import sys, os, math; sys.path.insert(0, os.path.dirname(__file__))
from forge import *
import forge
S = 2.0
def wrap(objs):
    """duplicate everything that crosses the tile edge"""
    o = join(objs, 'HI'); v = get_v(o.data); out = [o]
    for dx in (-S, 0, S):
        for dz in (-S, 0, S):
            if dx or dz: d = o.copy(); d.data = o.data.copy(); link(d); w = v + [dx, 0, dz]; set_v(d.data, w); bm = bmesh.new(); bm.from_mesh(d.data); bmesh.ops.delete(bm, geom=[x for x in bm.verts if abs(x.co.x) > 1.12 or abs(x.co.z) > 1.12], context='VERTS'); bm.to_mesh(d.data); bm.free(); out.append(d)
    return out
def bonewall():
    sk = import_part('Skull - Realistic', 1.0); mod(sk, 'DECIMATE', ratio=min(1, 5000 / max(1, len(sk.data.polygons)))); apply_mods(sk); v0 = get_v(sk.data); v0 = v0 - (v0.min(0) + v0.max(0)) / 2; H = v0[:, 2].max() - v0[:, 2].min(); k = .225 / H; objs = []; W = (v0[:, 0].max() - v0[:, 0].min()) * k; row = 0; z = -1.0
    lay = ['s', 'f', 'f', 's', 'f', 'f', 's', 'f', 'f']; hs = {'s': .2222, 'f': .2222}
    for ty in lay:
        z0 = z; z += S / 9
        if ty == 's':
            n = 12
            for i in range(n): d = sk.copy(); d.data = sk.data.copy(); link(d); a = rng.uniform(-.35, .35); b = rng.uniform(-.15, .2); w = v0 * k * rng.uniform(.92, 1.06); w = w @ np.array(Matrix.Rotation(a, 3, 'Z')) @ np.array(Matrix.Rotation(b, 3, 'X')); set_v(d.data, w + [-1 + (i + .5 + .5 * (row % 2)) * S / n + rng.uniform(-.01, .01), -.03 + rng.uniform(-.02, .02), z0 + S / 18]); objs.append(d)
        else:
            m = 20
            for r2 in range(3):
                for i in range(m):
                    x = -1 + (i + .5 * (r2 % 2) + rng.uniform(-.1, .1)) * S / m; zz = z0 + (r2 + .5) * S / 27 + rng.uniform(-.006, .006); y = rng.uniform(-.045, .01); r = rng.uniform(.026, .034); e = [join([sphere((x - .016, y, zz), [r * .8, r, r * .95], 3), sphere((x + .018, y + .005, zz - .004), [r * .75, r * .95, r * .85], 3)])]; objs += e
        row += 1
    bpy.data.objects.remove(sk, do_unlink=True); objs = wrap(objs); mt = mat_bone('b', (.44, .37, .26), (.07, .038, .02), .1); [paint(o, mt) for o in objs]; return objs, (.05, .032, .022)
def biomech():
    objs = []; bone = mat_bone('bone', (.20, .17, .13), (.03, .02, .014), .15); met = mat_metal('met', (.17, .155, .15), (.075, .032, .02), (.014, .012, .012), rustiness=.45, rough=.34); fl = mat_skin('fl', base=(.24, .075, .062), pallor=(.28, .14, .11), deep=(.13, .02, .02), wound=.2, veins=1.0, gloss=.32)
    def spine(x, n=14, w=.075):
        for i in range(n): z = -1 + (i + .5) * S / n; o = join([sphere((x, -.045, z), [w * .72, .055, S / n * .40], 3), sphere((x, -.105, z - .01), [w * .20, .05, S / n * .30], 3)] + [tube(spline([(x + s * w * .4, -.05, z), (x + s * w * 1.1, -.06, z + .015), (x + s * w * 1.55, -.015, z + .05)], 7), np.linspace(.020, .007, 7), 8) for s in (-1, 1)]); paint(o, bone); objs.append(o)
    spine(-.62); spine(.38)
    for x0, x1 in ((-.62, .38), (.38, 1.38)):
        for i in range(12): z = -1 + (i + .5) * S / 12; c = (x0 + x1) / 2; o = tube(spline([(x0 + .06, -.02, z + .03), (x0 + .20, -.11, z + .02), (c, -.055 - .03 * math.sin(i * 2.1), z - .04), (x1 - .20, -.11, z + .02), (x1 - .06, -.02, z + .03)], 26), .021 + .006 * np.sin(np.linspace(0, math.pi, 26)), 10); paint(o, met if i % 3 else bone); objs.append(o)
    for i in range(16): x = rng.uniform(-1, 1); f = rng.integers(1, 3); p = rng.uniform(0, 6.28); r = rng.uniform(.010, .026); zz = np.linspace(-1.0, 1.0, 70); o = tube([(x + .07 * math.sin(f * math.pi * z + p), .015 + .02 * math.sin(f * math.pi * z + p * 2), z) for z in zz], r * (1 + .12 * np.sin(zz * math.pi * 22)), 10, cap=False); paint(o, met if i % 2 else fl); objs.append(o)
    for cx, cz, r in ((-.12, .35, .15), (.88, -.45, .19), (-.12, -.62, .10)):
        for q in range(4): o = tube([(cx + math.cos(a) * r * (1 - q * .2), -.10 + q * .035, cz + math.sin(a) * r * (1 - q * .2)) for a in np.linspace(0, 2 * math.pi, 41)], r * .17 * (1 - q * .12), 10, cap=False); displace(o, lambda v, n: fbm(v, 26, 3, 3) * .010); paint(o, fl); objs.append(o)
        for a in np.linspace(0, 2 * math.pi, 13)[:-1]: o = tube([(cx + math.cos(a) * r * 1.0, -.10, cz + math.sin(a) * r), (cx + math.cos(a) * r * .55, -.075, cz + math.sin(a) * r * .55)], [.014, .002], 7); paint(o, bone); objs.append(o)
    ms = {}
    for o in objs: ms.setdefault(o.data.materials[0].name, []).append(o)
    out = []
    for g in ms.values(): out += wrap(g)
    return out, (.02, .012, .011)
def build(name):
    reset(); forge._MATS.clear(); objs, back = globals()[name](); n = 160; g = np.linspace(-1.1, 1.1, n); V = [(x, .055, z) for z in g for x in g]; F = [(j * n + i, j * n + i + 1, (j + 1) * n + i + 1, (j + 1) * n + i) for j in range(n - 1) for i in range(n - 1)]; bk = mesh_from('back', V, F); paint(bk, mat_skin('mort', base=tuple(x * 2 for x in back), pallor=tuple(x * 2.6 for x in back), deep=back, wound=0, veins=.2, gloss=.7)); hi = join(objs + [bk], 'HI')
    pl = mesh_from('low', [(-1, 0, -1), (1, 0, -1), (1, 0, 1), (-1, 0, 1)], [(0, 1, 2, 3)], False); uv = pl.data.uv_layers.new(name='UVMap'); [setattr(uv.data[i], 'uv', q) for i, q in enumerate(((0, 0), (1, 0), (1, 1), (0, 1)))]
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.use_denoising = False; b = sc.render.bake; b.use_selected_to_active = True; b.cage_extrusion = .35; b.max_ray_distance = .7; b.margin = 0; m = bpy.data.materials.new('low'); m.use_nodes = True; pl.data.materials.append(m); tn = m.node_tree.nodes.new('ShaderNodeTexImage'); m.node_tree.nodes.active = tn; imgs = {}; mats = [x for x in forge._MATS if x.m.name in hi.data.materials]; active(pl); hi.select_set(True); bpy.context.view_layer.objects.active = pl
    for ch, sp in (('color', 4), ('orm', 4), ('normal', 2), ('ao', 20)):
        r = 2048 if ch in ('color', 'normal') else 1024; im = bpy.data.images.new(ch, r, r); im.colorspace_settings.name = 'sRGB' if ch == 'color' else 'Non-Color'; tn.image = im; sc.cycles.samples = sp; [x.use(ch if ch != 'ao' else 'normal') for x in mats]; bpy.ops.object.bake(type={'normal': 'NORMAL', 'ao': 'AO'}.get(ch, 'EMIT')); imgs[ch] = im
    px = lambda im: (lambda a: (im.pixels.foreach_get(a), a.reshape(im.size[1], im.size[0], 4))[1])(np.empty(im.size[0] * im.size[1] * 4, np.float32)); orm = px(imgs['orm']); orm[..., 0] = px(imgs['ao'])[..., 0]; imgs['orm'].pixels.foreach_set(orm.ravel())
    for ch, s in (('color', 'diff'), ('normal', 'nor'), ('orm', 'arm')): im = imgs[ch]; im.filepath_raw = f'{WORK}/{name}_{s}.png'; im.file_format = 'PNG'; im.save()
    print('DONE', name)
for n in sys.argv[sys.argv.index('--') + 1:]: build(n)
