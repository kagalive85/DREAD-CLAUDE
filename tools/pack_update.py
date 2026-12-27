#!/usr/bin/env python3
"""Make a self-updating DREAD.exe: python3 tools/pack_update.py <new DREAD.exe> <new DREAD.pck> <base manifest> <out.exe>

Puts every file that is new or changed since the released DREAD.pck (and all start-up files) in a small pack at the
end of the exe. scripts/boot.gd then loads DREAD.pck underneath it. `manifest <pck>` prints a base manifest."""
import struct, sys

ALWAYS = ("project.binary", ".godot/global_script_class_cache.cfg", ".godot/uid_cache.bin", "main.tscn", "scripts/")


def read_dir(f):
    f.seek(0)
    h = f.read(112)
    assert h[:4] == b"GDPC", "not a pack"
    ver, _, _, _, flags = struct.unpack("<5I", h[4:24])
    base, diro = struct.unpack("<QQ", h[24:40])
    assert ver in (3, 4) and flags == 2, (ver, flags)
    f.seek(diro)
    d = f.read()
    n, o, out = struct.unpack_from("<I", d, 0)[0], 4, []
    for _ in range(n):
        l = struct.unpack_from("<I", d, o)[0]
        raw = d[o + 4:o + 4 + l]
        o += 4 + l
        a, s = struct.unpack_from("<QQ", d, o)
        out.append((raw.rstrip(b"\0").decode(), raw, base + a, s, d[o + 16:o + 32], d[o + 32:o + 36]))
        o += 36
    return h, out


def main():
    if sys.argv[1] == "manifest":
        with open(sys.argv[2], "rb") as f:
            for e in sorted(read_dir(f)[1]):
                print(e[4].hex(), e[0])
        return
    exe, pck, man, out = sys.argv[1:5]
    old = dict(reversed(l.rstrip("\n").split(" ", 1)) for l in open(man))
    with open(pck, "rb") as f:
        h, files = read_dir(f)
        keep = [e for e in files if old.get(e[0]) != e[4].hex() or e[0].startswith(ALWAYS) or "-main.scn" in e[0]]
        body, table = bytearray(), bytearray(struct.pack("<I", len(keep)))
        for path, raw, at, size, md5, fl in keep:
            f.seek(at)
            table += struct.pack("<I", len(raw)) + raw + struct.pack("<QQ", len(body), size) + md5 + fl
            body += f.read(size)
            body += b"\0" * (-len(body) % 16)
    pack = bytearray(h)
    pack[24:40] = struct.pack("<QQ", 112, 112 + len(body))
    pack += body + table
    pack += b"\0" * (-len(pack) % 8)
    x = open(exe, "rb").read()
    x += b"\0" * (-len(x) % 16)
    open(out, "wb").write(x + pack + struct.pack("<Q", len(pack)) + b"GDPC")
    changed = [e[0] for e in keep if e[0] in old and old[e[0]] != e[4].hex()]
    fresh = [e[0] for e in keep if e[0] not in old]
    print(f"{len(keep)} files, {len(pack) / 1e6:.2f} MB inside the exe; {len(changed)} changed, {len(fresh)} new")
    print("  not scripts:", [p for p in changed + fresh if not p.startswith(("scripts/", ".godot/"))][:20])


main()
