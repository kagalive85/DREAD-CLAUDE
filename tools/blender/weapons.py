"""DREAD weapon forge. Barrel points +Y, up is +Z. Each weapon keeps named moving parts and a 'hell' overlay grown by the forge."""
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
from forge import *
import forge
OUT = '/home/user/DREAD-CLAUDE/game/assets/weapons'
M = {}
def edge_metal(name, col, wear=(.62, .60, .56), rust=(.12, .045, .02), rough=.36, rustiness=.25, metal=1.0, wear_amt=.9):
    m = Mat(name); n1 = m.noise(26, 8, .65, .6); n2 = m.noise(150, 5, .7); sc = m.noise(90, 3, .5, 0, stretch=(1, .06, 1)); bev = m.n('ShaderNodeBevel'); bev.samples = 6; bev.inputs[0].default_value = .0022; geo = m.n('ShaderNodeNewGeometry'); d = m.n('ShaderNodeVectorMath', operation='DOT_PRODUCT'); m.t.links.new(bev.outputs[0], d.inputs[0]); m.t.links.new(geo.outputs['Normal'], d.inputs[1])
    ed = m.ramp(m.math('SUBTRACT', 1.0, d.outputs['Value']), .015, .16); ao = m.ramp(m.ao(.012), .35, .95, 1, 0); w = m.mul(m.mul(ed, m.ramp(n1, .32, .6)), wear_amt); w = m.mul(w, m.math('SUBTRACT', 1.0, ao)); w = m.math('MAXIMUM', w, m.mul(m.ramp(sc, .68, .74), .5)); rm = m.ramp(m.add(n1, m.mul(ao, .4)), .74 - rustiness * .4, .86 - rustiness * .3)
    c = m.mix(m.ramp(n2, .3, .7), col, tuple(x * .72 for x in col)); c = m.mix(w, c, wear); c = m.mix(rm, c, m.mix(m.ramp(n2, .4, .6), rust, tuple(x * .4 for x in rust))); c = m.mix(m.mul(ao, .7), c, (.006, .005, .005)); r = m.add(m.math('MULTIPLY_ADD', rm, .4, rough), m.mul(m.add(n1, -.5), .28)); r = m.math('SUBTRACT', r, m.mul(w, .10))
    return m.finish(c, r, m.mul(m.math('SUBTRACT', 1.0, m.mul(rm, .85)), metal), m.add(m.mul(n2, .25), m.add(m.mul(rm, .8), m.mul(w, -.5))), 0.0, .35, .0006)
def wood(name, col=(.17, .062, .024), dark=(.035, .012, .006), axis=(9, .9, 9)):
    m = Mat(name); g = m.noise(22, 8, .6, 1.6, stretch=axis); f = m.noise(260, 4, .6, 0, stretch=(1, .05, 1)); n = m.noise(18, 5, .6); ao = m.ramp(m.ao(.015), .35, .95, 1, 0); c = m.mix(m.ramp(g, .3, .7), col, dark); c = m.mix(m.mul(m.ramp(f, .45, .7), .5), c, dark); c = m.mix(m.mul(m.ramp(n, .55, .8), .55), c, (.02, .008, .005)); c = m.mix(m.mul(ao, .8), c, (.008, .004, .003)); return m.finish(c, m.add(.42, m.mul(m.add(n, -.4), .5)), 0.0, m.add(m.mul(f, .7), m.mul(g, .6)), 0.0, .4, .0005)
def leather(name, col=(.06, .03, .016)): m = Mat(name); v = m.voro(420); n = m.noise(30, 6, .6); return m.finish(m.mix(m.ramp(n, .3, .7), col, tuple(x * .4 for x in col)), m.add(.55, m.mul(m.add(n, -.5), .4)), 0.0, m.add(m.mul(v, -.8), m.mul(n, .5)), 0.0, .5, .0006)
def flesh(name): m = mat_skin(name, base=(.45, .10, .07), pallor=(.50, .20, .14), deep=(.22, .02, .02), vein=(.10, .02, .06), wound=.7, veins=1.0, gloss=.26, wet=.05); return m
def glow(name, col=(1, .32, .06)): m = Mat(name); n = m.noise(60, 5, .7, 1); return m.finish(m.mix(m.ramp(n, .3, .7), col, tuple(x * .4 for x in col)), .5, 0.0, 0.0, m.ramp(n, .2, .55, .35, 1), 0, .001)
def wax(name): m = Mat(name); n = m.noise(40, 5, .6); return m.finish(m.mix(m.ramp(n, .3, .7), (.42, .34, .22), (.30, .21, .12)), .38, 0.0, m.mul(n, .5), 0.0, .3, .001)
def mats():
    M.clear(); M.update(steel=edge_metal('steel', (.055, .057, .062)), dark=edge_metal('dark', (.020, .021, .023), (.40, .38, .36), rough=.44), brass=edge_metal('brass', (.36, .22, .085), (.75, .55, .28), (.05, .09, .06), .30, .35), bright=edge_metal('bright', (.34, .33, .31), (.7, .68, .64), rough=.26, rustiness=.15), copper=edge_metal('copper', (.30, .13, .065), (.62, .34, .2), (.04, .11, .085), .33, .55), wood=wood('wood'), leather=leather('leather'), rope=mat_cloth('rope', (.18, .13, .075), (.26, .20, .12), weave=700), bone=mat_bone('bone', (.52, .43, .28), blood_amt=.55), flesh=flesh('flesh'), glow=glow('glow'), wax=wax('wax'), glass=mat_glow('glass', (.05, .06, .05), 0.0))
def P(o, mt, part='body', bev=0, seg=2, sharp=.6):
    if bev: m = mod(o, 'BEVEL', width=bev, segments=seg, limit_method='ANGLE', angle_limit=.5); m.harden_normals = False
    if o.modifiers: apply_mods(o)
    o['part'] = part; bl = None; n = len(o.data.vertices); o.data.materials.clear(); o.data.materials.append(M[mt].m); o.data.polygons.foreach_set('material_index', [0] * len(o.data.polygons)); o.data.polygons.foreach_set('use_smooth', [True] * len(o.data.polygons)); active(o); bpy.ops.object.shade_smooth_by_angle(angle=sharp)
    if o.modifiers: apply_mods(o)
    for a in ('blood', 'wound', 'cavity'): setattr_f(o, a, np.zeros(n) if a != 'blood' or part[:4] != 'hell' else np.full(n, .22))
    return o
