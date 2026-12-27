class_name Kit
extends RefCounted
## Gothic geometry builder. Everything is authored in metres; UVs are in metres; geometry is batched per chunk and material.
var root: Node3D
var surf := {}
var col := {}
var occ_v := PackedVector3Array()
var occ_i := PackedInt32Array()
var navf := PackedVector3Array()
var chunk := "a"
var mat := "stone"
var xf := Transform3D.IDENTITY
# AO, wet, corruption, sway
var vc := Color(1, 0, 0, 0)
var solid := true
var nav := true
var stack := []

func _init(r: Node3D) -> void:
	root = r
func push(t: Transform3D) -> void:
	stack.append(xf)
	xf = xf * t
func pop() -> void:
	xf = stack.pop_back()
func at(p: Vector3, ry := 0.0) -> void:
	push(Transform3D(Basis(Vector3.UP, deg_to_rad(ry)), p))
func _s(m := "") -> Array:
	var k := chunk + "|" + (m if m else mat)
	if not surf.has(k):
		surf[k] = [PackedVector3Array(), PackedVector3Array(), PackedFloat32Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array()]
	return surf[k]
func _c(a: Vector3, b: Vector3, c: Vector3) -> void:
	if not solid:
		return
	if not col.has(chunk):
		col[chunk] = PackedVector3Array()
	col[chunk].append_array([a, b, c])
	if nav:
		navf.append_array([a, b, c])

## flat quad, counter-clockwise from outside: a b c d. UV from world position.
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, m := "", cols: Array = []) -> void:
	a = xf * a
	b = xf * b
	c = xf * c
	d = xf * d
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-10:
		n = (d - a).cross(c - a)
	if n.length_squared() < 1e-10:
		return
	n = n.normalized()
	var u: Vector3
	var w: Vector3
	if absf(n.y) > .75:
		u = Vector3.RIGHT
		w = Vector3.BACK
	else:
		u = Vector3.UP.cross(n).normalized()
		w = Vector3.DOWN
	var s := _s(m)
	var i = s[0].size()
	for p in [a, b, c, d]:
		s[0].append(p)
		s[1].append(n)
		s[2].append_array([u.x, u.y, u.z, 1.0])
		s[3].append(Vector2(p.dot(u), p.dot(w)))
	if cols.size() == 4:
		s[4].append_array(cols)
	else:
		s[4].append_array([vc, vc, vc, vc])
	s[5].append_array([i, i + 1, i + 2, i, i + 2, i + 3])
	_c(a, b, c)
	_c(a, c, d)
## smooth patch from rows of points
func grid(P: Array, m := "", flip := false, uvm := 1.0, planar := false) -> void:
	var nr := P.size()
	var nc: int = P[0].size()
	var s := _s(m)
	var base = s[0].size()
	var Q := []
	for r in nr:
		var q := PackedVector3Array()
		q.resize(nc)
		for k in nc:
			q[k] = xf * P[r][k]
		Q.append(q)
	var mr := nr / 2
	var ul := PackedFloat32Array()
	ul.resize(nc)
	var vl := PackedFloat32Array()
	vl.resize(nr)
	for k in range(1, nc):
		ul[k] = ul[k - 1] + maxf(Q[mr][k].distance_to(Q[mr][k - 1]), Q[0][k].distance_to(Q[0][k - 1]))
	for r in range(1, nr):
		vl[r] = vl[r - 1] + maxf(Q[r][0].distance_to(Q[r - 1][0]), Q[r][nc / 2].distance_to(Q[r - 1][nc / 2]))
	for r in nr:
		for k in nc:
			var p: Vector3 = Q[r][k]
			var k0 := maxi(k - 1, 0)
			var k1 := mini(k + 1, nc - 1)
			var a: Vector3
			var b: Vector3 = Q[mini(r + 1, nr - 1)][k] - Q[maxi(r - 1, 0)][k]
			if (k == 0 or k == nc - 1) and Q[r][0].distance_squared_to(Q[r][nc - 1]) < 1e-6:
				a = Q[r][1] - Q[r][nc - 2]
			else:
				a = Q[r][k1] - Q[r][k0]
			var n := b.cross(a)
			n = n.normalized() if n.length_squared() > 1e-14 else Vector3.UP
			if flip:
				n = -n
			var t := a.normalized()
			s[0].append(p)
			s[1].append(n)
			s[2].append_array([t.x, t.y, t.z, -1.0 if flip else 1.0])
			s[3].append(Vector2(p.x, p.z) if planar else Vector2(ul[k], vl[r]) * uvm)
			s[4].append(vc)
	for r in nr - 1:
		for k in nc - 1:
			var i = base + r * nc + k
			var a = i
			var b = i + 1
			var c = i + nc + 1
			var d = i + nc
			if flip:
				s[5].append_array([a, c, b, a, d, c])
				_c(s[0][a], s[0][c], s[0][b])
				_c(s[0][a], s[0][d], s[0][c])
			else:
				s[5].append_array([a, b, c, a, c, d])
				_c(s[0][a], s[0][b], s[0][c])
				_c(s[0][a], s[0][c], s[0][d])

