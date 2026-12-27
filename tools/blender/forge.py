"""DREAD creature forge: turns CC0 human anatomy into rigged, baked demons. Runs inside Blender."""
import bpy, bmesh, math, os, sys, json
import numpy as np
from mathutils import Matrix, Vector, Quaternion
DL = '/opt/dl'; WORK = '/opt/work'; OUT = '/home/user/DREAD-CLAUDE/game/assets/creatures'
rng = np.random.default_rng(7)

# ------------------------------------------------------------------ noise
def _hash(ix, iy, iz, seed):
    n = (ix.astype(np.int64) * 374761393 + iy.astype(np.int64) * 668265263 + iz.astype(np.int64) * 2147483647 + seed * 1274126177) & 0xffffffff
    n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff
    return ((n ^ (n >> 16)) & 0xffff) / 65535.0
def vnoise(p, seed=0):
    i = np.floor(p); f = p - i; f = f * f * f * (f * (f * 6 - 15) + 10); i = i.astype(np.int64)
    r = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = (f[:, 0] if dx else 1 - f[:, 0]) * (f[:, 1] if dy else 1 - f[:, 1]) * (f[:, 2] if dz else 1 - f[:, 2])
                r = r + w * _hash(i[:, 0] + dx, i[:, 1] + dy, i[:, 2] + dz, seed)
    return r * 2 - 1
def fbm(p, scale, octs=4, seed=0, ridged=False):
    a = 1.0; t = 0; r = 0; q = p * scale
    for o in range(octs):
        n = vnoise(q, seed + o * 17)
        if ridged: n = 1 - 2 * np.abs(n)
        r = r + a * n; t += a; a *= .5; q = q * 2.03 + 11.3
    return r / t
def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1); return t * t * (3 - 2 * t)

# ------------------------------------------------------------------ mesh helpers
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def link(o): bpy.context.scene.collection.objects.link(o); return o
def active(o):
    for x in bpy.context.selected_objects: x.select_set(False)
    o.select_set(True); bpy.context.view_layer.objects.active = o; return o
def get_v(me):
    v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', v); return v.reshape(-1, 3).astype(np.float64)
def set_v(me, v): me.vertices.foreach_set('co', v.astype(np.float32).ravel()); me.update()
def get_n(me):
    n = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('normal', n); return n.reshape(-1, 3).astype(np.float64)
def mesh_from(name, v, f, smoothsh=True):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(x) for x in v], [], [tuple(int(i) for i in x) for x in f]); me.update()
    if smoothsh: me.polygons.foreach_set('use_smooth', [True] * len(me.polygons))
    return link(bpy.data.objects.new(name, me))
def apply_mods(o):
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    o.modifiers.clear(); o.data = me; return o
def mod(o, t, **kw):
    m = o.modifiers.new(t, t)
    for k, v in kw.items(): setattr(m, k, v)
    return m
def join(objs, name=None):
    objs = [o for o in objs if o]
    active(objs[0])
    for o in objs: o.select_set(True)
    if len(objs) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    if name: o.name = name
    return o
def tube(pts, rad, seg=10, name='tube', cap=True, twist=0, squash=None):
    """swept tube with parallel transport frames"""
    P = np.array(pts, float); n = len(P); R = np.array(rad if np.ndim(rad) else [rad] * n, float)
    T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9
    u = np.cross(T[0], [0, 0, 1.0]);
    if np.linalg.norm(u) < .1: u = np.cross(T[0], [0, 1.0, 0])
    u /= np.linalg.norm(u); V = []; F = []
    for i in range(n):
        u = u - T[i] * np.dot(u, T[i]); u /= np.linalg.norm(u); w = np.cross(T[i], u)
        for k in range(seg):
            a = 2 * math.pi * k / seg + twist * i; sq = 1 if squash is None else squash
            V.append(P[i] + R[i] * (math.cos(a) * u + sq * math.sin(a) * w))
    for i in range(n - 1):
        for k in range(seg):
            a, b = i * seg + k, i * seg + (k + 1) % seg; F.append((a, b, b + seg, a + seg))
    if cap: F.append(tuple(range(seg - 1, -1, -1))); F.append(tuple((n - 1) * seg + k for k in range(seg)))
    return mesh_from(name, V, F)
def sphere(c, r, sub=3, name='sph'):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=1, location=(0, 0, 0)); o = bpy.context.object; o.name = name
    v = get_v(o.data) * np.array(r if np.ndim(r) else [r] * 3) + np.array(c); set_v(o.data, v)
    o.data.polygons.foreach_set('use_smooth', [True] * len(o.data.polygons)); return o
def spline(ctrl, n=24):
    """Catmull-Rom through control points"""
    c = np.array(ctrl, float); c = np.vstack([2 * c[0] - c[1], c, 2 * c[-1] - c[-2]]); out = []
    m = len(c) - 3
    for i in range(n):
        t = i / (n - 1) * m; k = min(int(t), m - 1); t -= k; a, b, d, e = c[k:k + 4]
        out.append(.5 * ((2 * b) + (-a + d) * t + (2 * a - 5 * b + 4 * d - e) * t * t + (-a + 3 * b - 3 * d + e) * t ** 3))
    return np.array(out)

# ------------------------------------------------------------------ base body
A = {}  # A-pose landmarks of the CC0 male body (left side; metres)
def _hp(px, py): return (-.22 + (px - 80) / 2647, .76 + (820 - py) / 2647)
HAND = dict(hand=[(500, 285)], thumb=[(430, 330), (345, 375), (270, 425), (212, 458)], index=[(380, 455), (348, 565), (325, 640), (313, 695)],
            middle=[(432, 448), (418, 560), (395, 665), (378, 732)], ring=[(487, 452), (480, 560), (473, 680), (470, 735)], pinky=[(540, 465), (543, 575), (548, 650), (550, 685)])
def load_skel():
    """m2m rest skeleton -> {bone:(parent, head, tail, R3x3)}"""
    before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=DL + '/m2m/static/assets/human/skeleton.glb')
    arm = [o for o in set(bpy.data.objects) - before if o.type == 'ARMATURE'][0]; S = {}
    for b in arm.data.bones: S[b.name] = (b.parent.name if b.parent else None, np.array(b.head_local), np.array(b.tail_local), np.array(b.matrix_local.to_3x3()))
    order = [b.name for b in arm.data.bones]
    for o in set(bpy.data.objects) - before: bpy.data.objects.remove(o, do_unlink=True)
    return S, order
def rot_between(a, b):
    return np.array(Vector(a).rotation_difference(Vector(b)).to_matrix())
