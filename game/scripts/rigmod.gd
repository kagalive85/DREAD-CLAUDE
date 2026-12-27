class_name RigMod
extends SkeletonModifier3D
## Runs after animation: severed limbs, aim pitch, head tracking, inverted crawlers, extra arms.
var e: Enemy
var aim := 0.0; var aimw := 0.0; var look := 0.0; var lookw := 0.0; var custom: Callable
func _process_modification() -> void:
	var s := get_skeleton()
	if not s or not is_instance_valid(e):
		return
	if aimw > .01 and e.bi.has("spine_02"):
		for b in ["spine_01", "spine_02", "spine_03"]:
			var i: int = e.bi[b]
			var g := s.get_bone_global_pose(i)
			s.set_bone_global_pose(i, Transform3D(Basis(Vector3.RIGHT, -aim * aimw / 3.0) * g.basis, g.origin))
	if lookw > .01 and e.bi.has("head"):
		var i: int = e.bi["neck_01"]
		var g := s.get_bone_global_pose(i)
		s.set_bone_global_pose(i, Transform3D(Basis(Vector3.UP, look * lookw) * g.basis, g.origin))
	if custom.is_valid():
		custom.call(s)
	for p in e.gone:
		var i: int = e.bi.get(Enemy.CUT[p], -1)
		if i >= 0:
			s.set_bone_pose_scale(i, Vector3.ONE * .001)