func box(c: Vector3, s: Vector3, m := "", bev := .02) -> void:
	var h := s * .5
	bev = minf(bev, minf(h.x, minf(h.y, h.z)) * .6)
	var e := h - Vector3.ONE * bev
	for ax in 3:
		for sg in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[ax] = sg
			var u := Vector3.ZERO
			u[(ax + 1) % 3] = 1.0
			var v := n.cross(u)
			var o := c + n * h
			var eu := e.dot(u.abs())
			var ev := e.dot(v.abs())
			quad(o - u * eu + v * ev, o + u * eu + v * ev, o + u * eu - v * ev, o - u * eu - v * ev, m)
	if bev < .004:
		return
	var ss := solid
	solid = false
	for ax in 3:
		var a1 := (ax + 1) % 3
		var a2 := (ax + 2) % 3
		for s1 in [-1.0, 1.0]:
			for s2 in [-1.0, 1.0]:
				var d := Vector3.ZERO
				d[ax] = e[ax]
				var p1 := c
				p1[a1] += s1 * h[a1]
				p1[a2] += s2 * e[a2]
				var p2 := c
				p2[a1] += s1 * e[a1]
				p2[a2] += s2 * h[a2]
				if s1 * s2 > 0:
					quad(p1 - d, p1 + d, p2 + d, p2 - d, m)
				else:
					quad(p1 + d, p1 - d, p2 - d, p2 + d, m)
	solid = ss
## pointed-arch outline in 2D (x across, y up), left foot to right foot
static func arch2(w: float, hs: float, ha: float, n := 7) -> PackedVector2Array:
	var a := w * .5
	var r := maxf(ha - hs, .01)
	var R := (a * a + r * r) / (2.0 * a)
	var out := PackedVector2Array([Vector2(-a, 0)])
	var end := atan2(r, a - R + 0.0) if R < a else PI - atan2(r, R - a)
	for i in n + 1:
		var th := PI + (end - PI) * i / n if R >= a else PI - (PI - atan2(r, a - R)) * i / n
		out.append(Vector2(-a + R + cos(th) * R, hs + sin(th) * R))
	for i in range(out.size() - 2, -1, -1):
		out.append(Vector2(-out[i].x, out[i].y))
	return out
