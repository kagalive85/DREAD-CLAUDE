#!/usr/bin/env python3
"""Expand compact GDScript (several statements per line, inline blocks) into one statement per line.
Usage: gdexpand.py file.gd [...]   Rewrites in place; running it twice changes nothing."""
import re, sys

KW = re.compile(r'(if|elif|else|for|while|match|func|static func|class)\b')

def scan(s):
    """yield (index, char, depth) for code characters outside strings; '#' ends the line"""
    i, d, n = 0, 0, len(s)
    while i < n:
        c = s[i]
        if c in '"\'':
            q = s[i:i + 3] if s[i:i + 3] in ('"""', "'''") else c
            i += len(q)
            while i < n and s[i:i + len(q)] != q: i += 2 if s[i] == '\\' else 1
            i += len(q); continue
        if c == '#': yield i, '#', d; return
        if c in '([{': yield i, c, d; d += 1; i += 1; continue
        if c in ')]}': d -= 1; yield i, c, d; i += 1; continue
        yield i, c, d; i += 1

def uncomment(s):
    for i, c, _ in scan(s):
        if c == '#': return s[:i].rstrip(), s[i:]
    return s.rstrip(), ''

def header_end(s):
    """index just past the colon that opens a block at the start of statement s, else -1"""
    kw = KW.match(s); decl = re.match(r'(@\w+(\([^)]*\))?\s+)*(static\s+)?(var|const|signal|enum)\b', s); lam = None
    if not kw:
        for i, c, d in scan(s):
            if d == 0 and c == 'f' and re.match(r'func\s*\(', s[i:]) and (i == 0 or not (s[i - 1].isalnum() or s[i - 1] == '_')): lam = i; break
            if d == 0 and c == ';': break
    if decl and lam is None: return -1
    for i, c, d in scan(s):
        if d or (lam is not None and i < lam): continue
        if c == ';': return -1
        if c == ':' and s[i + 1:i + 2] != '=': return i + 1
    return -1

def split(s):
    for i, c, d in scan(s):
        if c == ';' and d == 0: return s[:i].strip(), s[i + 1:].strip()
    return s.strip(), ''

def expand(code, lvl, out):
    nest = 0
    while code:
        h = header_end(code)
        if h > 0:
            head, rest = code[:h].strip(), code[h:].strip(); out.append((lvl, head))
            if head.startswith(('if', 'elif')): nest += 1
            if not rest: return nest
            lvl += 1; code = rest; continue
        a, code = split(code)
        if a: out.append((lvl, a))
    return nest

def run(path):
    src = open(path).read().split('\n'); out = []; prev = None; buf = ''; bl = 0; warn = []; in_cls = {0}; shift = []
    for n, raw in enumerate(src, 1):
        if not raw.strip(): 
            if not buf: out.append(None)
            continue
        ind = len(raw) - len(raw.lstrip('\t')); body = raw.strip()
        if buf: body = buf + ' ' + body; ind = bl
        while shift and ind <= shift[-1][0]: shift.pop()
        real = ind; ind += sum(x[1] for x in shift)
        code, com = uncomment(body)
        dep = 0
        for _, c, d in scan(code): dep = d + 1 if c in '([{' else (d if c in ')]}' else dep)
        if dep > 0 and not com and not buf and re.match(r'(const|var|static var)\b', code): # keep multi-line tables as written
            buf = ''; out.append((ind, code, 'raw')); keep.append(1); continue
        if keep:
            out.append(('verb', raw)); tot = 0
            depth[0] += sum((c in '([{') - (c in ')]}') for _, c, _ in scan(raw)); 
            if depth[0] <= 0: keep.clear()
            continue
        if com: out.append((ind, com))
        if not code: continue
        # class-level declarations stay on one line
        if re.match(r'(static )?var ', code) and header_end(code) < 0 and ind in in_cls and not infunc(out, ind): out.append((ind, code)); prev = None; continue
        t = []; k = expand(code, ind, t)
        if prev and prev[1] > 1 and re.match(r'(else|elif)\b', code) and prev[0] == ind: warn.append((n, code[:70]))
        out += t; prev = (ind, k); extra = t[-1][0] - ind
        if extra > 0 and t[-1][1].endswith(':'): shift.append((real, extra))
    txt = []; blank = False
    for o in out:
        if o is None:
            if not blank: txt.append('')
            blank = True; continue
        blank = False
        txt.append(o[1] if o[0] == 'verb' else '\t' * o[0] + o[1])
    open(path, 'w').write('\n'.join(txt).rstrip('\n') + '\n')
    for w in warn: print(f'{path}:{w[0]}: ambiguous else: {w[1]}')

keep = []; depth = [0]
def infunc(out, ind):
    for o in reversed(out):
        if o is None or o[0] == 'verb': continue
        if o[0] < ind: return not o[1].startswith('class ')
    return False

for p in sys.argv[1:]:
    # multi-line bracketed tables (const X := {...}) are passed through untouched
    keep.clear(); depth[0] = 0
    L = open(p).read().split('\n'); res = []; i = 0; pend = []
    import tempfile, os
    segs = []; cur = []
    while i < len(L):
        d = sum((c in '([{') - (c in ')]}') for _, c, _ in scan(L[i]))
        if d > 0:
            j = i; tot = d
            while tot > 0 and j + 1 < len(L): j += 1; tot += sum((c in '([{') - (c in ')]}') for _, c, _ in scan(L[j]))
            segs.append(('c', cur)); segs.append(('v', L[i:j + 1])); cur = []; i = j + 1; continue
        cur.append(L[i]); i += 1
    segs.append(('c', cur)); mark = {}; flat = []
    for k, s in segs:
        if k == 'v': t = '\t' * (len(s[0]) - len(s[0].lstrip('\t'))); key = f'__RAW{len(mark)}__'; mark[key] = s; flat.append(t + key)
        else: flat += s
    open(p, 'w').write('\n'.join(flat)); run(p); o = open(p).read().split('\n'); fin = []
    for l in o: fin += mark[l.strip()] if l.strip() in mark else [l]
    open(p, 'w').write('\n'.join(fin))