def build_base():
    path = WORK + '/base.npz'
    if os.path.exists(path):
        z = np.load(path, allow_pickle=True); return z['v'], z['f'], z['w'], z['J'].item(), list(z['order'])
    reset(); S, order = load_skel()
    with bpy.data.libraries.load(DL + '/human/human_base_meshes_bundle.blend') as (a, b): b.objects = ['GEO-body_male_realistic']
    o = b.objects[0]; link(o); o.matrix_world.identity(); o.location = (0, 0, 0)
    for m in o.modifiers:
        if m.type == 'MULTIRES': m.levels = 0
    apply_mods(o); v = get_v(o.data)
    side = v[:, 0] > .3
    def hx(y, z, r=.012):
        d = np.hypot(v[:, 1] - y, v[:, 2] - z); s = side & (d < r); return v[s, 0].min() * .5 + v[s, 0].max() * .5 if s.sum() > 2 else hx(y, z, r * 1.5)
    H = {}
    for k, l in HAND.items(): H[k] = [np.array([hx(*_hp(*p)), *_hp(*p)]) for p in l]
    def ctr(c, axis_n, r=.09, th=.02):  # centre of limb cross-section near a point
        c = np.array(c, float); n = np.array(axis_n, float); n /= np.linalg.norm(n); d = v - c; s = (np.abs(d @ n) < th) & (np.linalg.norm(d, axis=1) < r); p = v[s]; return (p.min(0) + p.max(0)) / 2
    sh = np.array([.178, .005, 1.435]); el = ctr((.325, .03, 1.185), (.5, 0, -.85), .09); wr = H['hand'][0]
    hip = np.array([.092, .0, .945]); kn = ctr((.105, 0, .515), (0, 0, 1), .12); an = ctr((.118, .02, .095), (0, 0, 1), .1); ball = np.array([.135, -.115, .025]); toe = np.array([.14, -.185, .02])
    h = {'root': (0, 0, 0), 'pelvis': (0, .02, .945), 'spine_01': (0, .015, 1.045), 'spine_02': (0, .012, 1.17), 'spine_03': (0, .02, 1.31), 'neck_01': (0, .035, 1.50), 'head': (0, .012, 1.59)}
    t = {'root': (0, .9, 0), 'head': (0, .0, 1.80)}
    for s, sg in (('l', 1), ('r', -1)):
        M = np.array([sg, 1, 1])
        h[f'clavicle_{s}'] = np.array([.02, -.05, 1.46]) * M; h[f'upperarm_{s}'] = sh * M; h[f'lowerarm_{s}'] = el * M; h[f'hand_{s}'] = wr * M
        t[f'hand_{s}'] = (wr + (H['middle'][0] - wr) * .7) * M
        for f in ('thumb', 'index', 'middle', 'ring', 'pinky'):
            for i in range(3): h[f'{f}_0{i+1}_{s}'] = H[f][i] * M; t[f'{f}_0{i+1}_{s}'] = H[f][i + 1] * M
            e = H[f][3] + (H[f][3] - H[f][2]) * .4; h[f'{f}_04_leaf_{s}'] = H[f][3] * M; t[f'{f}_04_leaf_{s}'] = e * M
        h[f'thigh_{s}'] = hip * M; h[f'calf_{s}'] = kn * M; h[f'foot_{s}'] = an * M; h[f'ball_{s}'] = ball * M; t[f'ball_{s}'] = toe * M; h[f'ball_leaf_{s}'] = toe * M; t[f'ball_leaf_{s}'] = (toe + [0, -.03, 0]) * M
    miss = [b for b in order if b not in h]
    kids = {b: [c for c in order if S[c][0] == b] for b in order}
    main = {'pelvis': 'spine_01', 'spine_01': 'spine_02', 'spine_02': 'spine_03', 'spine_03': 'neck_01', 'neck_01': 'head'}
    for s in 'lr': main.update({f'clavicle_{s}': f'upperarm_{s}', f'upperarm_{s}': f'lowerarm_{s}', f'lowerarm_{s}': f'hand_{s}', f'thigh_{s}': f'calf_{s}', f'calf_{s}': f'foot_{s}', f'foot_{s}': f'ball_{s}'})
    for b in miss: h[b] = np.array(h[S[b][0]]) + np.array([0, -.02, .12]) if S[b][0] in h else (0, 0, 0)
    for b in order:
        h[b] = np.array(h[b], float)
    for b in order:
        if b in main: t[b] = h[main[b]]
        elif b not in t: t[b] = h[b] + (S[b][2] - S[b][1])
        t[b] = np.array(t[b], float)
    print('extra bones', miss)
    arm = bpy.data.armatures.new('A'); ao = link(bpy.data.objects.new('A', arm)); active(ao); bpy.ops.object.mode_set(mode='EDIT')
    for b in order:
        e = arm.edit_bones.new(b); e.head = h[b]; e.tail = t[b]
        if S[b][0]: e.parent = arm.edit_bones[S[b][0]]
        e.use_deform = not (b == 'root' or 'leaf' in b or b in miss)
    bpy.ops.object.mode_set(mode='OBJECT'); active(ao); o.select_set(True); bpy.context.view_layer.objects.active = ao; ao.select_set(True)
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    W = np.zeros((len(v), len(order))); gi = {g.index: order.index(g.name) for g in o.vertex_groups}
    for i, vt in enumerate(o.data.vertices):
        for g in vt.groups: W[i, gi[g.group]] = g.weight
    s = W.sum(1); print('unweighted', (s < 1e-4).sum()); W[s < 1e-4, order.index('pelvis')] = 1; W /= W.sum(1)[:, None]
    # A -> T
    T = {}; X = {}
    for b in order:
        p = S[b][0]; dA = t[b] - h[b]; L = np.linalg.norm(dA); dT = S[b][2] - S[b][1]
        R = rot_between(dA, dT) if b != 'root' else np.eye(3)
        nh = h[b] if p is None else X[p][0] @ (h[b] - h[p]) + X[p][1]
        X[b] = (R, nh); T[b] = dict(parent=p, h=nh, len=L, R=S[b][3])
    nv = np.zeros_like(v)
    for i, b in enumerate(order): R, nh = X[b]; nv += W[:, i:i + 1] * ((v - h[b]) @ R.T + nh)
    f = np.empty(len(o.data.polygons), object)
    for i, p in enumerate(o.data.polygons): f[i] = tuple(p.vertices)
    np.savez(path, v=nv, f=f, w=W, J=np.array(T, object), order=np.array(order))
    return nv, f, W, T, order