## wall from a to b (x,z plane), h high, th thick, centred. openings: {x, w, h, y, arch, trim}
func wall(a: Vector3, b: Vector3, h: float, th := .6, ops: Array = [], m := "", trim := "") -> void:
	var L := a.distance_to(b)
	var d := (b - a) / L
	var ry := atan2(-d.z, d.x)
	push(Transform3D(Basis(Vector3.UP, ry), a))
	var z := th * .5
	var x0 := 0.0
	ops = ops.duplicate()
	ops.sort_custom(func(p, q): return p.x < q.x)
	# bottom a->b ya,yb ; top yd(a) yc(b)
	var face := func(xa: float, xb: float, ya: float, yb: float, yc: float, yd: float):
		quad(Vector3(xa, yd, z), Vector3(xb, yc, z), Vector3(xb, yb, z), Vector3(xa, ya, z), m)
		quad(Vector3(xb, yc, -z), Vector3(xa, yd, -z), Vector3(xa, ya, -z), Vector3(xb, yb, -z), m)
	var span := func(xa: float, xb: float):
		if xb - xa < .001:
			return
		face.call(xa, xb, 0.0, 0.0, h, h)
		var i := occ_v.size()
		occ_v.append_array([xf * Vector3(xa, 0, 0), xf * Vector3(xb, 0, 0), xf * Vector3(xb, h, 0), xf * Vector3(xa, h, 0)])
		occ_i.append_array([i, i + 1, i + 2, i, i + 2, i + 3])
	for o in ops:
		var w: float = o.w
		var ox: float = o.x
		var oy: float = o.get("y", 0.0)
		var oh: float = o.h
		span.call(x0, ox - w * .5)
		x0 = ox + w * .5
		var P: PackedVector2Array
		if o.get("arch", true):
			P = arch2(w, oh - minf(w * .8, oh * .5), oh, 7)
		else:
			P = PackedVector2Array([Vector2(-w * .5, 0), Vector2(-w * .5, oh), Vector2(w * .5, oh), Vector2(w * .5, 0)])
		if oy > .001:
			face.call(ox - w * .5, x0, 0.0, 0.0, oy, oy)
			quad(Vector3(ox - w * .5, oy, -z), Vector3(x0, oy, -z), Vector3(x0, oy, z), Vector3(ox - w * .5, oy, z), m)
		for i in P.size() - 1:
			var p := P[i] + Vector2(ox, oy)
			var q := P[i + 1] + Vector2(ox, oy)
			if q.x - p.x > .0005:
				face.call(p.x, q.x, p.y, q.y, h, h)
			quad(Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), Vector3(q.x, q.y, -z), Vector3(p.x, p.y, -z), m)
		if o.get("trim", true) and w > .5:
			arch_trim(Vector3(ox, oy, 0), P, z, .16 if w < 2 else .24, trim if trim else m)
	span.call(x0, L)
	quad(Vector3(0, h, -z), Vector3(L, h, -z), Vector3(L, h, z), Vector3(0, h, z), m)
	quad(Vector3(0, h, -z), Vector3(0, h, z), Vector3(0, 0, z), Vector3(0, 0, -z), m)
	quad(Vector3(L, h, z), Vector3(L, h, -z), Vector3(L, 0, -z), Vector3(L, 0, z), m)
	pop()
func arch_trim(o: Vector3, P: PackedVector2Array, z: float, s: float, m := "") -> void:
	var ss := solid
	solid = false
	for sg in [1.0, -1.0]:
		var path := PackedVector3Array()
		for p in P:
			path.append(o + Vector3(p.x, p.y, sg * z))
		sweep(path, [Vector2(-s * .15, -.02), Vector2(-s * .15, s * .42), Vector2(s * .12, s * .55), Vector2(s * .3, s * .30), Vector2(s * .55, s * .50), Vector2(s * .85, s * .34), Vector2(s, -.02)], Vector3(0, 0, sg), m, true)
	solid = ss
