#!/usr/bin/env python3
"""Write Godot .import presets so every texture is GPU-compressed with mipmaps, and normals are flagged as normals."""
import os, sys, glob
G = sys.argv[1]; HERO_NOR = {'medieval_wall_02', 'medieval_blocks_02', 'monastery_stone_floor', 'bonewall', 'biomech'}
def w(f, mode, mips=1, nor=0, limit=0, hq=0):
    p = f + '.import'; txt = f'''[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode={mode}
compress/high_quality={'true' if hq else 'false'}
compress/lossy_quality=0.8
compress/hdr_compression=1
compress/normal_map={1 if nor else 2}
compress/channel_pack=0
mipmaps/generate={'true' if mips else 'false'}
mipmaps/limit=-1
roughness/mode=0
process/fix_alpha_border=true
process/size_limit={limit}
detect_3d/compress_to=0
'''
    old = open(p).read() if os.path.exists(p) else ''
    keep = [l for l in txt.split('\n') if '=' in l]
    if all(l in old for l in keep): return 0
    open(p, 'w').write(txt); return 1
n = 0
for f in glob.glob(G + '/assets/**/*.*', recursive=True):
    if not f.endswith(('.jpg', '.png')): continue
    d = f.split('/assets/')[1].split('/')[0]; b = os.path.basename(f).rsplit('.', 1)[0]; nor = b.endswith('_nor')
    if d == 'tex':
        if b == 'noise': n += w(f, 0)
        elif b == 'paper': n += w(f, 2, hq=1)
        else: n += w(f, 2, nor=nor, limit=0 if not nor or b[:-4] in HERO_NOR else 1024)
    elif d == 'ptex': n += w(f, 2, nor=nor, limit=0 if not b.endswith('_orm') else 512)
    elif d == 'creatures': n += w(f, 2, nor=nor, limit=0 if not b.endswith(('_orm', '_emi')) else 1024)
    elif d == 'weapons': n += w(f, 2, nor=nor, hq=b.endswith('_col'))
    elif d == 'fx': n += w(f, 2, hq=1)
    else: n += w(f, 0, mips=0 if b == 'icon' else 1)
print('import presets written:', n)