class Creature:
    def __init__(s, name, seed=1):
        v, f, w, J, order = build_base(); reset(); s.name = name; s.order = order; s.J = {k: dict(x) for k, x in J.items()}; s.seed = seed
        s.v = v.copy(); s.w = w; s.f = f; s.parts = []; s.hard = []; s.extra = {}; s.h = {b: s.J[b]['h'].copy() for b in order}
    def idx(s, b): return s.order.index(b)
    def reshape(s, spec):
        """spec {bone:(width, length, depth)} scale along local axes, children keep their own scale but are carried along"""
        X = {}; old = {b: s.J[b]['h'].copy() for b in s.order}
        for b in s.order:
            R = s.J[b]['R']; sc = np.diag(spec.get(b, (1, 1, 1))); M = R @ sc @ R.T; p = s.J[b]['parent']
            nh = old[b] if p is None else X[p][0] @ (old[b] - old[p]) + X[p][1]; X[b] = (M, nh); s.J[b]['h'] = nh; s.J[b]['len'] *= spec.get(b, (1, 1, 1))[1]
        nv = np.zeros_like(s.v)
        for i, b in enumerate(s.order): M, nh = X[b]; nv += s.w[:, i:i + 1] * ((s.v - old[b]) @ M.T + nh)
        s.v = nv
        lo = min(s.J['ball_l']['h'][2], s.J['ball_r']['h'][2]) - .025  # keep feet on the floor
        s.v[:, 2] -= lo
        for b in s.order:
            if b != 'root': s.J[b]['h'] = s.J[b]['h'] - np.array([0, 0, lo])
        return s
    def H(s, b): return s.J[b]['h']
    def tail(s, b): return s.J[b]['h'] + s.J[b]['R'][:, 1] * s.J[b]['len']
    def body(s, drop=(), sub=2):
        """creates the skin object, optionally removing the region of some bones"""
        o = mesh_from('body', s.v, s.f)
        for i, b in enumerate(s.order):
            nz = np.nonzero(s.w[:, i] > 1e-3)[0]
            if len(nz):
                g = o.vertex_groups.new(name=b)
                for k in nz: g.add([int(k)], float(s.w[k, i]), 'REPLACE')
        if drop:
            k = sum(s.w[:, s.idx(b)] for b in drop) > .5; bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
            bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(k)[0]], context='VERTS')
            bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0); bm.to_mesh(o.data); bm.free()
        if sub: mod(o, 'SUBSURF', levels=sub, render_levels=sub); apply_mods(o)
        return o
    def bind(s, o, bone):
        """rigidly weight an object (or callable per-vertex dict) to a bone"""
        o.vertex_groups.clear(); n = len(o.data.vertices)
        if isinstance(bone, str): o.vertex_groups.new(name=bone).add(list(range(n)), 1.0, 'REPLACE')
        else:
            for b, w in bone.items():
                g = o.vertex_groups.new(name=b)
                for i in np.nonzero(w > 1e-3)[0]: g.add([int(i)], float(w[i]), 'REPLACE')
        return o
    def add_bone(s, name, parent, head, tail_):
        """extra limbs/tentacles; oriented along head->tail"""
        head = np.array(head, float); tail_ = np.array(tail_, float); d = tail_ - head; L = np.linalg.norm(d)
        R = np.array(Vector(d).to_track_quat('Y', 'Z').to_matrix()); s.J[name] = dict(parent=parent, h=head, len=L, R=R); s.order = s.order + [name]
        s.w = np.hstack([s.w, np.zeros((len(s.w), 1))])
    def like_bone(s, name, parent, src, M):
        """copy of an existing bone transformed by 4x4 M: keeps relative axes so arm animations can drive it"""
        M = np.array(M); s.J[name] = dict(parent=parent, h=M[:3, :3] @ s.J[src]['h'] + M[:3, 3], len=s.J[src]['len'], R=M[:3, :3] @ s.J[src]['R']); s.order = s.order + [name]
        s.w = np.hstack([s.w, np.zeros((len(s.w), 1))])

ARM = ['upperarm', 'lowerarm', 'hand'] + [f'{f}_0{i}' for f in ('thumb', 'index', 'middle', 'ring', 'pinky') for i in (1, 2, 3)]
def extra_arm(c, side, parent, M, suffix, sub=2):
    """clones the creature's arm as an additional limb with its own bones"""
    names = [b + '_' + side for b in ARM]; keep = sum(c.w[:, c.idx(b)] for b in names) > .5; M = np.array(M, float)
    ren = {b: b + suffix for b in names}
    for b in names: c.like_bone(ren[b], parent if b.startswith('upperarm') else ren[c.J[b]['parent']], b, M)
    ids = np.nonzero(keep)[0]; mp = {int(k): i for i, k in enumerate(ids)}
    F = [tuple(mp[int(i)] for i in f) for f in c.f if all(int(i) in mp for i in f)]
    v = c.v[ids] @ M[:3, :3].T + M[:3, 3]
    if np.linalg.det(M[:3, :3]) < 0: F = [f[::-1] for f in F]
    o = mesh_from('xarm', v, F); w = {ren[b]: c.w[ids, c.idx(b)] for b in names}; c.bind(o, w)
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0); bm.to_mesh(o.data); bm.free()
    if sub: mod(o, 'SUBSURF', levels=sub); apply_mods(o)
    return o

def import_part(name, scale=1.0, multires=None):
    with bpy.data.libraries.load(DL + '/human/human_base_meshes_bundle.blend') as (a, b): b.objects = [name]
    o = b.objects[0]; link(o); o.parent = None; o.matrix_world.identity()
    for m in list(o.modifiers):
        if m.type == 'MULTIRES': m.levels = m.total_levels if multires is None else multires
        elif m.type == 'NODES': o.modifiers.remove(m)
    apply_mods(o); o.data.materials.clear(); v = get_v(o.data); c = (v.min(0) + v.max(0)) / 2; set_v(o.data, (v - c) * scale); return o
def xform(o, loc=(0, 0, 0), rot=(0, 0, 0), sc=(1, 1, 1)):
    M = np.array((Matrix.Translation(loc) @ Matrix.Rotation(rot[2], 4, 'Z') @ Matrix.Rotation(rot[1], 4, 'Y') @ Matrix.Rotation(rot[0], 4, 'X')))
    v = get_v(o.data) * np.array(sc if np.ndim(sc) else [sc] * 3); set_v(o.data, v @ M[:3, :3].T + M[:3, 3])
    if np.prod(np.array(sc if np.ndim(sc) else [sc] * 3)) < 0: o.data.flip_normals()
    return o
def import_prop(name, scale=1.0, tris=None):
    before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f'{DL}/ph/mdl/{name}/{name}.gltf'); new = [o for o in set(bpy.data.objects) - before]
    ms = [o for o in new if o.type == 'MESH']
    for o in ms: M = o.matrix_world.copy(); o.parent = None; o.data.transform(M); o.matrix_world.identity()
    for o in new:
        if o.type != 'MESH': bpy.data.objects.remove(o, do_unlink=True)
    o = join(ms, name); o.data.transform(Matrix.Scale(scale, 4))
    if tris and len(o.data.polygons) > tris: mod(o, 'DECIMATE', ratio=tris / len(o.data.polygons)); apply_mods(o)
    return o

def fuse(objs, voxel=.0045, smooth_it=2, name='skin'):
    """voxel-union of flesh parts; returns (fused high mesh, weighted source for transfer)"""
    src = []
    for o in objs:
        d = o.copy(); d.data = o.data.copy(); link(d); src.append(d)
    source = join(src, name + '_src'); hi = join(objs, name); hi.vertex_groups.clear()
    mod(hi, 'REMESH', mode='VOXEL', voxel_size=voxel, use_smooth_shade=True); apply_mods(hi)
    if smooth_it: mod(hi, 'SMOOTH', factor=.5, iterations=smooth_it); apply_mods(hi)
    return hi, source

def displace(o, fn):
    v = get_v(o.data); n = get_n(o.data); d = fn(v, n)
    set_v(o.data, v + (n * d[:, None] if d.ndim == 1 else d)); return o
def setattr_f(o, name, a):
    at = o.data.attributes.get(name) or o.data.attributes.new(name, 'FLOAT', 'POINT'); at.data.foreach_set('value', np.asarray(a, np.float32))