def box(c, s, mt, part='body', bev=.0015, rot=(0, 0, 0), **k): bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; set_v(o.data, get_v(o.data) * np.array(s)); xform(o, c, rot); return P(o, mt, part, bev, **k)
def rod(pts, r, mt, part='body', seg=20, cap=True, **k): return P(tube(pts, r, seg, cap=cap), mt, part, **k)
def cyl(y0, y1, r, z, mt, part='body', x=0, seg=28, bev=.001, hollow=0):
    if hollow: pr = [(hollow, y0), (r, y0), (r, y1), (hollow, y1)]; return lathe(pr + [pr[0]], z, mt, part, x, seg, bev)
    return P(tube([(x, y0, z), (x, y1, z)], r, seg), mt, part, bev)
def lathe(prof, z, mt, part='body', x=0, seg=32, bev=0):
    V = []; F = []; n = len(prof)
    for r, y in prof:
        for i in range(seg): a = i / seg * 2 * math.pi; V.append((x + math.cos(a) * r, y, z + math.sin(a) * r))
    for j in range(n - 1):
        for i in range(seg): F.append((j * seg + i, (j + 1) * seg + i, (j + 1) * seg + (i + 1) % seg, j * seg + (i + 1) % seg))
    o = mesh_from('l', V, F); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); return P(o, mt, part, bev)
def prof(yz, w, mt, part='body', bev=.002, x=0, taper=None, holes=(), **k):
    """extrude a side profile (y,z polygon) to width w"""
    c = bpy.data.curves.new('p', 'CURVE'); c.dimensions = '2D'; c.fill_mode = 'BOTH'; c.extrude = w / 2 - bev; c.bevel_depth = bev; c.bevel_resolution = 2
    for loop in (yz,) + tuple(holes):
        s = c.splines.new('POLY'); s.points.add(len(loop) - 1); s.use_cyclic_u = True
        for q, (y, z) in zip(s.points, loop): q.co = (y, z, 0, 1)
    o = link(bpy.data.objects.new('p', c)); active(o); bpy.ops.object.convert(target='MESH'); o = bpy.context.object; v = get_v(o.data); v = np.stack([v[:, 2] + x, v[:, 0], v[:, 1]], 1)
    if taper: v[:, 0] *= taper(v[:, 1], v[:, 2])
    set_v(o.data, v); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); return P(o, mt, part, 0, **k)
def curve2(ctrl, n=40): p = spline([(y, z, 0) for y, z in ctrl], n); return [(a, b) for a, b, _ in p]
def screws(pts, r=.003, mt='steel', part='body'):
    for x, y, z in pts: s = 1 if x > 0 else -1; P(tube([(x - s * .002, y, z), (x + s * .0014, y, z)], r, 12), mt, part, .0004)
def grip(y, z, h=.10, mt='wood', w=.030, part='body', lean=.28): b = [(y + .022, z), (y + .018 - h * lean * .5, z - h * .5), (y + .020 - h * lean, z - h), (y - .026 - h * lean, z - h), (y - .030 - h * lean * .45, z - h * .5), (y - .026, z)]; return prof(curve2(b + [b[0]], 44), w, mt, part, .008)
def guard(y0, y1, z, d=.03, part='body'): rod(spline([(0, y0, z), (0, y0 + .004, z - d), (0, (y0 + y1) / 2, z - d - .004), (0, y1 - .004, z - d), (0, y1, z)], 24), .0025, 'steel', part, 8); rod(spline([(0, (y0 + y1) / 2 - .004, z + .004), (0, (y0 + y1) / 2 + .002, z - .010), (0, (y0 + y1) / 2 + .010, z - .024)], 10), .0028, 'bright', 'trigger', 8)
def spikes(pts, L, r=.006, part='hell'):
    for p, d in pts: p = np.array(p, float); d = np.array(d, float); d /= np.linalg.norm(d); l = L * rng.uniform(.6, 1.3); b = np.cross(d, [1, .3, .2]) * rng.uniform(-.3, .3); rod(spline([p, p + d * l * .5 + b * l * .3, p + d * l + b * l], 9), np.linspace(r, .0004, 9), 'bone', part, 7)
def tendons(p0, p1, n, spread, r=.004, part='hell', mt='flesh'):
    p0, p1 = np.array(p0, float), np.array(p1, float); d = p1 - p0
    for i in range(n): a = i / n * 6.28 + rng.uniform(-.3, .3); w = np.array([math.cos(a), 0, math.sin(a)]) * spread; tw = rng.uniform(.6, 1.6); rod(spline([p0 + w, p0 + d * .33 + np.array([math.cos(a + tw), 0, math.sin(a + tw)]) * spread * rng.uniform(1.0, 1.35), p0 + d * .66 + np.array([math.cos(a + 2 * tw), 0, math.sin(a + 2 * tw)]) * spread * rng.uniform(1.0, 1.35), p1 + w * .9], 22), r * rng.uniform(.6, 1.3) * (1 + .35 * np.sin(np.linspace(0, 9, 22) + i)), mt, part, 7)
def ribcage(y0, y1, n, rx, rz, z, part='hell', r=.0055):
    for i in range(n): y = y0 + (y1 - y0) * i / (n - 1); k = 1 + .10 * math.sin(i * 1.7); rod([(math.sin(a) * rx * k, y + .010 * math.cos(a), z + math.cos(a) * rz * k) for a in np.linspace(.35, 5.93, 22)], r * (1 - .35 * np.abs(np.linspace(-1, 1, 22)) ** 2), 'bone', part, 7)
def eye(p, r, part='hell'): o = P(sphere(p, r, 3), 'glow', part); rod([np.array(p) + np.array([math.cos(a) * r * .95, math.sin(a) * r * .95, r * .25]) for a in np.linspace(0, 6.283, 17)], r * .28, 'flesh', part, 7, cap=False); return o

def pistol():
    # only the hellforged growth: the gun itself is the Poly Haven service pistol
    ribcage(.00, .075, 5, .021, .022, .064, r=.0034); tendons((0, -.04, .066), (0, .12, .062), 6, .017, .0028); spikes([((s * .014, y, .078), (s * .5, .35, 1)) for s in (-1, 1) for y in (-.03, .0, .03, .06)], .026, .0035); eye((0, -.050, .078), .0085); rod(spline([(0, .13, .058), (0, .165, .060), (0, .178, .060)], 8), [.011, .013, .013, .014, .015, .016, .015, .012], 'bone', 'hell', 14); tendons((0, -.03, .02), (0, -.045, -.045), 5, .018, .003)