## sweep a 2D profile (x: sideways/outward, y: along 'up') down a path
func sweep(path: PackedVector3Array, prof: Array, up := Vector3.UP, m := "", hard := false, closed := false) -> void:
	var n := path.size()
	var rows := []
	for i in n:
		var t := (path[mini(i + 1, n - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := up.cross(t).normalized() if absf(up.dot(t)) < .999 else Vector3.RIGHT
		var u2 := t.cross(side).normalized()
		var row := PackedVector3Array()
		var k := 1.0
		if i > 0 and i < n - 1:
			k = 1.0 / maxf(sqrt((1.0 + (path[i] - path[i - 1]).normalized().dot((path[i + 1] - path[i]).normalized())) * .5), .5)
		for p in prof:
			row.append(path[i] + side * p.x * k + u2 * p.y)
		if closed:
			row.append(row[0])
		rows.append(row)
	if hard:
		for j in rows[0].size() - 1:
			var R := []
			for r in rows:
				R.append(PackedVector3Array([r[j], r[j + 1]]))
			grid(R, m)
	else:
		grid(rows, m)
func lathe(p: Vector3, prof: Array, seg := 16, m := "", hard := true) -> void:
	var step := func(a, b):
		var R := []
		for q in [a, b]:
			var row := PackedVector3Array()
			for i in seg + 1:
				var an := TAU * i / seg
				row.append(p + Vector3(cos(an) * q.x, q.y, sin(an) * q.x))
			R.append(row)
		grid(R, m, true)
	if hard:
		for i in prof.size() - 1:
			step.call(prof[i], prof[i + 1])
	else:
		var R := []
		for q in prof:
			var row := PackedVector3Array()
			for i in seg + 1:
				var an := TAU * i / seg
				row.append(p + Vector3(cos(an) * q.x, q.y, sin(an) * q.x))
			R.append(row)
		grid(R, m, true)
func cyl(p: Vector3, r: float, h: float, seg := 12, m := "") -> void:
	lathe(p, [Vector2(r, 0), Vector2(r, h)], seg, m)
func pipe(path: PackedVector3Array, r: float, m := "", seg := 8) -> void:
	var pr := []
	for i in seg:
		pr.append(Vector2(cos(-TAU * i / seg), sin(-TAU * i / seg)) * r)
	sweep(path, pr, Vector3.UP if absf((path[-1] - path[0]).normalized().y) < .9 else Vector3.RIGHT, m, false, true)

## columns: "cluster" gothic pier, "round", "square", "bone", "rib"
func column(p: Vector3, h: float, r := .45, kind := "cluster", m := "") -> void:
	var ss := solid
	match kind:
		"cluster":
			box(p + Vector3(0, .15, 0), Vector3(r * 3.1, .3, r * 3.1), m, .05)
			solid = false
			lathe(p, [Vector2(r * 1.5, .3), Vector2(r * 1.42, .42), Vector2(r * 1.28, .46), Vector2(r * 1.30, .56), Vector2(r * 1.05, .66)], 16, m)
			solid = ss
			lathe(p, [Vector2(r * .86, .6), Vector2(r * .86, h - .7)], 12, m)
			solid = false
			for i in 8:
				var a := TAU * i / 8.0
				var q := p + Vector3(cos(a), 0, sin(a)) * r * (.98 if i % 2 == 0 else .84)
				var rr := r * (.26 if i % 2 == 0 else .16)
				lathe(q, [Vector2(rr, .5), Vector2(rr, h - .66)], 8, m)
				if h > 6:
					lathe(q, [Vector2(rr, h * .5 - .08), Vector2(rr * 1.35, h * .5 - .03), Vector2(rr * 1.35, h * .5 + .03), Vector2(rr, h * .5 + .08)], 8, m)
			lathe(p, [Vector2(r * 1.05, h - .74), Vector2(r * 1.22, h - .70), Vector2(r * 1.22, h - .64), Vector2(r * 1.08, h - .58), Vector2(r * 1.24, h - .36), Vector2(r * 1.58, h - .20)], 16, m)
			box(p + Vector3(0, h - .1, 0), Vector3(r * 3.3, .2, r * 3.3), m, .04)
		"round":
			lathe(p, [Vector2(r * 1.45, 0), Vector2(r * 1.45, .18), Vector2(r * 1.25, .26), Vector2(r * 1.22, .36), Vector2(r, .44), Vector2(r * .97, h - .5), Vector2(r * 1.12, h - .46), Vector2(r * 1.08, h - .38), Vector2(r * 1.5, h - .14), Vector2(r * 1.5, h)], 16, m)
		"square":
			box(p + Vector3(0, h * .5, 0), Vector3(r * 2, h, r * 2), m, .05)
			box(p + Vector3(0, .14, 0), Vector3(r * 2.4, .28, r * 2.4), m, .04)
			box(p + Vector3(0, h - .14, 0), Vector3(r * 2.5, .28, r * 2.5), m, .04)
		# vertebral column
		"bone":
			var n := int(h / (r * .95))
			lathe(p, [Vector2(r * .55, 0), Vector2(r * .55, h)], 8, m)
			solid = false
			for i in n:
				var y := (i + .5) * h / n
				var tw := i * .13
				lathe(p + Vector3(0, y, 0), [Vector2(r * .5, -r * .42), Vector2(r * .98, -r * .30), Vector2(r * .82, 0), Vector2(r * .98, r * .30), Vector2(r * .5, r * .42)], 10, m)
				if i % 1 == 0:
					for k in 3:
						var a := tw + TAU * k / 3.0
						var dr := Vector3(cos(a), 0, sin(a))
						var o := p + Vector3(0, y, 0)
						sweep(PackedVector3Array([o + dr * r * .6, o + dr * r * 1.25 + Vector3(0, -.05, 0), o + dr * r * 1.75 + Vector3(0, -r * .5, 0)]), [Vector2(-r * .13, -r * .1), Vector2(r * .13, -r * .1), Vector2(0, r * .16)], Vector3.UP, m, true, true)
	solid = ss
## pointed quadripartite rib vault over a rectangle
func vault(x0: float, z0: float, x1: float, z1: float, y0: float, y1: float, m := "", rm := "", rib := .16, n := 10) -> void:
	var ss := solid
	solid = false
	var cx := (x0 + x1) * .5
	var cz := (z0 + z1) * .5
	var hx := (x1 - x0) * .5
	var hz := (z1 - z0) * .5
	var a := 1.0
	var r := (y1 - y0)
	var R := (a * a + r * r) / (2 * a)
	var f := func(u: float) -> float:
		u = clampf(absf(u), 0, 1)
		return y0 + r * pow(maxf(1.0 - pow(u, 2.1), 0.0), .62)
	var rows := []
	for j in n * 2 + 1:
		var v := float(j) / n - 1.0
		var row := PackedVector3Array()
		for i in n * 2 + 1:
			var u := float(i) / n - 1.0
			row.append(Vector3(cx + u * hx, maxf(f.call(u), f.call(v)), cz + v * hz))
		rows.append(row)
	grid(rows, m, true, 1.0, false)
	if rib > 0:
		var pr := [Vector2(-rib * .7, .05), Vector2(-rib * .7, -rib * .5), Vector2(-rib * .3, -rib * .9), Vector2(0, -rib * 1.35), Vector2(rib * .3, -rib * .9), Vector2(rib * .7, -rib * .5), Vector2(rib * .7, .05)]
		var rmm := rm if rm else m
		for sg in [1.0, -1.0]:
			var p := PackedVector3Array()
			for i in 17:
				var u := i / 8.0 - 1.0
				p.append(Vector3(cx + u * hx, f.call(u) - .02, cz + sg * u * hz))
			sweep(p, pr, Vector3.UP, rmm)
		for e in [[Vector3(x0, 0, z0), Vector3(x1, 0, z0)], [Vector3(x0, 0, z0), Vector3(x0, 0, z1)], [Vector3(x0, 0, z1), Vector3(x1, 0, z1)], [Vector3(x1, 0, z0), Vector3(x1, 0, z1)]]:
			var p := PackedVector3Array()
			for i in 15:
				var u := i / 7.0 - 1.0
				var q: Vector3 = e[0].lerp(e[1], i / 14.0)
				q.y = f.call(u) - .02
				p.append(q)
			sweep(p, pr, Vector3.UP, rmm)
		lathe(Vector3(cx, y1 - rib * 1.9, cz), [Vector2(0, 0), Vector2(rib * 1.2, .02), Vector2(rib * 1.6, rib * .8), Vector2(rib * 1.3, rib * 1.6)], 10, rmm)
	solid = ss
## barrel vault corridor lid along +z from z0 to z1
func barrel(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, m := "", ribs := 0.0, rm := "") -> void:
	var P := arch2(x1 - x0, 0.0, y1 - y0, 8)
	var cx := (x0 + x1) * .5
	var L := z1 - z0
	var n := maxi(int(L / 2.0), 1)
	var rows := []
	var ss := solid
	solid = false
	for j in n + 1:
		var row := PackedVector3Array()
		for i in range(1, P.size() - 1):
			row.append(Vector3(cx + P[i].x, y0 + P[i].y, z0 + L * j / n))
		rows.append(row)
	grid(rows, m, true)
	if ribs > 0:
		var k := maxi(int(round(L / ribs)), 1)
		for j in k + 1:
			var path := PackedVector3Array()
			for i in range(1, P.size() - 1):
				path.append(Vector3(cx + P[i].x, y0 + P[i].y, z0 + L * j / k))
			sweep(path, [Vector2(-.16, .06), Vector2(-.16, -.12), Vector2(-.06, -.24), Vector2(.06, -.24), Vector2(.16, -.12), Vector2(.16, .06)], Vector3.UP, rm if rm else m, true)
	solid = ss
func floor(x0: float, z0: float, x1: float, z1: float, y := 0.0, m := "", bump := 0.0, cell := 1.0, hole := Callable()) -> void:
	if bump <= 0.0 and not hole.is_valid():
		quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), m)
		return
	var nx := maxi(int(round((x1 - x0) / cell)), 1)
	var nz := maxi(int(round((z1 - z0) / cell)), 1)
	var ns := FastNoiseLite.new()
	ns.frequency = .22
	ns.seed = 7
	var h := func(i: int, j: int) -> Vector3:
		var x := x0 + (x1 - x0) * i / nx
		var z := z0 + (z1 - z0) * j / nz
		return Vector3(x, y + ns.get_noise_2d(x, z) * bump * 1.6, z)
	if not hole.is_valid():
		var rows := []
		for j in nz + 1:
			var row := PackedVector3Array()
			for i in nx + 1:
				row.append(h.call(i, j))
			rows.append(row)
		grid(rows, m, false, 1.0, true)
		return
	for j in nz:
		for i in nx:
			if not hole.call(x0 + (x1 - x0) * (i + .5) / nx, z0 + (z1 - z0) * (j + .5) / nz):
				quad(h.call(i, j), h.call(i + 1, j), h.call(i + 1, j + 1), h.call(i, j + 1), m)
func ceil(x0: float, z0: float, x1: float, z1: float, y: float, m := "") -> void:
	quad(Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0), m)