def scream(v, hz, amt=1.0, k=1.0):
    """drops the jaw and hollows the mouth; returns new vertex positions"""
    r = v - hz; mz = .046 * k; front = smooth(.03, -.055, r[:, 1]) * smooth(.085, .055, np.abs(r[:, 0])); low = smooth(mz + .004, mz - .012, r[:, 2]) * smooth(-.11, -.03, r[:, 2]); v = v.copy(); w = front * low * amt
    v[:, 2] -= w * .042 * k; v[:, 1] += w * .016 * k; r = v - hz
    m = np.exp(-(np.abs(r[:, 0]) / (.026 * k)) ** 4 - (np.abs(r[:, 2] - (mz - .022 * amt * k)) / (.030 * amt * k + .004)) ** 4) * (r[:, 1] < -.02); v[:, 1] += m * .055 * k; return v, m
def ribs(v, c, top, bot, depth=.006, n=9, x0=.02):
    """visible ribcage relief on the torso"""
    z = v[:, 2]; ph = (z - bot) / (top - bot); m = smooth(0, .12, ph) * (1 - smooth(.86, 1, ph)) * smooth(x0, x0 + .03, np.abs(v[:, 0]))
    arch = np.abs(v[:, 0]) * .55; w = np.sin((ph + arch) * n * 2 * math.pi); return m * depth * (w * .5 - .5)

# ------------------------------------------------------------------ bake materials (procedural, texel-resolution)
class Mat:
    def __init__(s, name):
        s.m = bpy.data.materials.new(name); s.m.use_nodes = True; s.t = s.m.node_tree; s.t.nodes.clear(); s.co = s.n('ShaderNodeTexCoord').outputs['Object']
    def n(s, t, **k):
        x = s.t.nodes.new(t)
        for a, b in k.items(): setattr(x, a, b)
        return x
    def val(s, x):
        if isinstance(x, (int, float)): v = s.n('ShaderNodeValue'); v.outputs[0].default_value = x; return v.outputs[0]
        return x
    def set(s, sock, x):
        if hasattr(x, 'is_linked') or hasattr(x, 'links'): s.t.links.new(x, sock)
        else: sock.default_value = x
    def noise(s, scale, detail=6, rough=.6, dist=0, co=None, stretch=None):
        x = s.n('ShaderNodeTexNoise'); c = co or s.co
        if stretch: mp = s.n('ShaderNodeMapping'); s.t.links.new(c, mp.inputs[0]); mp.inputs['Scale'].default_value = stretch; c = mp.outputs[0]
        s.t.links.new(c, x.inputs['Vector']); x.inputs['Scale'].default_value = scale; x.inputs['Detail'].default_value = detail; x.inputs['Roughness'].default_value = rough; x.inputs['Distortion'].default_value = dist; return x.outputs[0]
    def voro(s, scale, feature='F1', rand=1.0, co=None):
        x = s.n('ShaderNodeTexVoronoi', feature=feature); s.t.links.new(co or s.co, x.inputs['Vector']); x.inputs['Scale'].default_value = scale; x.inputs['Randomness'].default_value = rand; return x.outputs['Distance']
    def ramp(s, f, lo, hi, a=0.0, b=1.0):
        x = s.n('ShaderNodeMapRange', interpolation_type='SMOOTHSTEP'); s.set(x.inputs[0], f); x.inputs[1].default_value = lo; x.inputs[2].default_value = hi; x.inputs[3].default_value = a; x.inputs[4].default_value = b; return x.outputs[0]
    def math(s, op, a, b=0.0, c=0.0):
        x = s.n('ShaderNodeMath', operation=op); s.set(x.inputs[0], a); s.set(x.inputs[1], b); s.set(x.inputs[2], c); return x.outputs[0]
    def mul(s, a, b): return s.math('MULTIPLY', a, b)
    def add(s, a, b): return s.math('ADD', a, b)
    def mix(s, f, a, b):
        x = s.n('ShaderNodeMix', data_type='RGBA'); s.set(x.inputs[0], f)
        for sock, c in ((x.inputs[6], a), (x.inputs[7], b)): s.set(sock, (*c, 1) if isinstance(c, tuple) and len(c) == 3 else c)
        return x.outputs[2]
    def attr(s, name): x = s.n('ShaderNodeAttribute'); x.attribute_name = name; return x.outputs['Fac']
    def ao(s, dist=.05, samples=8): x = s.n('ShaderNodeAmbientOcclusion'); x.samples = samples; x.inputs['Distance'].default_value = dist; return x.outputs['AO']
    def finish(s, color, rough, metal, height, emis=0.0, bump=.35, dist=.004):
        s.ch = dict(color=color, rough=s.val(rough), metal=s.val(metal), emis=s.val(emis)); s.out = s.n('ShaderNodeOutputMaterial'); s.em = s.n('ShaderNodeEmission')
        b = s.n('ShaderNodeBump'); b.inputs['Strength'].default_value = bump; b.inputs['Distance'].default_value = dist; s.set(b.inputs['Height'], height); s.pr = s.n('ShaderNodeBsdfPrincipled'); s.t.links.new(b.outputs[0], s.pr.inputs['Normal']); return s
    def use(s, ch):
        if ch == 'normal': s.t.links.new(s.pr.outputs[0], s.out.inputs[0]); return
        for l in list(s.em.inputs[0].links): s.t.links.remove(l)
        x = s.ch[ch] if ch != 'orm' else None
        if ch == 'orm':
            c = s.n('ShaderNodeCombineColor'); c.inputs[0].default_value = 1; s.t.links.new(s.ch['rough'], c.inputs[1]); s.t.links.new(s.ch['metal'], c.inputs[2]); x = c.outputs[0]
        if isinstance(x, tuple): s.em.inputs[0].default_value = (*x, 1)
        else: s.t.links.new(x, s.em.inputs[0])
        s.t.links.new(s.em.outputs[0], s.out.inputs[0])