def shotgun():
    cyl(-.02, .56, .0125, .062, 'dark', hollow=.0098); cyl(.03, .50, .0125, .030, 'dark'); cyl(.50, .515, .0145, .030, 'steel'); box((0, .505, .046), (.012, .016, .05), 'steel'); rod([(0, .548, .074), (0, .548, .082)], .0028, 'brass')
    prof([(-.17, .078), (.035, .078), (.045, .070), (.045, .014), (-.10, .010), (-.17, .030)], .038, 'steel', bev=.004); box((.0165, -.045, .056), (.009, .078, .024), 'bright', 'bolt', .002); box((0, -.055, .0125), (.022, .085, .006), 'dark'); screws([(s * .0195, y, z) for s in (-1, 1) for y, z in ((-.14, .05), (-.02, .028), (.02, .064))])
    prof(curve2([(-.165, .076), (-.21, .066), (-.25, .040), (-.36, .052), (-.52, .058), (-.525, -.055), (-.50, -.075), (-.36, -.030), (-.27, -.024), (-.24, -.040), (-.212, -.034), (-.20, .002), (-.168, .022)], 60), .040, 'wood', bev=.013); box((0, -.530, -.010), (.038, .012, .125), 'leather', bev=.004); guard(-.165, -.085, .012, .032)
    ys = np.linspace(.12, .31, 40); lathe([(.0145, .118)] + [(.0235 + .0018 * (1 if i % 4 < 2 else -1), y) for i, y in enumerate(ys)] + [(.0145, .312)], .034, 'wood', 'pump')
    for i in range(4): cyl(-.135 + i * .024, -.135 + i * .024 + .058, .0098, .098, 'leather', x=.0, seg=14) if False else None
    for i in range(5): P(tube([(-.026, -.13 + i * .023, .030), (-.026, -.13 + i * .023, .078)], .0092, 16), 'copper', 'body', .0008); P(tube([(-.026, -.13 + i * .023, .024), (-.026, -.13 + i * .023, .036)], .0100, 16), 'brass', 'body', .0008)
    box((-.021, -.084, .052), (.006, .125, .030), 'leather', bev=.002)
    ribcage(.12, .40, 9, .034, .040, .046, r=.006); tendons((0, -.12, .06), (0, .50, .05), 9, .028, .0048); spikes([((s * .02, y, .082), (s * .6, .5, 1)) for s in (-1, 1) for y in np.linspace(-.12, .45, 9)], .055, .0062); jaw = import_part('Jaw - Realistic', 1.25); v = get_v(jaw.data); xform(jaw, (0, .555, .058), (0, 0, math.pi), 1.0); P(jaw, 'bone', 'hell'); eye((0, -.10, .088), .014); eye((.022, .02, .06), .008); eye((-.024, .06, .045), .007)
def carbine():
    prof([(-.17, .070), (.20, .070), (.215, .062), (.215, .026), (.10, .020), (.06, -.004), (-.09, -.004), (-.17, .012)], .036, 'steel', bev=.004); box((.0185, .02, .046), (.004, .075, .016), 'dark', bev=.001); box((.026, .035, .054), (.018, .010, .010), 'bright', 'bolt', .002); cyl(.20, .47, .0095, .050, 'dark', hollow=.006); cyl(.21, .40, .0195, .050, 'dark', hollow=.0165)
    for y in np.linspace(.235, .375, 6):
        for a in np.linspace(0, 6.283, 7)[:-1]: d = np.array([math.cos(a), 0, math.sin(a)]); P(tube([np.array([0, y, .05]) + d * .0186, np.array([0, y, .05]) + d * .0202], .0052, 12), 'glass')
    cyl(.455, .505, .0135, .050, 'steel', hollow=.0068); prof([(.44, .058), (.452, .058), (.452, .092), (.444, .092)], .004, 'steel', bev=.0008); prof([(-.12, .068), (-.09, .068), (-.09, .088), (-.115, .084)], .016, 'steel', bev=.001); prof(curve2([(.105, .024), (.21, .026), (.33, .030), (.345, .036), (.33, .008), (.21, -.002), (.11, .000)], 40), .038, 'wood', bev=.010)
    mg = [(.02, .0), (.078, .0), (.086, -.06), (.102, -.12), (.124, -.168), (.066, -.186), (.044, -.13), (.028, -.07)]; prof(mg, .022, 'dark', 'mag', .003)
    for i in range(3): t = -.045 - i * .042; prof([(.030 - t * .10 + i * .003, t), (.085 - t * .10 + i * .006, t), (.086 - t * .11 + i * .006, t - .005), (.031 - t * .11 + i * .003, t - .005)], .0245, 'dark', 'mag', .001)
    grip(-.095, .004, .105); guard(-.075, .012, -.002, .032); prof(curve2([(-.165, .066), (-.24, .058), (-.40, .056), (-.42, .050), (-.425, -.055), (-.40, -.068), (-.26, .002), (-.165, .014)], 50), .034, 'wood', bev=.010); box((0, -.428, -.004), (.034, .010, .115), 'steel', bev=.003); screws([(s * .0185, y, .04) for s in (-1, 1) for y in (-.14, -.05, .12, .18)])
    ribcage(.12, .40, 8, .030, .033, .044, r=.0050); tendons((0, -.15, .05), (0, .46, .05), 8, .025, .0042); spikes([((0, y, .072), (rng.uniform(-.5, .5), .6, 1)) for y in np.linspace(-.13, .40, 12)], .045, .0052); eye((0, -.04, .080), .012); spikes([((math.cos(a) * .013, .50, .05 + math.sin(a) * .013), (math.cos(a) * .4, 1, math.sin(a) * .4)) for a in np.linspace(0, 6.28, 8)[:-1]], .05, .005)
