#!/usr/bin/env python3
"""Baked PNGs from the Blender forge -> shipping JPGs. totex.py SRC GAME [names...]"""
import sys, os
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
S, G = sys.argv[1:3]
CRE = 'abbot anselm answerer arms cantor congregation diver doorbearer drowned fathom flagellant gorger lamprey maud organist raft seraph shade shriven suppliant'.split()
def one(a):
    n, k = a; f = f'{S}/{n}_{k}.png'
    if not os.path.exists(f): return None
    d = 'creatures' if n in CRE else 'weapons'; im = Image.open(f).convert('RGB')
    if k in ('orm', 'emi') and im.width > 1024: im = im.resize((1024, 1024), Image.LANCZOS)
    o = f'{G}/assets/{d}/{n}_{k}.jpg'
    if k == 'emi' and max(e[1] for e in im.getextrema()) < 12: return n + ' (no emission)'
    im.save(o, quality=92 if k != 'nor' else 94, subsampling=0 if k == 'nor' else 2); return n + '_' + k
names = sys.argv[3:] or sorted({f.rsplit('_', 1)[0] for f in os.listdir(S)})
with ProcessPoolExecutor(3) as p: r = list(p.map(one, [(n, k) for n in names for k in ('col', 'nor', 'orm', 'emi')]))
print(len([x for x in r if x]), 'textures')