def mat_skin(name='skin', base=(.42, .33, .27), deep=(.20, .06, .05), vein=(.12, .09, .16), blood=(.050, .0022, .0018), pallor=(.36, .37, .30), wound=.35, veins=.6, dirt=.5, gloss=.55, wet=.0):
    k = .52; base, pallor, deep = (tuple(x * k for x in q) for q in (base, pallor, deep)); m = Mat(name); n1 = m.noise(3.2, 5, .5, .4); n2 = m.noise(17, 4, .5, .6); n3 = m.noise(90, 4, .65); pore = m.voro(420)
    c = m.mix(m.ramp(n1, .2, .85), base, pallor); c = m.mix(m.mul(m.ramp(n2, .38, .95), .8), c, deep); mott = m.noise(60, 3, .6, 1.0); c = m.mix(m.mul(m.ramp(mott, .4, .9), .45), c, tuple(x * .45 for x in deep)); lo_ = m.ramp(m.noise(5.5, 6, .6, 1.2), .45, .8); c = m.mix(m.mul(lo_, .35), c, tuple(x * .5 for x in base))
    # vein network: warped voronoi edges, two scales
    w = m.n('ShaderNodeVectorMath', operation='ADD'); nn = m.n('ShaderNodeTexNoise'); m.t.links.new(m.co, nn.inputs['Vector']); nn.inputs['Scale'].default_value = 9; sc = m.n('ShaderNodeVectorMath', operation='SCALE'); m.t.links.new(nn.outputs[1], sc.inputs[0]); sc.inputs[3].default_value = .09
    m.t.links.new(m.co, w.inputs[0]); m.t.links.new(sc.outputs[0], w.inputs[1]); wc = w.outputs[0]
    e1 = m.voro(11, 'DISTANCE_TO_EDGE', co=wc); e2 = m.voro(27, 'DISTANCE_TO_EDGE', co=wc); v1 = m.ramp(e1, .0, .035, 1, 0); v2 = m.ramp(e2, .0, .05, .6, 0); vn = m.mul(m.math('MAXIMUM', v1, v2), m.mul(m.ramp(n1, .3, .6), veins)); c = m.mix(m.mul(vn, .75), c, vein)
    # open wounds: masked by painted attribute plus noise
    wa = m.attr('wound'); wn = m.noise(7, 8, .7, .8); wm = m.ramp(m.add(m.mul(wa, .9), m.add(wn, wound * .35 - .62)), .32, .44)
    fib = m.noise(38, 5, .6, 1.5, stretch=(1, 1, .18)); wc2 = m.mix(m.ramp(fib, .35, .65), (.30, .035, .025), (.09, .006, .006)); c = m.mix(wm, c, wc2)
    edge = m.math('SUBTRACT', m.ramp(m.add(m.mul(wa, .9), m.add(wn, wound * .35 - .62)), .22, .36), wm); c = m.mix(m.mul(edge, .7), c, (.16, .03, .035))
    cav = m.ao(.05); cv = m.ramp(cav, .45, 1.0, 1, 0); c = m.mix(m.mul(cv, dirt), c, (.012, .006, .005)); cr = m.attr('cavity'); c = m.mix(m.mul(cr, .85), c, (.018, .008, .007))
    ba = m.attr('blood'); bm_ = m.ramp(m.add(m.mul(ba, 1.0), m.mul(m.add(m.noise(11, 8, .7, .6, stretch=(1, 1, .35)), -.5), 1.3)), .38, .55); c = m.mix(bm_, c, blood)
    r = m.math('SUBTRACT', gloss, m.mul(wm, .28)); r = m.math('SUBTRACT', r, m.mul(bm_, .22)); r = m.add(r, m.mul(m.add(n3, -.5), .22)); r = m.math('SUBTRACT', r, wet)
    h = m.add(m.mul(n3, .35), m.add(m.mul(pore, .35), m.add(m.mul(vn, .8), m.mul(wm, -1.6)))); h = m.add(h, m.mul(m.mul(fib, wm), 1.2)); h = m.add(h, m.mul(n2, .4))
    return m.finish(c, r, 0.0, h, 0.0, .55, .003)
def mat_cloth(name='cloth', col=(.055, .045, .038), col2=(.10, .085, .07), blood=(.05, .004, .003), weave=700):
    weave = weave * 2.6; m = Mat(name); n1 = m.noise(4, 8, .65, .5); n2 = m.noise(40, 5, .7); wv = m.n('ShaderNodeTexWave'); m.t.links.new(m.co, wv.inputs[0]); wv.inputs['Scale'].default_value = weave / 6; wv.inputs['Distortion'].default_value = 1.5; w2 = m.n('ShaderNodeTexWave', bands_direction='Z'); m.t.links.new(m.co, w2.inputs[0]); w2.inputs['Scale'].default_value = weave / 6; wh = m.math('MAXIMUM', wv.outputs[1], w2.outputs[1])
    c = m.mix(m.ramp(n1, .3, .7), col, col2); c = m.mix(m.mul(m.ramp(n2, .45, .7), .5), c, (.02, .017, .015)); cv = m.ramp(m.ao(.06), .3, .95, 1, 0); cr = m.attr('cavity'); c = m.mix(m.mul(m.math('MAXIMUM', cv, cr), .85), c, (.006, .005, .004))
    ba = m.attr('blood'); bm_ = m.ramp(m.add(ba, m.mul(m.add(m.noise(8, 8, .7), -.5), 1.4)), .4, .6); c = m.mix(bm_, c, blood)
    r = m.math('SUBTRACT', m.add(.82, m.mul(m.add(n2, -.5), .2)), m.mul(bm_, .4)); return m.finish(c, r, 0.0, m.add(m.mul(wh, .22), m.mul(n2, .8)), 0.0, .5, .002)
def mat_metal(name='metal', col=(.30, .27, .24), rust=(.13, .045, .018), dark=(.03, .026, .024), rustiness=.5, rough=.38, emis=None):
    m = Mat(name); n1 = m.noise(6, 9, .68, .6); n2 = m.noise(55, 6, .7); sc = m.noise(30, 3, .5, 0, stretch=(1, 12, 1)); rm = m.ramp(m.add(n1, m.mul(m.ramp(m.ao(.04), .3, .95, 1, 0), .35)), .62 - rustiness * .35, .72 - rustiness * .25)
    c = m.mix(m.ramp(sc, .4, .7), col, tuple(x * .6 for x in col)); c = m.mix(rm, c, m.mix(m.ramp(n2, .35, .65), rust, dark)); ba = m.attr('blood'); bm_ = m.ramp(m.add(ba, m.mul(m.add(n1, -.5), 1.2)), .45, .6); c = m.mix(bm_, c, (.06, .004, .003))
    r = m.add(m.math('MULTIPLY_ADD', rm, .42, rough), m.mul(m.add(n2, -.5), .3)); return m.finish(c, r, m.ramp(rm, 0, 1, 1, .15), m.add(m.mul(rm, .9), m.mul(n2, .5)), 0.0, .5, .002)
def mat_bone(name='bone', col=(.50, .42, .29), dark=(.10, .05, .025), blood_amt=.4):
    m = Mat(name); n1 = m.noise(9, 8, .65, .5); n2 = m.noise(70, 5, .7, 0, stretch=(1, 1, .3)); crack = m.ramp(m.voro(16, 'DISTANCE_TO_EDGE'), 0, .025, 1, 0); cv = m.ramp(m.ao(.03), .3, .95, 1, 0)
    c = m.mix(m.ramp(n1, .35, .7), col, tuple(x * .62 for x in col)); c = m.mix(m.mul(crack, .5), c, dark); c = m.mix(m.mul(cv, .9), c, dark); ba = m.attr('blood'); bm_ = m.ramp(m.add(m.mul(ba, 1.0), m.mul(m.add(n1, -.5), 1.5)), .55 - blood_amt * .2, .75 - blood_amt * .2); c = m.mix(bm_, c, (.06, .004, .003))
    r = m.math('SUBTRACT', m.add(.55, m.mul(m.add(n2, -.5), .3)), m.mul(bm_, .28)); return m.finish(c, r, 0.0, m.add(m.mul(n2, .6), m.mul(crack, -.8)), 0.0, .5, .002)