def harpoon():
    cyl(-.16, .52, .0185, .048, 'copper', hollow=.0125); cyl(-.14, .34, .024, .000, 'brass'); lathe([(0, .372), (.012, .368), (.021, .355), (.024, .335)], .0, 'brass'); lathe([(0, -.172), (.014, -.168), (.022, -.155), (.024, -.138)], .0, 'brass')
    for y in (-.10, .06, .22, .33): box((0, y, .024), (.052, .014, .092), 'dark', bev=.004); screws([(s * .026, y, .024) for s in (-1, 1)], .0035, 'brass')
    grip(-.06, -.022, .10, 'leather', .034); guard(-.045, .03, -.024, .032); prof(curve2([(-.155, .066), (-.22, .058), (-.30, .050), (-.31, -.03), (-.295, -.05), (-.20, -.014), (-.155, -.020)], 40), .036, 'wood', bev=.011); lathe([(0, -.075), (.021, -.073), (.022, -.052), (.018, -.048), (0, -.048)], .0, 'brass', x=0); o = P(tube([(-.026, .02, .052), (-.044, .02, .052)], .021, 28), 'brass', 'body', .002); P(tube([(-.0435, .02, .052), (-.0455, .02, .052)], .0175, 28), 'glass', 'gauge'); rod(spline([(0, .34, .02), (.03, .30, .03), (.034, .14, .03), (.02, -.05, .02)], 24), .0045, 'copper', 'body', 8)
    rod([(.0, -.05, .048), (0, .60, .048)], .0055, 'bright', 'spear', 12); V = lathe([(.0055, .59), (.0105, .60), (.011, .615), (0, .69)], .048, 'bright', 'spear', seg=4)
    for a in (0, 2.09, 4.19): d = np.array([math.cos(a), 0, math.sin(a)]); rod([np.array([0, .628, .048]) + d * .006, np.array([0, .595, .048]) + d * .020, np.array([0, .570, .048]) + d * .026], [.0032, .0026, .0004], 'bright', 'spear', 6)
    pts = [(math.cos(a) * .031, .10 + .0052 * a / 1.0 * .5, .000 + math.sin(a) * .034) for a in np.linspace(0, 6.283 * 8, 190)]; rod(pts, .0042, 'rope', 'body', 6); ribcage(-.08, .46, 11, .036, .050, .026, r=.0062); tendons((0, -.15, .03), (0, .52, .045), 9, .031, .0050); spikes([((s * .016, .50, .048), (s * 1, .8, .3)) for s in (-1, 1)] + [((0, .5, .066), (0, .7, 1)), ((0, .5, .03), (0, .7, -1))], .13, .010); eye((.0, -.02, .074), .013); rod([(0, .10, .048), (0, .56, .048)], .009, 'glow', 'hell', 10)
def revolver():
    prof(curve2([(-.065, .064), (-.02, .078), (.075, .078), (.082, .070), (.082, .016), (.02, .004), (-.03, .004), (-.055, .020)], 44), .026, 'steel', bev=.004); bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=.0165, depth=.20, rotation=(math.pi / 2, math.pi / 8, 0)); o = bpy.context.object; bpy.ops.object.transform_apply(rotation=True); set_v(o.data, get_v(o.data) + [0, .180, .060]); P(o, 'steel', 'body', .001); cyl(.278, .2815, .0068, .060, 'glass'); prof([(.09, .044), (.265, .044), (.270, .034), (.10, .030)], .014, 'steel', bev=.002); rod([(0, .12, .038), (0, .28, .038)], .004, 'bright', 'body', 10); prof([(.255, .076), (.275, .076), (.272, .092), (.262, .092)], .0036, 'steel', bev=.0006)
    cy = lathe([(0, .004), (.022, .004), (.0245, .008), (.0245, .062), (.022, .066), (0, .066)], .046, 'dark', 'cylinder', seg=48)
    for i in range(6): a = i / 6 * 6.283; P(tube([(math.cos(a) * .0145, -.0005, .046 + math.sin(a) * .0145), (math.cos(a) * .0145, .0045, .046 + math.sin(a) * .0145)], .0062, 14), 'brass', 'cylinder', .0005); P(tube([(math.cos(a) * .0145, .064, .046 + math.sin(a) * .0145), (math.cos(a) * .0145, .0668, .046 + math.sin(a) * .0145)], .0052, 14), 'glass', 'cylinder'); b = a + .5236; P(tube([(math.cos(b) * .0265, .022, .046 + math.sin(b) * .0265), (math.cos(b) * .0265, .068, .046 + math.sin(b) * .0265)], .0056, 12), 'steel', 'cylinder', .001)
    prof(curve2([(-.052, .058), (-.044, .072), (-.056, .096), (-.070, .098), (-.062, .080), (-.066, .060)], 24), .008, 'steel', 'hammer', .002); prof(curve2([(-.030, .030), (-.028, .0), (-.040, -.045), (-.056, -.088), (-.096, -.088), (-.092, -.045), (-.076, .010), (-.062, .055), (-.046, .052)], 46), .030, 'wood', bev=.010); guard(-.024, .034, .006, .030); x = box((.0142, .03, .064), (.002, .020, .003), 'brass', bev=.0005); box((.0142, .034, .064), (.002, .003, .012), 'brass', bev=.0005)
    ribcage(.10, .27, 7, .022, .026, .054, r=.0042); tendons((0, -.04, .05), (0, .27, .055), 7, .020, .0036); spikes([((0, y, .078), (rng.uniform(-.4, .4), .3, 1)) for y in np.linspace(.0, .26, 8)], .05, .0052); spikes([((s * .012, .27, .06), (s * .7, 1, .3)) for s in (-1, 1)], .07, .007); eye((0, -.02, .084), .010)
