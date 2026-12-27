extends Node
## Sound: pooled 3D voices, reverb zones, Hush filtering, adaptive three-stem music, voice queue with subtitles.
var lib := {}
var p2: Array[AudioStreamPlayer] = []
var p3: Array[AudioStreamPlayer3D] = []
var i2 := 0
var i3 := 0
var loops := {}
# stem -> player
var mus := {}
var mus_track := ""
var mus_state := 0
var mus_vol := {a = 0.0, t = 0.0, c = 0.0}
var mus_duck := 0.0
var sting_t := 0.0
var vq := []
var vcur := {}
var vo: AudioStreamPlayer
var vo3: AudioStreamPlayer3D
var voice := {}
var rev: AudioEffectReverb
var lp: AudioEffectLowPassFilter
var mlp: AudioEffectLowPassFilter
var pitch_fx: AudioEffectPitchShift
var last := {}
const AD := "res://audio/"

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Music", "SFX", "World", "Voice", "UI"]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, b)
		AudioServer.set_bus_send(i, "SFX" if b == "World" else "Master")
	rev = AudioEffectReverb.new()
	rev.room_size = .7
	rev.damping = .45
	rev.wet = .22
	rev.dry = .95
	rev.predelay_msec = 38
	lp = AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 20000
	mlp = AudioEffectLowPassFilter.new()
	mlp.cutoff_hz = 20000
	AudioServer.add_bus_effect(AudioServer.get_bus_index("World"), lp)
	AudioServer.add_bus_effect(AudioServer.get_bus_index("World"), rev)
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), mlp)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -.5
	AudioServer.add_bus_effect(0, lim)
	for i in 14:
		var a := AudioStreamPlayer.new()
		a.bus = "SFX"
		add_child(a)
		p2.append(a)
	for i in 44:
		var a := AudioStreamPlayer3D.new()
		a.bus = "World"
		a.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		a.attenuation_filter_cutoff_hz = 6500
		a.attenuation_filter_db = -18
		a.panning_strength = 1.15
		add_child(a)
		p3.append(a)
	vo = AudioStreamPlayer.new()
	vo.bus = "Voice"
	add_child(vo)
	vo3 = AudioStreamPlayer3D.new()
	vo3.bus = "World"
	vo3.unit_size = 14
	add_child(vo3)
	for s in ["a", "t", "c"]:
		var a := AudioStreamPlayer.new()
		a.bus = "Music"
		a.volume_db = -80
		add_child(a)
		mus[s] = a
	_scan()
	var j = JSON.parse_string(FileAccess.get_file_as_string("res://data/voice.json")) if FileAccess.file_exists("res://data/voice.json") else null
	if j is Dictionary:
		voice = j
	volumes()
func _scan() -> void:
	var j = JSON.parse_string(FileAccess.get_file_as_string("res://data/sfx.json")) if FileAccess.file_exists("res://data/sfx.json") else null
	# name -> variant count
	if j is Dictionary:
		lib = j
func volumes() -> void:
	for q in [["Master", "master"], ["Music", "music"], ["SFX", "sfx"], ["Voice", "voice"], ["UI", "sfx"]]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(q[0]), linear_to_db(maxf(G.settings[q[1]], .0001)))
func stream(n: String) -> AudioStream:
	if not lib.has(n):
		return null
	var k: int = int(lib[n])
	var i := randi() % maxi(k, 1)
	if k > 1 and last.get(n, -1) == i:
		i = (i + 1) % k
	last[n] = i
	var p := AD + "sfx/%s_%d.ogg" % [n, i]
	return load(p) if ResourceLoader.exists(p) else null
func play(n: String, vol := 0.0, pv := .05, bus := "SFX") -> AudioStreamPlayer:
	var s := stream(n)
	if not s:
		return null
	var a := p2[i2 % p2.size()]
	i2 += 1
	a.stream = s
	a.volume_db = vol
	a.pitch_scale = randf_range(1 - pv, 1 + pv) * (lerpf(1.0, .55, G.hush) if bus == "SFX" else 1.0)
	a.bus = bus
	a.play()
	return a
func ui(n: String, vol := -4.0) -> void:
	play(n, vol, .02, "UI")
