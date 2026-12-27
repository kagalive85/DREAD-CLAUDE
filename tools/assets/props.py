"""Blender: Poly Haven glTF props -> slim GLBs (no images) + resized textures named after the material.
blender -b -P props.py -- SRC OUT_GLB OUT_TEX"""
import bpy, os, sys, json, glob
S, G, T = sys.argv[sys.argv.index('--') + 1:][:3]; os.makedirs(G, exist_ok=True); os.makedirs(T, exist_ok=True); man = {}; jobs = []
BIG = {'gothic_statue', 'large_castle_door', 'large_iron_gate', 'marble_bust_01', 'Sofa_01', 'dead_tree_trunk', 'service_pistol', 'bolt_action_rifle_7_62', 'rubber_duck_toy', 'carved_wooden_elephant'}
for d in sorted(os.listdir(S)):
    f = f'{S}/{d}/{d}.gltf'
    if not os.path.exists(f): continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    try: bpy.ops.import_scene.gltf(filepath=f)
    except Exception as e: print('FAIL', d, e); continue
    ms = [o for o in bpy.data.objects if o.type == 'MESH']; tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in ms); lim = 26000 if d in BIG else 14000
    for o in ms:
        if tris > lim:
            bpy.context.view_layer.objects.active = o; m = o.modifiers.new('d', 'DECIMATE'); m.ratio = lim / tris; bpy.ops.object.modifier_apply(modifier='d')
        while len(o.data.uv_layers) > 1: o.data.uv_layers.remove(o.data.uv_layers[-1])
    mats = {}
    g = json.load(open(f)); im = [i['uri'] for i in g.get('images', [])]; tx = [t.get('source') for t in g.get('textures', [])]
    for m in g.get('materials', []):
        p = m.get('pbrMetallicRoughness', {}); q = {}
        for k, x in (('col', p.get('baseColorTexture')), ('orm', p.get('metallicRoughnessTexture')), ('nor', m.get('normalTexture'))):
            if x: q[k] = f'{S}/{d}/' + im[tx[x['index']]]
        nm = m['name']; mats[nm] = dict(alpha=m.get('alphaMode', 'OPAQUE'), glass='KHR_materials_transmission' in m.get('extensions', {}) or 'glass' in nm.lower(), tex=list(q)); jobs.append((nm, q, 1024 if d in BIG else 512))
    for m in bpy.data.materials:
        if m.use_nodes:
            for n in list(m.node_tree.nodes):
                if n.type == 'TEX_IMAGE': m.node_tree.nodes.remove(n)
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=f'{G}/{d}.glb', export_format='GLB', export_animations=False, export_yup=True, export_tangents=True, export_image_format='NONE')
    v = [o.matrix_world @ __import__('mathutils').Vector(c) for o in ms for c in o.bound_box]; bb = [round(min(a[i] for a in v), 3) for i in range(3)] + [round(max(a[i] for a in v), 3) for i in range(3)]; man[d] = dict(mats=mats, bb=bb, tris=min(tris, lim), nodes=[o.name for o in ms])
json.dump(man, open(f'{G}/manifest.json', 'w'), indent=0); json.dump(jobs, open('/opt/work/propjobs.json', 'w')); print('PROPS', len(man))