def censer():
    lathe([(.030, .10), (.040, .105), (.043, .13), (.040, .15), (.040, .34), (.045, .355), (.046, .385), (.040, .395), (.034, .395), (.034, .11)], .046, 'brass', 'barrel', seg=40)
    for i in range(8): a = i / 8 * 6.283; d = np.array([math.cos(a), 0, math.sin(a)]); rod(spline([np.array([0, .16, .046]) + d * .0415, np.array([0, .20, .046]) + (np.array([math.cos(a + .39), 0, math.sin(a + .39)])) * .043, np.array([0, .245, .046]) + d * .0415, np.array([0, .29, .046]) + (np.array([math.cos(a - .39), 0, math.sin(a - .39)])) * .043, np.array([0, .335, .046]) + d * .0415], 22), .0024, 'bright', 'barrel', 6)
    for y in (.155, .245, .335): lathe([(.041, y - .005), (.0445, y - .003), (.0445, y + .003), (.041, y + .005)], .046, 'steel', 'barrel', seg=40)
    prof([(-.13, .078), (.04, .092), (.105, .084), (.105, .000), (.06, -.012), (-.09, -.006), (-.13, .020)], .046, 'steel', bev=.006); lathe([(0, -.02), (.034, -.018), (.036, .0), (.036, .06), (.034, .078), (0, .08)], .046, 'brass', 'cylinder', seg=36); grip(-.085, .002, .105, 'wood', .034); guard(-.065, .01, -.008, .032); prof(curve2([(-.125, .074), (-.20, .064), (-.36, .062), (-.37, -.04), (-.345, -.055), (-.21, -.004), (-.125, .016)], 40), .036, 'wood', bev=.011); lathe([(.0, .16), (.018, .17), (.024, .20), (.022, .26), (.016, .29), (0, .295)], -.006, 'wood', 'body', seg=24)
    ch = chain([(.028, .36, .01), (.05, .28, -.045), (.045, .12, -.05), (.028, .02, -.005)], .024, .0024); P(ch, 'bright'); box((0, .37, .096), (.004, .004, .022), 'brass', bev=.0006); box((0, .37, .098), (.015, .004, .004), 'brass', bev=.0006)
    ribcage(.12, .36, 8, .052, .054, .046, r=.0068); tendons((0, -.10, .05), (0, .38, .046), 9, .046, .0052); spikes([((math.cos(a) * .044, .39, .046 + math.sin(a) * .044), (math.cos(a), .8, math.sin(a))) for a in np.linspace(0, 6.28, 11)[:-1]], .075, .008); rod([(0, .33, .046), (0, .36, .046)], .033, 'glow', 'hell', 24); eye((0, .03, .100), .015)
def vigil():
    lathe([(0, -.13), (.030, -.128), (.046, -.115), (.050, -.09), (.050, .06), (.046, .085), (.030, .098), (.016, .10)], .020, 'copper', seg=40)
    for y in (-.09, -.015, .06): lathe([(.050, y - .006), (.054, y - .003), (.054, y + .003), (.050, y + .006)], .020, 'brass', seg=40)
    cyl(.09, .40, .013, .020, 'dark'); lathe([(.013, .38), (.026, .40), (.030, .43), (.026, .47), (.021, .475), (.021, .42), (.013, .39)], .020, 'brass'); rod(spline([(0, .02, .072), (0, .10, .085), (0, .24, .070), (0, .36, .048)], 24), .006, 'copper', 'body', 10); lathe([(0, .008), (.014, .010), (.014, .030), (0, .032)], .078, 'brass')
    grip(-.075, -.020, .10, 'leather', .034); guard(-.055, .02, -.030, .030); rod(spline([(0, .20, .006), (0, .22, -.03), (0, .21, -.075)], 12), .013, 'wood', 'body', 16); prof(curve2([(-.12, .050), (-.20, .046), (-.30, .046), (-.31, -.02), (-.29, -.035), (-.19, .0), (-.12, -.006)], 36), .034, 'wood', bev=.010)
    for i, (x, y, h) in enumerate(((-.018, .425, .05), (.016, .435, .065), (0, .405, .042))): P(tube([(x, y, .046), (x, y, .046 + h)], [.009, .0075], 14), 'wax', 'body', .001); rod([(x, y, .046 + h), (x, y, .053 + h)], .001, 'dark', 'body', 5)
    for i in range(12): a = rng.uniform(.3, 2.8); y = rng.uniform(.395, .45); p = np.array([math.cos(a) * .030, y, .020 + math.sin(a) * .030]); rod(spline([p, p + [math.cos(a) * .003, 0, -.012], p + [math.cos(a) * .002, 0, -.03]], 8), [.003, .0032, .003, .0028, .003, .0035, .0038, .002], 'wax', 'body', 7)
    ribcage(-.10, .07, 6, .060, .062, .020, r=.0068); tendons((0, -.12, .02), (0, .42, .022), 8, .030, .0055); spikes([((math.cos(a) * .024, .46, .02 + math.sin(a) * .024), (math.cos(a) * .7, 1, math.sin(a) * .7)) for a in np.linspace(0, 6.28, 8)[:-1]], .07, .007); eye((0, -.04, .076), .016)
def choir():
    for i, (x, L) in enumerate(((-.052, .36), (-.026, .46), (0, .54), (.026, .46), (.052, .36))):
        r = .0125 + .0015 * (2 - abs(i - 2)); z = .050 + .010 * (2 - abs(i - 2)); lathe([(.004, .06), (r, .10), (r, L), (r * 1.18, L + .004), (r * 1.18, L + .012), (r * .82, L + .012), (r * .82, .12)], z, 'bright', x=x, seg=24); box((x, .135, z + r * .82), (r * 1.1, .016, .006), 'dark', bev=.001); prof([(.115, z + r * .9), (.128, z + r * .9), (.128, z + r * 1.35), (.120, z + r * 1.3)], r * 1.3, 'brass', x=x, bev=.0008)
    prof(curve2([(-.10, .085), (.0, .095), (.09, .090), (.10, .04), (.07, .0), (-.06, -.004), (-.11, .03)], 40), .125, 'wood', bev=.012); prof([(.03, .100), (.05, .100), (.05, .018), (.03, .018)], .135, 'brass', bev=.003)
    for i in range(7): t = i / 6; box((0, -.13 - t * .10, .040), (.105 - .03 * abs(math.sin(i * 1.57)), .010, .085 - .02 * (i % 2)), 'leather', 'bellows', .003)
    box((0, -.245, .040), (.110, .014, .092), 'wood', 'bellows', .004); grip(-.055, .0, .10, 'wood', .034); guard(-.035, .035, -.002, .030)
    for i in range(9): box((-.044 + i * .011, -.060, .094), (.0092, .050, .008), 'bone' if i % 2 == 0 else 'dark', 'keys', .0015)
    sk = import_part('Skull - Realistic', .62); _m = sk.modifiers.new('d', 'DECIMATE'); _m.ratio = min(1.0, 16000 / max(len(sk.data.polygons), 1)); bpy.context.view_layer.objects.active = sk; bpy.ops.object.modifier_apply(modifier='d'); xform(sk, (0, .085, .115), (.5, 0, math.pi)); P(sk, 'bone', 'body'); ribcage(.14, .40, 7, .078, .040, .058, r=.0062); tendons((0, -.10, .05), (0, .42, .058), 12, .055, .0052); spikes([((x, L + .01, .06), (x * 3, 1, .5)) for x, L in ((-.052, .36), (-.026, .46), (0, .54), (.026, .46), (.052, .36))], .11, .008); eye((-.045, .02, .100), .011); eye((.045, .02, .100), .011); rod([(0, .13, .058), (0, .44, .070)], .010, 'glow', 'hell', 10)