func at(n: String, pos: Vector3, vol := 0.0, maxd := 45.0, pv := .07) -> AudioStreamPlayer3D:
	var s := stream(n)
	if not s:
		return null
	var a := p3[i3 % p3.size()]
	for k in p3.size():
		var q := p3[(i3 + k) % p3.size()]
		if not q.playing:
			a = q
			i3 = (i3 + k)
			break
	i3 += 1
	a.stream = s
	a.volume_db = vol
	a.unit_size = 4.0 + maxd * .10
	a.max_distance = maxd
	a.pitch_scale = randf_range(1 - pv, 1 + pv) * lerpf(1.0, .5, G.hush)
	a.global_position = pos
	a.play()
	return a
func loop(id: String, n: String, vol := -8.0, fade := 1.5) -> void:
	if loops.has(id) and is_instance_valid(loops[id]):
		if n == "" or loops[id].get_meta("n") != n:
			var o = loops[id]
			loops.erase(id)
			var tw := create_tween()
			tw.tween_property(o, "volume_db", -60.0, fade)
			tw.tween_callback(o.queue_free)
		else:
			create_tween().tween_property(loops[id], "volume_db", vol, fade)
			return
	if n == "":
		return
	var s := stream(n)
	if not s:
		return
	if s is AudioStreamOggVorbis:
		s.loop = true
	var a := AudioStreamPlayer.new()
	a.stream = s
	a.bus = "World"
	a.volume_db = -50
	a.set_meta("n", n)
	add_child(a)
	a.play(randf() * maxf(s.get_length() - 1, 0))
	loops[id] = a
	create_tween().tween_property(a, "volume_db", vol, fade)
func loop3(n: String, parent: Node3D, vol := -4.0, maxd := 18.0, pos := Vector3.ZERO) -> AudioStreamPlayer3D:
	var s := stream(n)
	if not s:
		return null
	if s is AudioStreamOggVorbis:
		s.loop = true
	var a := AudioStreamPlayer3D.new()
	a.stream = s
	a.bus = "World"
	a.volume_db = vol
	a.max_distance = maxd
	a.unit_size = 2.0 + maxd * .1
	a.position = pos
	a.autoplay = true
	a.ready.connect(func(): a.seek(randf() * maxf(s.get_length() - .5, 0)))
	parent.add_child(a)
	return a
func stop_loops(fade := 1.0) -> void:
	for k in loops.keys():
		loop(k, "", 0, fade)
func space(room: float, wet: float, damp := .45) -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(rev, "room_size", room, 1.0)
	tw.tween_property(rev, "wet", wet, 1.0)
	tw.tween_property(rev, "damping", damp, 1.0)

# ------------------------------------------------------------------ music
func music(track: String, state := 0, fade := 3.0) -> void:
	if track != mus_track:
		mus_track = track
		for s in mus:
			var a: AudioStreamPlayer = mus[s]
			var p := AD + "music/%s_%s.ogg" % [track, s]
			if a.playing:
				var o := a.duplicate() as AudioStreamPlayer
				o.stream = a.stream
				add_child(o)
				o.play(a.get_playback_position())
				o.volume_db = a.volume_db
				var tw := create_tween()
				tw.tween_property(o, "volume_db", -60.0, fade)
				tw.tween_callback(o.queue_free)
			a.stop()
			mus_vol[s] = 0.0
			if track and ResourceLoader.exists(p):
				var st = load(p)
				st.loop = true
				a.stream = st
				a.volume_db = -80
				a.play()
	mus_state = state
func tension(state: int) -> void:
	mus_state = state
func sting(n: String, vol := 0.0) -> void:
	play(n, vol, 0.0, "Music")

# ------------------------------------------------------------------ voices. S.say("ab1"); S.say("ab4", {at = node})
func say(id, o := {}) -> void:
	if id is Array:
		for x in id:
			vq.append([x, o])
		return
	vq.append([id, o])
func say_now(id: String, o := {}) -> void:
	vq.clear()
	vo.stop()
	vo3.stop()
	vcur = {}
	say(id, o)
func hush_voice() -> void:
	vq.clear()
	vo.stop()
	vo3.stop()
	vcur = {}
	UI.subtitle("", "")