## stairs between two points; collision is a smooth ramp
func stairs(a: Vector3, b: Vector3, w: float, m := "", step := .19, sides := true) -> void:
	var d := b - a
	var run := Vector3(d.x, 0, d.z)
	var L := run.length()
	var n := maxi(int(round(absf(d.y) / step)), 1)
	push(Transform3D(Basis(Vector3.UP, atan2(-run.x, -run.z)), a))
	var sg := signf(d.y)
	var hy := absf(d.y) / n
	var tr := L / n
	var ss := solid
	solid = false
	for i in n:
		var z0 := -i * tr
		var z1 := -(i + 1) * tr
		var y0 := (i if sg > 0 else -i) * hy
		var y1 := ((i + 1) if sg > 0 else -(i + 1)) * hy
		var y := y1
		quad(Vector3(-w / 2, y, z1), Vector3(w / 2, y, z1), Vector3(w / 2, y, z0 + .025 * sg), Vector3(-w / 2, y, z0 + .025 * sg), m)
		if sg > 0:
			quad(Vector3(-w / 2, y1, z0 + .025), Vector3(w / 2, y1, z0 + .025), Vector3(w / 2, y0, z0), Vector3(-w / 2, y0, z0), m)
		else:
			quad(Vector3(w / 2, y0, z0 - .025), Vector3(-w / 2, y0, z0 - .025), Vector3(-w / 2, y1, z0), Vector3(w / 2, y1, z0), m)
		if sides:
			for s in [-1.0, 1.0]:
				var x: float = s * w / 2
				var lo := -1.2 + minf(0, d.y)
				if s > 0:
					quad(Vector3(x, y, z0), Vector3(x, y, z1), Vector3(x, lo, z1), Vector3(x, lo, z0), m)
				else:
					quad(Vector3(x, y, z1), Vector3(x, y, z0), Vector3(x, lo, z0), Vector3(x, lo, z1), m)
	solid = ss
	var p := [Vector3(-w / 2, d.y, -L), Vector3(w / 2, d.y, -L), Vector3(w / 2, 0, 0), Vector3(-w / 2, 0, 0)].map(func(q): return xf * q)
	_c(p[0], p[1], p[2])
	_c(p[0], p[2], p[3])
	pop()