def bomb():
    lathe([(0, -.045), (.014, -.044), (.032, -.030), (.040, 0), (.032, .030), (.014, .044), (.012, .055), (.008, .060), (0, .060)], 0, 'brass', seg=28)
    for i in range(8): a = i / 8 * 6.283; P(sphere((math.cos(a) * .038, 0, math.sin(a) * .038), [.006, .010, .006], 2), 'glow')
    rod([(math.cos(a) * .008, .066 + math.sin(a) * .008, 0) for a in np.linspace(0, 6.283, 13)], .002, 'bright', 'body', 6, cap=False)
def knife():
    prof(curve2([(.0, -.010), (.12, -.013), (.175, -.004), (.20, .012), (.16, .014), (.0, .014)], 40), .0052, 'bright', bev=.0016); 
    for i in range(8): y = .02 + i * .010; prof([(y, .012), (y + .008, .012), (y + .005, .0185)], .0036, 'bright', bev=.0004)
    box((0, -.004, .002), (.018, .010, .048), 'brass', bev=.003); cyl(-.115, -.006, .0125, .002, 'leather'); [lathe([(.0125, y - .003), (.0142, y), (.0125, y + .003)], .002, 'leather') for y in np.linspace(-.105, -.02, 8)]; lathe([(0, -.132), (.012, -.130), (.0155, -.120), (.013, -.112), (0, -.112)], .002, 'brass')
def lantern():
    """storm lantern carried in the left hand; origin at the handle"""
    lz = lambda pr, mt, **k: (lambda o: (set_v(o.data, get_v(o.data)[:, [0, 2, 1]]), o.data.flip_normals(), o)[2])(lathe(pr, 0, mt, **k))
    lz([(0, -.30), (.055, -.30), (.060, -.292), (.060, -.262), (.048, -.252), (.028, -.250), (.028, -.240), (0, -.240)], 'dark', seg=36); lz([(.040, -.115), (.050, -.110), (.050, -.100), (.030, -.080), (.020, -.062), (.012, -.058), (0, -.058)], 'dark', seg=36); lz([(.036, -.248), (.044, -.215), (.046, -.18), (.044, -.145), (.038, -.115)], 'glass', part='glass', seg=36); lz([(0, -.238), (.007, -.236), (.013, -.215), (.010, -.190), (.004, -.168), (0, -.160)], 'glow', part='flame', seg=16)
    for a in np.linspace(0, 6.283, 5)[:-1] + .785: d = np.array([math.cos(a), math.sin(a), 0]); rod([d * .055 + [0, 0, -.265], d * .056 + [0, 0, -.18], d * .049 + [0, 0, -.105]], .0026, 'steel', 'body', 8)
    for z in (-.215, -.145): rod([(math.cos(a) * .0565, math.sin(a) * .0565, z) for a in np.linspace(0, 6.283, 33)], .0018, 'steel', 'body', 6, cap=False)
    rod(spline([(-.050, 0, -.108), (-.060, 0, -.06), (-.036, 0, -.006), (0, 0, .0), (.036, 0, -.006), (.060, 0, -.06), (.050, 0, -.108)], 36), .0028, 'bright', 'body', 8); P(tube([(-.03, 0, 0), (.03, 0, 0)], .0075, 14), 'wood', 'body', .001)

def dec(o, tris):
    nt = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if nt > tris: mod(o, 'DECIMATE', ratio=tris / nt); apply_mods(o)
    return o
def bones():
    """ossuary stock: skull, femur, pelvis fragment, ribs; parts laid out apart then recentred in game"""
    sk = dec(import_part('Skull - Realistic', 1.0), 1500); v = get_v(sk.data); set_v(sk.data, v - (v.min(0) + v.max(0)) / 2); P(sk, 'bone', 'skull')
    f = tube(spline([(.5, 0, -.22), (.508, .004, -.10), (.5, .008, .05), (.496, .0, .20)], 14), [.017, .013, .0125, .012, .012, .012, .012, .012, .012, .012, .0125, .013, .015, .017], 9); h = sphere((.474, 0, .225), .023, 2); g = sphere((.515, 0, .212), [.017, .015, .022], 2); k1 = sphere((.484, 0, -.226), [.020, .026, .022], 2); k2 = sphere((.518, 0, -.226), [.020, .026, .022], 2); P(dec(join([f, h, g, k1, k2]), 420), 'bone', 'femur')
    for i in range(5): rod([(1 + math.sin(a) * (.12 - i * .008), -math.cos(a) * (.085 - i * .005), i * .034 - math.sin(a * .5) * .03) for a in np.linspace(.35, 5.93, 13)], .0052, 'bone', 'ribs', 5)
    rod([(1, .085, z) for z in np.linspace(-.05, .20, 9)], [.014, .011] * 4 + [.014], 'bone', 'ribs', 7)