def mat_char(name='char', glow=1.0, base=(.022, .018, .016)):
    """charred flesh with burning cracks (emission channel)"""
    m = Mat(name); n1 = m.noise(5, 9, .7, .7); n2 = m.noise(45, 6, .7); e = m.voro(7.5, 'DISTANCE_TO_EDGE', co=None); e2 = m.voro(19, 'DISTANCE_TO_EDGE'); wn = m.noise(12, 6, .6)
    ck = m.math('MAXIMUM', m.ramp(m.add(e, m.mul(m.add(wn, -.5), .12)), .0, .05, 1, 0), m.mul(m.ramp(e2, 0, .045, .8, 0), m.ramp(n1, .5, .62))); c = m.mix(m.ramp(n2, .35, .7), base, (.075, .06, .052)); c = m.mix(m.ramp(n1, .55, .75), c, (.12, .10, .09)); c = m.mix(ck, c, (.5, .10, .02))
    em = m.mul(m.mul(ck, m.ramp(n1, .32, .62)), glow); return m.finish(c, m.add(.72, m.mul(m.add(n2, -.5), .3)), 0.0, m.add(m.mul(n2, .8), m.mul(ck, -1.4)), em, .7, .004)
def mat_glow(name, col, e=1.0): m = Mat(name); return m.finish(col, .4, 0.0, 0.0, e, 0, .001)
def mat_eye(name='eye', col=(.62, .58, .50), iris=(.02, .02, .02)): m = Mat(name); n = m.noise(60, 5, .6); return m.finish(m.mix(m.ramp(n, .4, .7), col, tuple(x * .6 for x in col)), .08, 0.0, 0.0, 0.0, 0, .001)

def cavity(o, it=3):
    me = o.data; v = get_v(me)
    if len(me.edges) < 3 or len(v) < 20: return np.zeros(len(v))
    n = get_n(me); e = np.empty(len(me.edges) * 2, np.int64); me.edges.foreach_get('vertices', e); e = e.reshape(-1, 2); L = v.copy(); cnt = np.bincount(e.ravel(), minlength=len(v)).astype(float); cnt[cnt == 0] = 1
    for _ in range(it): S = np.zeros_like(L); np.add.at(S, e[:, 0], L[e[:, 1]]); np.add.at(S, e[:, 1], L[e[:, 0]]); L = S / cnt[:, None]
    d = ((L - v) * n).sum(1); sc = np.percentile(np.abs(d), 92) + 1e-7; return np.clip(d / sc, 0, 1)
def paint(o, mt, blood=None, wound=None):
    o.data.materials.clear(); o.data.materials.append(mt.m); o.data.polygons.foreach_set('material_index', [0] * len(o.data.polygons)); n = len(o.data.vertices); v = get_v(o.data)
    setattr_f(o, 'blood', np.zeros(n) if blood is None else blood(v)); setattr_f(o, 'wound', np.zeros(n) if wound is None else wound(v)); setattr_f(o, 'cavity', cavity(o, 8)); return o

# ------------------------------------------------------------------ cloth
def robe(c, hem=.10, flare=1.35, sleeves=True, hood=False, open_front=False, tatter=.5, neck_z=None, offs=.03, sim=36, waist=True, sleeve_len=.92, folds=11):
    """a monk's habit built round the body cross-sections, then draped by cloth simulation"""
    v = c.v; J = c.J; zt = (neck_z or J['neck_01']['h'][2] + .015); zs = J['upperarm_l']['h'][2]; hx = abs(J['upperarm_l']['h'][0]); zhip = J['pelvis']['h'][2]; seg = 72; nr = 54
    tw = c.w[:, [c.idx(b) for b in c.order if b.startswith(('spine', 'pelvis', 'neck', 'thigh', 'calf', 'clavicle'))]].sum(1) > .45; tv = v[tw]
    V = []; F = []; ph = rng.uniform(0, 6.28, 4)
    for i in range(nr):
        t = i / (nr - 1); z = zt + (hem - zt) * t; s = tv[np.abs(tv[:, 2] - z) < .035]
        if len(s) < 5: s = tv
        cx = 0; cy = (s[:, 1].min() + s[:, 1].max()) / 2; rx = max(np.abs(s[:, 0]).max(), .07) + offs; ry = (s[:, 1].max() - s[:, 1].min()) / 2 + offs
        if z < zhip: k = (zhip - z) / (zhip - hem); rx = max(rx, rx0) * (1 + (flare - 1) * k); ry = max(ry, ry0) * (1 + (flare - 1) * 1.15 * k); cy = cy * (1 - k) + cy0 * k
        else: rx0, ry0, cy0 = rx, ry, cy
        rx = min(rx, hx + .035) if z > zs - .1 else rx
        if z > zs - .02:
            q = np.clip((zt - z) / max(zt - zs + .02, .01), 0, 1) ** .55; nk = s[np.abs(s[:, 0]) < .08]; nk = nk if len(nk) > 4 else s; rx = .082 * (hx / .178) ** .6 + (hx + .03 - .082 * (hx / .178) ** .6) * q; ry = (nk[:, 1].max() - nk[:, 1].min()) / 2 + offs * .8; cy = (nk[:, 1].max() + nk[:, 1].min()) / 2
        for k in range(seg):
            a = 2 * math.pi * k / seg; amp = .035 + .17 * t ** 1.2; wv = math.sin(folds * a + ph[0] + .8 * math.sin(3 * a + ph[2])); w = 1 + amp * (abs(wv) ** .7 * (1 if wv > 0 else -1)) * .75 + amp * .4 * math.sin((folds * 2 - 5) * a + ph[1]); V.append((cx + rx * w * math.sin(a), cy - ry * w * math.cos(a), z))
    for i in range(nr - 1):
        for k in range(seg): F.append((i * seg + k, (i + 1) * seg + k, (i + 1) * seg + (k + 1) % seg, i * seg + (k + 1) % seg))
    o = mesh_from('robe', V, F); objs = [o]
    if sleeves:
        for sd in 'lr':
            p0 = J[f'upperarm_{sd}']['h']; p2 = J[f'hand_{sd}']['h']; sg = 1 if sd == 'l' else -1; n = 26; pts = [p0 + (p2 - p0) * (i / (n - 1) * sleeve_len) - np.array([.05 * sg * (i == 0), 0, 0]) for i in range(n)]
            rd = [.10 + .085 * (i / (n - 1)) ** 1.6 for i in range(n)]; s = tube(pts, rd, 28, 'sl', cap=False); objs.append(s)
    o = join(objs, 'robe'); col = mesh_from('col', c.v, c.f); mod(col, 'COLLISION'); col.collision.thickness_outer = .012; col.collision.cloth_friction = 30
    vv = get_v(o.data); pin = smooth(zs - .02, zs + .05, vv[:, 2]) * (np.abs(vv[:, 0]) < hx + .02)
    for sd in (1, -1): pin = np.maximum(pin, (np.abs(np.abs(vv[:, 0]) - hx) < .06) * (vv[:, 2] > zs - .01) * 1.0)
    if not sleeves: pin = np.maximum(pin, smooth(zt - .07, zt - .015, vv[:, 2]))
    if waist: pin = np.maximum(pin, .7 * np.exp(-((vv[:, 2] - (zhip + .09)) / .02) ** 2) * (np.abs(vv[:, 0]) < hx))
    g = o.vertex_groups.new(name='pin'); [g.add([i], float(p), 'REPLACE') for i, p in enumerate(pin) if p > .01]
    if sim:
        m = mod(o, 'CLOTH'); st = m.settings; st.quality = 5; st.mass = .45; st.tension_stiffness = 9; st.bending_stiffness = .12; st.compression_stiffness = 4; st.vertex_group_mass = 'pin'; st.pin_stiffness = 1.0; m.collision_settings.distance_min = .008; m.collision_settings.use_self_collision = False; m.point_cache.frame_end = sim
        sc = bpy.context.scene; sc.frame_end = sim
        for f in range(1, sim + 1): sc.frame_set(f); bpy.context.view_layer.update()
        apply_mods(o)
    bpy.data.objects.remove(col, do_unlink=True); o.vertex_groups.clear()
    if tatter:
        bm = bmesh.new(); bm.from_mesh(o.data); vv = np.array([x.co for x in bm.verts]); nz = fbm(vv * [1, 1, .35], 14, 4, 5); edge = np.maximum(1 - smooth(hem, hem + .30, vv[:, 2]) if hem < 1.2 else 0, smooth(.88, 1.0, np.abs(vv[:, 0]) / max(np.abs(vv[:, 0]).max(), .01)) * (vv[:, 2] > zs - .25) if sleeves else 0)
        kill = (nz * .5 + .5) < edge * tatter * .95; bm.verts.ensure_lookup_table(); bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(kill)[0]], context='VERTS'); bm.to_mesh(o.data); bm.free()
    return o
