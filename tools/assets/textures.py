"""Packs Poly Haven scans for the game: albedo 2K, normal 2K, ORM 1K."""
import sys, os, glob
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
S, D = sys.argv[1:3]; os.makedirs(D, exist_ok=True)
def go(f):
    n = os.path.basename(f)[:-9]
    for t, r, q in (('diff', 2048, 88), ('nor', 2048, 90), ('arm', 1024, 88)):
        Image.open(f'{S}/{n}_{t}.jpg').convert('RGB').resize((r, r), Image.LANCZOS).save(f'{D}/{n}_{t}.jpg', quality=q, subsampling=0 if t == 'nor' else 2)
if __name__ == '__main__':
    with ProcessPoolExecutor(3) as ex: list(ex.map(go, glob.glob(S + '/*_diff.jpg')))
