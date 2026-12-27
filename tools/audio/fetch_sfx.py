"""Fetches chosen Freesound clips via the FSD50K dataset and records licences. usage: fetch_sfx.py META_DIR OUT_DIR"""
import json, sys, os, urllib.request, concurrent.futures as cf
meta, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True)
src = json.load(open(os.path.join(os.path.dirname(__file__), "sfx_sources.json")))
m = json.load(open(meta + "/dev_clips_info_FSD50K.json"))
B = "https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/clips/dev/"
def get(i):
    p = f"{out}/{i}.wav"
    if os.path.exists(p): return
    for _ in range(4):
        try: open(p, "wb").write(urllib.request.urlopen(B + f"{i}.wav", timeout=60).read()); return
        except Exception as e: err = e
    print("FAIL", i, err)
ids = sorted({i for v in src.values() for i in v})
with cf.ThreadPoolExecutor(16) as ex: list(ex.map(get, ids))
json.dump([{"id": i, "title": m[str(i)]["title"], "by": m[str(i)]["uploader"], "license": m[str(i)]["license"]} for i in ids if str(i) in m], open(os.path.join(os.path.dirname(__file__), "sfx_credits.json"), "w"), indent=0)
print(len(ids), "clips")
