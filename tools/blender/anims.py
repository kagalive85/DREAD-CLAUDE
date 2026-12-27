"""Collects the CC0 Mesh2Motion clips DREAD uses into one shared animation library GLB."""
import bpy, glob, os
SRC = '/opt/dl/anim/human/'; OUT = '/home/user/DREAD-CLAUDE/game/assets/anims/human.glb'
USE = """zombie-idle zombie-idle-2 zombie-rise zombie-run zombie-scratch zombie-walk zombie-walk-2 zombie-walk-3 zombie-yell crawl idle-a idle-subtle idle-hurt idle-listening idle-talking idle-lantern idle-shield walk walk-cautious walk-large walk-injured walk-backwards walk-stealth run-stealth jog sprint strafe-left strafe-right crouch-idle crouch-walk
rifle-fire rifle-idle rifle-reload rifle-run rifle-walk grenade-throw death-a death-b death-c death-d hit-chest hit-head hit-knockback attack-ground-pound two-handed-overhead-slam two-handed-horizontal-swing melee-hook punch-cross jump-attack sword-attack sword-regular-a sword-regular-b sword-regular-combo one-hand-slash-combo dual-wield-combo shield-oneshot shield-dash-rm sword-block
levitate-entrance levitate-idle two-hand-blast spell-simple-idle spell-simple-shoot flying-forward swim-idle swim-fwd kneel pray knock push sitting-idle sitting-talking sit-ground-crying hammering angry chest-open dizzy drunk-walk rope-pull help-one-arm singing freefall roll dodge-left dodge-right kick-front kick-breach tired-hunched turn-left-90 turn-right-90 drumming open-door""".split()
bpy.ops.wm.read_factory_settings(use_empty=True); keep = None; sc = bpy.context.scene; sc.render.fps = 30
for n in USE:
    b = set(bpy.data.objects); A = set(bpy.data.actions); bpy.ops.import_scene.gltf(filepath=SRC + n + '.glb'); new = set(bpy.data.objects) - b; arm = next(o for o in new if o.type == 'ARMATURE'); act = list(set(bpy.data.actions) - A)
    a = max(act, key=lambda x: x.frame_range[1] - x.frame_range[0]); a.name = n; a.use_fake_user = True
    for x in act:
        if x != a: bpy.data.actions.remove(x)
    # keep rotations everywhere, translation only on the pelvis
    for fc in list(a.fcurves):
        if fc.data_path.endswith('scale') or (fc.data_path.endswith('location') and 'pelvis' not in fc.data_path): a.fcurves.remove(fc)
    if keep is None:
        keep = arm
        for o in new:
            if o != arm: bpy.data.objects.remove(o, do_unlink=True)
    else:
        for o in new: bpy.data.objects.remove(o, do_unlink=True)
keep.name = 'Armature'; keep.animation_data_create(); keep.animation_data.action = None
for t in list(keep.animation_data.nla_tracks): keep.animation_data.nla_tracks.remove(t)
for n in USE: a = bpy.data.actions[n]; t = keep.animation_data.nla_tracks.new(); t.name = n; s = t.strips.new(n, 1, a); s.name = n
bpy.ops.object.select_all(action='DESELECT'); keep.select_set(True); bpy.context.view_layer.objects.active = keep
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=False, export_optimize_animation_size=True, export_yup=True); print('ANIMS', len(USE), os.path.getsize(OUT))