def cowl(c, up=True, r=.15):
    """hood shell round the head"""
    h = c.H('head'); hh = c.J['head']['len'] / .21; V = []; F = []; nu, nv = 40, 22
    for j in range(nv):
        t = j / (nv - 1); ang = t * 2.6
        for i in range(nu):
            a = -2.35 + 4.7 * i / (nu - 1); rr = r * hh * (1 + .12 * math.sin(3 * a + 1) * t); zz = h[2] + .10 * hh + math.cos(ang) * .155 * hh; ring = math.sin(max(ang, .02)) ** .6 * rr
            if ang > math.pi / 2: ring = rr * (1 + .55 * (ang - math.pi / 2)); zz = h[2] + .10 * hh - (ang - math.pi / 2) * .21 * hh
            V.append((h[0] + ring * math.sin(a), h[1] + .02 + ring * 1.12 * math.cos(a) * 1.0 - .02 * hh * (1 - t), zz))
    for j in range(nv - 1):
        for i in range(nu - 1): k = j * nu + i; F.append((k, k + 1, k + nu + 1, k + nu))
    return mesh_from('cowl', V, F)
def band(pts, h, name='band'):
    """flat strip that follows closed path pts, h tall in z"""
    n = len(pts); V = [(p[0], p[1], p[2] + h * (k / 4 - .5)) for p in pts for k in range(5)]; F = [(i * 5 + k, ((i + 1) % n) * 5 + k, ((i + 1) % n) * 5 + k + 1, i * 5 + k + 1) for i in range(n) for k in range(4)]; return mesh_from(name, V, F)
def thicken(o, t=.006): mod(o, 'SOLIDIFY', thickness=t, offset=1); return apply_mods(o)
def chain(pts, link=.035, r=.0045, name='chain'):
    """interlocked links along a path"""
    P = spline(pts, max(8, len(pts) * 8)); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; n = int(d[-1] / (link * .72)); objs = []
    for i in range(n):
        s = (i + .5) / n * d[-1]; p = np.array([np.interp(s, d, P[:, k]) for k in range(3)]); q = np.array([np.interp(min(s + .01, d[-1]), d, P[:, k]) for k in range(3)]); T = q - p; T /= np.linalg.norm(T) + 1e-9
        u = np.cross(T, [.3, .2, .9]); u /= np.linalg.norm(u); w = np.cross(T, u); u, w = (u, w) if i % 2 else (w, u); L = link / 2; W = link * .32
        ring = [p + T * (L * math.cos(a) * (1.0)) + u * W * math.sin(a) for a in np.linspace(0, 2 * math.pi, 13)]; objs.append(tube(ring, r, 5, 'lk', cap=False))
    return join(objs, name) if objs else None

# ------------------------------------------------------------------ finishing: decimate, unwrap, transfer, bake, export
def build_armature(c, name='Armature'):
    a = bpy.data.armatures.new(name); ao = link(bpy.data.objects.new(name, a)); active(ao); bpy.ops.object.mode_set(mode='EDIT')
    for b in c.order:
        j = c.J[b]; e = a.edit_bones.new(b); M = Matrix(j['R'].tolist()).to_4x4(); M.translation = Vector(j['h']); e.head = (0, 0, 0); e.tail = (0, max(j['len'], .005), 0); e.matrix = M
        if j['parent']: e.parent = a.edit_bones[j['parent']]
    bpy.ops.object.mode_set(mode='OBJECT'); return ao