func busy() -> bool:
	return vq.size() > 0 or not vcur.is_empty()
func said() -> void:
	while busy():
		await get_tree().process_frame
func voice_len(id: String) -> float:
	var p := AD + "voice/%s.ogg" % id
	return load(p).get_length() if ResourceLoader.exists(p) else 2.0
func bark(id: String, node: Node3D, vol := 0.0) -> AudioStreamPlayer3D:
	var p := AD + "voice/%s.ogg" % id
	if not ResourceLoader.exists(p):
		return null
	var a := AudioStreamPlayer3D.new()
	a.stream = load(p)
	a.bus = "World"
	a.volume_db = vol
	a.unit_size = 9
	a.max_distance = 60
	node.add_child(a)
	a.play()
	a.finished.connect(a.queue_free)
	if voice.has(id) and G.player and G.player.global_position.distance_to(node.global_position) < 30:
		UI.bark(voice[id][0], voice[id][1], a.stream.get_length())
	return a
func whisper() -> void:
	var p := AD + "voice/wh%d.ogg" % (randi() % 10 + 1)
	if ResourceLoader.exists(p) and G.player:
		var a := p3[i3 % p3.size()]
		i3 += 1
		a.stream = load(p)
		a.volume_db = -4
		a.unit_size = 5
		a.max_distance = 20
		a.pitch_scale = randf_range(.85, 1.0)
		a.global_position = G.player.eye() + G.player.global_basis * Vector3(G.pick([-1.0, 1.0]) * .8, .1, .5)
		a.play()

func _process(d: float) -> void:
	# hush and water close the world down
	var under: float = G.player.under if is_instance_valid(G.player) else 0.0
	var cut := lerpf(20000.0, 900.0, pow(G.hush, .5))
	cut = minf(cut, lerpf(20000.0, 480.0, pow(under, .4)))
	lp.cutoff_hz = lerpf(lp.cutoff_hz, cut, 1 - exp(-9 * d))
	mlp.cutoff_hz = lerpf(mlp.cutoff_hz, minf(lerpf(20000.0, 1400.0, pow(G.hush, .5)), lerpf(20000.0, 900.0, pow(under, .5))), 1 - exp(-6 * d))
	mus_duck = move_toward(mus_duck, 1.0 if not vcur.is_empty() else 0.0, d * 1.6)
	var want := {a = [1.0, .8, .45][mus_state], t = [0.0, 1.0, .75][mus_state], c = [0.0, 0.0, 1.0][mus_state]}
	for s in mus:
		mus_vol[s] = move_toward(mus_vol[s], want[s], d * (.9 if want[s] > mus_vol[s] else .28))
		mus[s].volume_db = linear_to_db(maxf(mus_vol[s] * lerpf(1.0, .55, mus_duck), .0004))
		mus[s].pitch_scale = lerpf(1.0, .80, G.hush)
	if vcur.is_empty():
		if vq.size():
			var q: Array = vq.pop_front()
			var id: String = q[0]
			var p := AD + "voice/%s.ogg" % id
			vcur = {id = id, t = 0.0, len = 1.5}
			if ResourceLoader.exists(p):
				var s: AudioStream = load(p)
				vcur.len = s.get_length() + q[1].get("gap", .35)
				var n = q[1].get("at")
				vcur.node = n
				if n and is_instance_valid(n):
					vo3.stream = s
					vo3.volume_db = q[1].get("vol", 2.0)
					vo3.global_position = n.global_position
					vo3.play()
				else:
					vo.stream = s
					vo.volume_db = q[1].get("vol", 0.0)
					vo.play()
			if voice.has(id) and voice[id][1] != "":
				UI.subtitle(voice[id][0], voice[id][1], vcur.len)
	else:
		if get_tree().paused:
			vo.stream_paused = true
			vo3.stream_paused = true
			return
		vo.stream_paused = false
		vo3.stream_paused = false
		vcur.t += d
		if is_instance_valid(vcur.get("node")) and vcur.node is Node3D:
			vo3.global_position = vcur.node.global_position + Vector3.UP * 1.5
		if vcur.t >= vcur.len:
			vcur = {}