def thurible():
    """a saint's skull hung in smoke"""
    sk = dec(import_part('Skull - Realistic', 1.9), 5000); v = get_v(sk.data); set_v(sk.data, v - (v.min(0) + v.max(0)) / 2 + [0, 0, .02]); P(sk, 'bone', 'body'); lz = lambda pr, mt, **k: (lambda o: (set_v(o.data, get_v(o.data)[:, [0, 2, 1]]), o.data.flip_normals(), o)[2])(lathe(pr, 0, mt, **k))
    lz([(0, -.36), (.03, -.34), (.05, -.30), (.17, -.24), (.235, -.13), (.225, -.10), (.20, -.13), (.14, -.21), (0, -.25)], 'brass', seg=40); lz([(.255, .10), (.262, .118), (.255, .136), (.232, .118), (.255, .10)], 'brass', seg=48); lz([(0, .40), (.03, .385), (.05, .35), (.13, .30), (.165, .235), (.155, .225), (.12, .28), (0, .33)], 'brass', seg=40)
    for i in range(14): a = i / 14 * 6.283; d = np.array([math.cos(a), math.sin(a), 0]); rod([d * .25 + [0, 0, .118], d * .33 + [0, 0, .135]], [.008, .0008], 'bright', 'body', 6); rod([d * .262 + [0, 0, .11], d * .275 + [0, 0, .06]], .003, 'dark', 'body', 5) if i % 2 else None
    for i in range(3): a = i / 3 * 6.283 + .5; d = np.array([math.cos(a), math.sin(a), 0]); P(chain([d * .23 + [0, 0, -.12], d * .275 + [0, 0, .05], d * .16 + [0, 0, .24], [0, 0, .43]], .05, .006), 'brass'); P(chain([d * .16 + [0, 0, -.24], d * .19 + [0, 0, -.5], d * .15 + [0, 0, -.85 - .1 * i]], .045, .005), 'dark')
    for s in (-1, 1): P(sphere((s * .062, -.115, .05), .026, 3), 'glow')
    for i in range(16): a = rng.uniform(0, 6.28); r_ = rng.uniform(.02, .15); P(sphere((math.cos(a) * r_, math.sin(a) * r_, -.21 + r_ * .35), rng.uniform(.015, .032), 2), 'glow')
    rod([(math.cos(a) * .035, 0, .455 + math.sin(a) * .035) for a in np.linspace(0, 6.283, 17)], .007, 'brass', 'body', 7, cap=False)
def gibs():
    """wet pieces"""
    for i in range(6):
        q = sphere((i * .5, 0, 0), [rng.uniform(.035, .075), rng.uniform(.03, .06), rng.uniform(.03, .055)], 4); displace(q, lambda v, n: fbm(v, 26, 4, i + 3) * .022 + fbm(v, 60, 3, i + 9, True) * .008); P(dec(q, 420), 'flesh', f'chunk{i}'); rod(spline([(i * .5 - .04, .01, 0), (i * .5 + .02, 0, .02), (i * .5 + .085, .0, .035)], 8), [.012, .011, .011, .011, .011, .012, .014, .011], 'bone', f'chunk{i}', 7) if i % 2 else None
    rod(spline([(4, 0, 0), (4.1, .08, .02), (4.0, .16, 0), (3.88, .1, .03), (3.95, -.05, 0), (4.15, -.1, .02), (4.25, .05, .0)], 44), .017, 'flesh', 'gut', 8); [rod([(5 + math.sin(a) * (.12 - i * .006), -math.cos(a) * .09, i * .035) for a in np.linspace(.35, 5.93, 15)], .006, 'bone', 'ribs', 5) for i in range(5)]; q = sphere((5, .03, .07), [.09, .05, .10], 4); displace(q, lambda v, n: fbm(v, 18, 4, 5) * .03); P(dec(q, 700), 'flesh', 'ribs')
    c = sphere((6, 0, 0), [.052, .052, .022], 4); displace(c, lambda v, n: fbm(v, 34, 4, 12) * .016); P(dec(c, 500), 'flesh', 'stump'); rod([(6, 0, 0), (6, 0, .05)], [.014, .012], 'bone', 'stump', 8)
def casings():
    lathe([(0, 0), (.0050, 0), (.0050, .001), (.0044, .0016), (.0047, .003), (.0047, .019), (.0041, .019), (.0041, .004), (0, .004)], 0, 'brass', 'brass', 0, 14); lathe([(0, 0), (.0118, 0), (.0118, .0015), (.0104, .002), (.0104, .016), (.0102, .016)], 0, 'brass', 'shell', .1, 14); lathe([(.0102, .016), (.0102, .058), (.0088, .060), (.0088, .02), (0, .02)], 0, 'copper', 'shell', .1, 14); lathe([(0, 0), (.0070, 0), (.0070, .0016), (.0062, .0022), (.0062, .024), (.0055, .024), (.0055, .004), (0, .004)], 0, 'brass', 'big', .2, 14)
    lathe([(0, -.05), (.018, -.045), (.030, -.03), (.036, 0), (.030, .03), (.016, .045), (0, .05)], 0, 'brass', 'grenade', .4, 24); [P(sphere((.4 + math.cos(a) * .034, 0, math.sin(a) * .034), [.005, .009, .005], 2), 'glow', 'grenade') for a in np.linspace(0, 6.28, 9)[:-1]]