## organic passage: pts = [[pos, rx, ry], ...]; inward-facing, flattened floor
func tunnel(pts: Array, m := "", fm := "", amp := .35, seg := 20, step := .8, flat := .62) -> void:
	var cv := Curve3D.new()
	var rad := []
	var ns := FastNoiseLite.new()
	ns.frequency = .28
	ns.fractal_octaves = 3
	ns.seed = hash(str(pts[0][0]))
	for i in pts.size():
		var p: Vector3 = pts[i][0]
		var t: Vector3 = (pts[mini(i + 1, pts.size() - 1)][0] - pts[maxi(i - 1, 0)][0]) * .17
		cv.add_point(p, -t, t)
		rad.append(Vector2(pts[i][1], pts[i][2]))
	var L := cv.get_baked_length()
	var n := maxi(int(L / step), 2)
	var W := []
	var F := []
	var offs := [0.0]
	for i in range(1, pts.size()):
		offs.append(cv.get_closest_offset(pts[i][0]))
	for j in n + 1:
		var s := L * j / n
		var p := cv.sample_baked(s, true)
		var t := (cv.sample_baked(minf(s + .3, L), true) - cv.sample_baked(maxf(s - .3, 0), true)).normalized()
		var side := Vector3(-t.z, 0, t.x).normalized()
		var up := Vector3.UP
		var k := 0
		while k < offs.size() - 2 and s > offs[k + 1]:
			k += 1
		var R: Vector2 = rad[k].lerp(rad[k + 1], smoothstep(offs[k], offs[k + 1], s))
		var fade := smoothstep(0.0, 1.2, s) * smoothstep(0.0, 1.2, L - s)
		var row := PackedVector3Array()
		var fr := PackedVector3Array()
		for i in seg + 1:
			var a := PI * (-.18 + 1.36 * i / seg)
			var dirv := side * cos(a) * R.x + up * (sin(a) * R.y)
			var q := p + dirv
			var o := ns.get_noise_3dv(xf * q) * amp * fade * 1.7
			q += dirv.normalized() * o
			q.y = maxf(q.y, p.y - .25)
			row.append(q)
		for i in 7:
			var u := i / 6.0
			var q := row[0].lerp(row[seg], u)
			q.y = p.y + ns.get_noise_2d((xf * q).x * 1.3, (xf * q).z * 1.3) * amp * .28 * fade - .02
			fr.append(q)
		W.append(row)
		F.append(fr)
	grid(W, m, true)
	grid(F, fm if fm else m, false)