def finish(c, groups, res=2048, preview=True, emis=False, ao_samples=12):
    if os.environ.get('FAST'): res, ao_samples = 1024, 3
    """groups: list of (hi_object, weight_source, target_tris)"""
    lows = []; his = []
    for hi, src, tris in groups:
        lo = hi.copy(); lo.data = hi.data.copy(); link(lo); lo.data.materials.clear(); active(lo)
        nt = sum(len(p.vertices) - 2 for p in lo.data.polygons)
        if nt > tris: mod(lo, 'DECIMATE', ratio=tris / nt, use_collapse_triangulate=True); apply_mods(lo)
        lo.vertex_groups.clear()
        if isinstance(src, str): c.bind(lo, src)
        else:
            for g in src.vertex_groups: lo.vertex_groups.new(name=g.name)
            m = mod(lo, 'DATA_TRANSFER', object=src, use_vert_data=True, data_types_verts={'VGROUP_WEIGHTS'}, vert_mapping='POLYINTERP_NEAREST'); m.layers_vgroup_select_src = 'ALL'; m.layers_vgroup_select_dst = 'NAME'; apply_mods(lo)
        lows.append(lo); his.append(hi)
    low = join(lows, c.name); hi = join(his, 'HI'); active(low)
    for a in list(low.data.attributes):
        if a.name in ('blood', 'wound', 'cavity'): low.data.attributes.remove(a)
    while low.data.uv_layers: low.data.uv_layers.remove(low.data.uv_layers[0])
    low.data.uv_layers.new(name='UVMap'); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.25, island_margin=.002, area_weight=.3); bpy.ops.uv.pack_islands(margin=.003, rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
    low.data.polygons.foreach_set('use_smooth', [True] * len(low.data.polygons)); mod(low, 'TRIANGULATE'); apply_mods(low); active(low); bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4); bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    os.makedirs(OUT, exist_ok=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 1; sc.cycles.use_denoising = False; sc.render.bake.use_selected_to_active = True; sc.render.bake.cage_extrusion = .012; sc.render.bake.max_ray_distance = .04; sc.render.bake.margin = 8
    bm = bpy.data.materials.new(c.name); bm.use_nodes = True; low.data.materials.clear(); low.data.materials.append(bm); low.data.polygons.foreach_set('material_index', [0] * len(low.data.polygons)); tn = bm.node_tree.nodes.new('ShaderNodeTexImage'); bm.node_tree.nodes.active = tn; imgs = {}
    mats = [x for x in _MATS if x.m.name in hi.data.materials]
    active(low); hi.select_set(True); bpy.context.view_layer.objects.active = low
    for ch, sp in (('color', 1), ('orm', 1), ('normal', 1)) + ((('emis', 1),) if emis else ()) + (('ao', ao_samples),):
        r = res if ch in ('color', 'normal') else res // 2; im = bpy.data.images.new(ch, r, r, float_buffer=False); im.colorspace_settings.name = 'sRGB' if ch == 'color' else 'Non-Color'; tn.image = im; sc.cycles.samples = 4 if ch in ('color', 'orm') else sp
        for x in mats: x.use(ch if ch != 'ao' else 'normal')
        bpy.ops.object.bake(type={'normal': 'NORMAL', 'ao': 'AO'}.get(ch, 'EMIT')); imgs[ch] = im
    def px(im): a = np.empty(im.size[0] * im.size[1] * 4, np.float32); im.pixels.foreach_get(a); return a.reshape(im.size[1], im.size[0], 4)
    orm = px(imgs['orm']); orm[..., 0] = px(imgs['ao'])[..., 0]
    if emis: im = imgs['emis']; im.filepath_raw = f'{WORK}/tex/{c.name}_emi.png'; im.file_format = 'PNG'; im.save()
    imgs['orm'].pixels.foreach_set(orm.ravel())
    for ch, sfx, fmt in (('color', 'col', 'PNG'), ('normal', 'nor', 'PNG'), ('orm', 'orm', 'PNG')):
        im = imgs[ch]; im.filepath_raw = f'{WORK}/tex/{c.name}_{sfx}.png'; os.makedirs(WORK + '/tex', exist_ok=True); im.file_format = fmt; im.save()
    bpy.data.objects.remove(hi, do_unlink=True); arm = build_armature(c); low.parent = arm; mod(low, 'ARMATURE', object=arm)
    for o in list(bpy.data.objects):
        if o not in (low, arm): bpy.data.objects.remove(o, do_unlink=True)
    nt = bm.node_tree; nt.nodes.remove(tn); active(arm); low.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f'{OUT}/{c.name}.glb', export_format='GLB', use_selection=True, export_animations=False, export_yup=True, export_tangents=True, export_materials='EXPORT', export_skins=True, export_all_influences=False)
    print('DONE', c.name, 'tris', sum(len(p.vertices) - 2 for p in low.data.polygons), 'bones', len(c.order))
    if preview: render_preview(c.name, low, arm)
def render_preview(name, low, arm=None, ang=(.5, -2.4, 'face'), h=None):
    sc = bpy.context.scene; m = low.data.materials[0]; nt = m.node_tree; nt.nodes.clear(); o = nt.nodes.new('ShaderNodeOutputMaterial'); p = nt.nodes.new('ShaderNodeBsdfPrincipled'); nt.links.new(p.outputs[0], o.inputs[0])
    def tex(s, cs): t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(f'{WORK}/tex/{name}_{s}.png', check_existing=False); t.image.colorspace_settings.name = cs; return t
    c = tex('col', 'sRGB'); n = tex('nor', 'Non-Color'); r = tex('orm', 'Non-Color'); s = nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(r.outputs[0], s.inputs[0]); nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(n.outputs[0], nm.inputs[1]); nt.links.new(nm.outputs[0], p.inputs['Normal']); nt.links.new(s.outputs[1], p.inputs['Roughness']); nt.links.new(s.outputs[2], p.inputs['Metallic']); nt.links.new(c.outputs[0], p.inputs['Base Color'])
    if os.path.exists(f'{WORK}/tex/{name}_emi.png'): e = tex('emi', 'Non-Color'); nt.links.new(c.outputs[0], p.inputs['Emission Color']); mu = nt.nodes.new('ShaderNodeMath'); mu.operation = 'MULTIPLY'; mu.inputs[1].default_value = 6; nt.links.new(e.outputs[0], mu.inputs[0]); nt.links.new(mu.outputs[0], p.inputs['Emission Strength'])
    p.inputs['Subsurface Weight'].default_value = .12; p.inputs['Subsurface Radius'].default_value = (.02, .006, .003)
    if arm:
        for sd, sg in (('l', 1), ('r', -1)):
            pb = arm.pose.bones.get(f'upperarm_{sd}')
            if not pb: continue
            pb.rotation_mode = 'QUATERNION'; R = pb.bone.matrix_local.to_3x3(); q = Matrix.Rotation(sg * 1.0, 3, 'Y'); pb.rotation_quaternion = (R.inverted() @ q @ R).to_quaternion()
    v = get_v(low.data); H = h or v[:, 2].max(); w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.05, .06, .08, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .25
    for e, rt, col in ((230, (-2.4, -1.9, 2.4), (1, .80, .58)), (260, (2.6, 1.6, 2.2), (.45, .62, 1)), (22, (2.2, -2.8, .8), (1, .9, .8))):
        l = bpy.data.lights.new('l', 'AREA'); l.energy = e * (H / 1.8) ** 2; l.size = .8; l.color = col; lo = link(bpy.data.objects.new('l', l)); lo.location = Vector(rt) * (H / 1.8); lo.rotation_euler = (Vector((0, 0, H * .55)) - lo.location).to_track_quat('-Z', 'Y').to_euler()
    sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.render.resolution_x = 460; sc.render.resolution_y = 640; sc.view_settings.view_transform = 'AgX'
    cam = bpy.data.cameras.new('c'); cam.lens = 55; co = link(bpy.data.objects.new('c', cam)); sc.camera = co
    for i, a in enumerate(ang):
        if a == 'face':
            hb = arm.data.bones.get('head') if arm else None; f = Vector(hb.head_local) + Vector((0, -.03, .04)) if hb else Vector((0, 0, H * .85)); r = .95 if hb else H * .6
            if hb: r *= max(1, (H - hb.head_local.z) / .32)
            co.location = f + Vector((.45 * r, -1.35 * r, .10)); co.rotation_euler = (f - co.location).to_track_quat('-Z', 'Y').to_euler(); sc.render.filepath = f'{WORK}/prev/{name}_{i}.png'; bpy.ops.render.render(write_still=True); continue
        co.location = Vector((math.sin(a) * H * 1.75, -math.cos(a) * H * 1.75, H * .62)); co.rotation_euler = (Vector((0, 0, H * .5)) - co.location).to_track_quat('-Z', 'Y').to_euler(); sc.render.filepath = f'{WORK}/prev/{name}_{i}.png'; bpy.ops.render.render(write_still=True)
_MATS = []
_oi = Mat.__init__
def _ni(s, name): _oi(s, name); _MATS.append(s)
Mat.__init__ = _ni