def build(name):
    reset(); forge._MATS.clear(); mats(); globals()[name](); objs = [o for o in bpy.data.objects if o.type == 'MESH']; parts = []
    for o in objs:
        p = o.get('part', 'body'); parts.append(p)
        g = o.data.attributes.new('part', 'INT', 'FACE'); u = sorted({x.get('part', 'body') for x in objs}); g.data.foreach_set('value', [u.index(p)] * len(o.data.polygons))
    names = sorted(set(parts)); o = join(objs, name); mod(o, 'TRIANGULATE', keep_custom_normals=True) if False else None; active(o)
    while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
    o.data.uv_layers.new(name='UVMap'); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.0015, area_weight=.2); bpy.ops.uv.pack_islands(margin=.002, rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.use_denoising = False; sc.render.bake.use_selected_to_active = False; sc.render.bake.margin = 6; res = 1024 if os.environ.get('FAST') else 2048; imgs = {}; mats_ = [x for x in forge._MATS if x.m.name in o.data.materials]; tn = [(x, x.t.nodes.new('ShaderNodeTexImage')) for x in mats_]
    for x, t in tn: x.t.nodes.active = t
    for ch in ('color', 'orm', 'normal', 'emis', 'ao'):
        r = res if ch in ('color', 'normal') else res // 2; im = bpy.data.images.new(ch, r, r); im.colorspace_settings.name = 'sRGB' if ch == 'color' else 'Non-Color'; sc.cycles.samples = {'ao': 10, 'normal': 1}.get(ch, 4)
        for x, t in tn: t.image = im; x.use(ch if ch != 'ao' else 'normal')
        bpy.ops.object.bake(type={'normal': 'NORMAL', 'ao': 'AO'}.get(ch, 'EMIT')); imgs[ch] = im
    def px(im): a = np.empty(im.size[0] * im.size[1] * 4, np.float32); im.pixels.foreach_get(a); return a.reshape(im.size[1], im.size[0], 4)
    orm = px(imgs['orm']); orm[..., 0] = px(imgs['ao'])[..., 0]; imgs['orm'].pixels.foreach_set(orm.ravel()); pass; os.makedirs(WORK + '/tex', exist_ok=True); os.makedirs(OUT, exist_ok=True)
    for ch, s in (('color', 'col'), ('normal', 'nor'), ('orm', 'orm'), ('emis', 'emi')): im = imgs[ch]; im.filepath_raw = f'{WORK}/tex/{name}_{s}.png'; im.file_format = 'PNG'; im.save()
    bm = bpy.data.materials.new(name); o.data.materials.clear(); o.data.materials.append(bm); o.data.polygons.foreach_set('material_index', [0] * len(o.data.polygons)); pid = np.empty(len(o.data.polygons), np.int32); o.data.attributes['part'].data.foreach_get('value', pid); outs = []
    if name == 'lantern': pass
    for i, n in enumerate(names):
        d = o.copy(); d.data = o.data.copy(); link(d); d.name = n if n != name else n + '_'; b2 = bmesh.new(); b2.from_mesh(d.data); b2.faces.ensure_lookup_table(); bmesh.ops.delete(b2, geom=[f for f in b2.faces if pid[f.index] != i], context='FACES'); b2.to_mesh(d.data); b2.free()
        for a in ('blood', 'wound', 'cavity', 'part'):
            if a in d.data.attributes: d.data.attributes.remove(d.data.attributes[a])
        outs.append(d)
    for a in ('blood', 'wound', 'cavity', 'part'):
        if a in o.data.attributes: o.data.attributes.remove(o.data.attributes[a])
    if name == 'pistol':
        before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=DL + '/ph/mdl/service_pistol/service_pistol.gltf'); new = [x for x in set(bpy.data.objects) - before if x.type == 'MESH']; ren = {'service_pistol_pistol_a': 'body', 'service_pistol_slide_a': 'slide', 'service_pistol_hammer_a': 'hammer', 'service_pistol_trigger_a': 'trigger', 'service_pistol_magazine_loaded': 'mag'}
        for x in new:
            if x.name not in ren: bpy.data.objects.remove(x, do_unlink=True); continue
            if ren[x.name] == 'mag': x.location = (-.034, 0, -.004); x.rotation_euler = (0, 0, 0)
            MW = Matrix.Rotation(math.pi / 2, 4, 'Z') @ Matrix.Translation(x.location); x.parent = None; x.matrix_world.identity(); x.data.transform(MW); nm = ren[x.name]; x.name = nm; outs.append(x)
        for a in list(bpy.data.materials):
            if a.name.startswith('service_pistol'):
                a.name = 'service_pistol'; [a.node_tree.nodes.remove(q) for q in list(a.node_tree.nodes) if q.type == 'TEX_IMAGE']
    active(outs[0]); [x.select_set(True) for x in outs]; o.select_set(False)
    bpy.ops.export_scene.gltf(filepath=f'{OUT}/{name}.glb', export_format='GLB', use_selection=True, export_animations=False, export_yup=True, export_tangents=False); print('DONE', name, 'tris', sum(sum(len(p.vertices) - 2 for p in x.data.polygons) for x in outs), names)
    # preview: base + hellforged
    nt = bm.node_tree; bm.use_nodes = True; nt = bm.node_tree; nt.nodes.clear(); ou = nt.nodes.new('ShaderNodeOutputMaterial'); p = nt.nodes.new('ShaderNodeBsdfPrincipled'); nt.links.new(p.outputs[0], ou.inputs[0])
    def tex(s, cs): t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(f'{WORK}/tex/{name}_{s}.png'); t.image.colorspace_settings.name = cs; return t
    c, n, r = tex('col', 'sRGB'), tex('nor', 'Non-Color'), tex('orm', 'Non-Color'); s = nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(r.outputs[0], s.inputs[0]); nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(n.outputs[0], nm.inputs[1]); nt.links.new(nm.outputs[0], p.inputs['Normal']); nt.links.new(s.outputs[1], p.inputs['Roughness']); nt.links.new(s.outputs[2], p.inputs['Metallic']); nt.links.new(c.outputs[0], p.inputs['Base Color']); nt.links.new(c.outputs[0], p.inputs['Emission Color']); mu = nt.nodes.new('ShaderNodeMath'); mu.operation = 'MULTIPLY'; mu.inputs[1].default_value = 6; nt.links.new(c.outputs[1], mu.inputs[0]); nt.links.new(mu.outputs[0], p.inputs['Emission Strength'])
    o.hide_render = True; w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.30, .34, .42, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .35; vv = np.vstack([np.array([list(x.matrix_world @ q.co) for q in x.data.vertices]) for x in outs]); lo, hi = vv.min(0), vv.max(0); C = (lo + hi) / 2; S = max(hi - lo)
    for e, rt, col, sz in ((9, (1.1, .5, 1.3), (1, .85, .65), .5), (10, (-1, -.6, 1.0), (.5, .7, 1), .5), (3, (1.3, -.8, -.5), (1, .6, .4), .6)): l = bpy.data.lights.new('l', 'AREA'); l.energy = e * S * S * 3; l.size = sz * S; l.color = col; lo_ = link(bpy.data.objects.new('l', l)); lo_.location = Vector(C) + Vector(rt) * S * .9; lo_.rotation_euler = (Vector(C) - lo_.location).to_track_quat('-Z', 'Y').to_euler()
    sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.render.resolution_x = 760; sc.render.resolution_y = 420; sc.view_settings.view_transform = 'AgX'; cam = bpy.data.cameras.new('c'); cam.lens = 60; co = link(bpy.data.objects.new('c', cam)); sc.camera = co; co.location = Vector(C) + Vector((1.45, .5, .55)) * S; co.rotation_euler = (Vector(C) - co.location).to_track_quat('-Z', 'Y').to_euler()
    for i in range(2):
        for x in outs: x.hide_render = x.name.startswith('hell') and i == 0
        sc.render.filepath = f'{WORK}/prev/{name}_{i}.png'; bpy.ops.render.render(write_still=True)
if __name__ == '__main__':
    os.makedirs(WORK + '/prev', exist_ok=True)
    for n in sys.argv[sys.argv.index('--') + 1:]: build(n)