## free-standing organic mass
func blob(p: Vector3, r: Vector3, m := "", amp := .3, seg := 14) -> void:
	var ns := FastNoiseLite.new()
	ns.frequency = .5
	ns.seed = hash(str(p))
	var rows := []
	for j in seg / 2 + 1:
		var row := PackedVector3Array()
		var b := PI * j / (seg / 2)
		for i in seg + 1:
			var a := TAU * (i % seg) / seg
			var d := Vector3(cos(a) * sin(b), cos(b), sin(a) * sin(b))
			row.append(p + d * r * (1.0 + ns.get_noise_3dv(d * 2.0 + p) * amp * 1.8))
		rows.append(row)
	grid(rows, m, true)

func commit(L: Node) -> void:
	for k in surf:
		var s: Array = surf[k]
		var kv: PackedStringArray = k.split("|")
		if s[0].is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = s[0]
		arr[Mesh.ARRAY_NORMAL] = s[1]
		arr[Mesh.ARRAY_TANGENT] = s[2]
		arr[Mesh.ARRAY_TEX_UV] = s[3]
		arr[Mesh.ARRAY_COLOR] = s[4]
		arr[Mesh.ARRAY_INDEX] = s[5]
		var me := ArrayMesh.new()
		me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.mesh = me
		mi.material_override = M.arch(kv[1]) if Mats_has(kv[1]) else M.c.get(kv[1])
		mi.name = "geo_" + kv[0] + "_" + kv[1]
		mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		root.add_child(mi)
	for k in col:
		var b := StaticBody3D.new()
		b.collision_layer = 1
		b.collision_mask = 0
		b.name = "col_" + k
		var c := CollisionShape3D.new()
		var sh := ConcavePolygonShape3D.new()
		sh.backface_collision = true
		sh.set_faces(col[k])
		c.shape = sh
		b.add_child(c)
		root.add_child(b)
	if occ_v.size():
		var o := OccluderInstance3D.new()
		var ao := ArrayOccluder3D.new()
		ao.set_arrays(occ_v, occ_i)
		o.occluder = ao
		root.add_child(o)
	surf.clear()
	col.clear()
	occ_v.clear()
	occ_i.clear()
func Mats_has(n: String) -> bool:
	return M.P.has(n)
