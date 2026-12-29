extends Node

var m: Node3D
var engine: AudioStreamPlayer
var skid: AudioStreamPlayer
var siren: AudioStreamPlayer3D
var crash: AudioStreamPlayer
var door: AudioStreamPlayer
var dust: CPUParticles3D
var smoke: CPUParticles3D
var marks := []
var cool := 0.0
var scream: AudioStreamPlayer
var gun: AudioStreamPlayer3D
var auto_gun_a: AudioStreamPlayer3D
var auto_gun_b: AudioStreamPlayer3D
var impact: AudioStreamPlayer3D
var gravel: AudioStreamPlayer3D
var vehicle_engines: Dictionary = {}

func _ready():
	m = get_parent()
	engine = sound(func(t): return fmod(t * 60.0, 1.0) * 0.5 - 0.25 + sin(t * TAU * 30.0) * 0.2, 1.0, true, -10)
	skid = sound(func(t): return randf_range(-0.3, 0.3) + sin(t * TAU * 900.0) * 0.2, 1.0, true, -18)
	siren = make_siren_player()
	crash = sound(func(t): return randf_range(-1, 1) * exp(-t * 9.0), 0.5, false, -4)
	door = AudioStreamPlayer.new()
	door.stream = load("res://assets/audio/vehicles/car-door-opening-and-closing-01.mp3")
	door.volume_db = -10.0
	add_child(door)
	gravel = make_3d_player("res://assets/audio/vehicles/car-on-gravel-01.mp3", -17.0, 4)
	gun = make_3d_player("res://assets/audio/weapons/impact_gunshot_08.mp3", -11.0, 8)
	auto_gun_a = make_3d_player("res://assets/audio/weapons/automatic_01.mp3", -12.0, 12)
	auto_gun_b = make_3d_player("res://assets/audio/weapons/automatic_04.mp3", -12.0, 12)
	impact = make_3d_player("res://assets/audio/impacts/cinematic_impact_hit.mp3", -12.0, 6)
	vehicle_engines = {
		"car": make_loop("res://assets/audio/vehicles/car_engine.mp3", 0.0),
		"bus": make_loop("res://assets/audio/vehicles/bus_engine.mp3", 0.0),
		"motorcycle": make_loop("res://assets/audio/vehicles/motorcycle_engine.mp3", 0.0),
		"tank": make_loop("res://assets/audio/vehicles/tank_engine.mp3", 2.0)
	}
	scream = sound(func(t): return (sin(TAU * (750.0 * t - 260.0 * t * t)) * 0.6 + sin(TAU * (1500.0 * t - 500.0 * t * t)) * 0.3) * min(1.0, t * 20.0) * (1.0 - t / 0.6), 0.6, false, -6)
	dust = particles(Color(0.7, 0.6, 0.45, 0.6), 30)
	smoke = particles(Color(0.15, 0.15, 0.15, 0.7), 20)
	smoke.gravity = Vector3(0, 3, 0)

func make_siren_player() -> AudioStreamPlayer3D:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 11025
	var sample_count := 11025 * 2
	var data := PackedByteArray()
	data.resize(sample_count)
	var phase := 0.0
	for i in sample_count:
		var t := float(i) / 11025.0
		var frequency := 620.0 + 420.0 * sin(TAU * 0.55 * t)
		phase += TAU * frequency / 11025.0
		data[i] = int(clamp(sin(phase) * 0.45, -1.0, 1.0) * 127.0) & 255
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = sample_count
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.volume_db = -18.0
	p.unit_size = 8.0
	p.max_distance = 50.0
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	m.add_child(p)
	return p

func make_3d_player(path: String, db: float, polyphony: int) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = load(path)
	p.volume_db = db
	p.max_polyphony = polyphony
	p.unit_size = 30.0
	m.add_child.call_deferred(p)
	return p

func make_loop(path: String, db: float) -> AudioStreamPlayer:
	var stream := load(path) as AudioStreamMP3
	if stream == null:
		push_error("Unable to load vehicle engine stream: " + path)
	var p := AudioStreamPlayer.new()
	if stream:
		stream.loop = true
		p.stream = stream
	p.volume_db = db
	add_child(p)
	return p

func sound(wave: Callable, length: float, loop: bool, db: float) -> AudioStreamPlayer:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_8_BITS
	w.mix_rate = 11025
	var n := int(11025 * length)
	var data := PackedByteArray()
	data.resize(n)
	for i in n:
		data[i] = int(clamp(wave.call(i / 11025.0), -1.0, 1.0) * 127) & 255
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = n
	var p := AudioStreamPlayer.new()
	p.stream = w
	p.volume_db = db
	add_child(p)
	return p

func particles(c: Color, amount: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * 0.35
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = mat
	p.mesh = mesh
	p.amount = amount
	p.lifetime = 0.8
	p.local_coords = false
	p.spread = 60
	p.initial_velocity_max = 2.5
	p.gravity = Vector3(0, 0.5, 0)
	p.emitting = false
	m.add_child(p)
	return p

func loop(p: AudioStreamPlayer, on: bool):
	if on != p.playing:
		if on:
			p.play()
		else:
			p.stop()

func play_gunshot(position: Vector3, pitch := 1.0, weapon: String = "pistol"):
	if weapon == "smg":
		var player: AudioStreamPlayer3D = auto_gun_a if randf() < 0.5 else auto_gun_b
		player.position = position
		player.pitch_scale = pitch
		player.play()
	else:
		gun.position = position
		gun.pitch_scale = pitch
		gun.play()

func play_impact(position: Vector3, pitch: float = 1.0):
	impact.position = position
	impact.pitch_scale = pitch
	impact.play()
	crash.pitch_scale = pitch
	crash.play()
	gravel.position = position
	gravel.pitch_scale = randf_range(0.94, 1.06)
	gravel.play()

func impact_burst(at: Vector3, count: int = 18) -> void:
	var sparks := CPUParticles3D.new()
	var shard := BoxMesh.new()
	shard.size = Vector3(0.09, 0.09, 0.22)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("ffb12b")
	material.emission_enabled = true
	material.emission = Color("ff6a16")
	material.emission_energy_multiplier = 2.2
	shard.material = material
	sparks.mesh = shard
	sparks.amount = count
	sparks.lifetime = 0.55
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.spread = 180.0
	sparks.initial_velocity_min = 2.5
	sparks.initial_velocity_max = 7.0
	sparks.gravity = Vector3(0, -8.0, 0)
	sparks.scale_amount_min = 0.45
	sparks.scale_amount_max = 1.1
	sparks.position = at
	m.add_child(sparks)
	sparks.emitting = true
	get_tree().create_timer(1.0).timeout.connect(sparks.queue_free)

func explosion_effect(at: Vector3) -> void:
	var root := Node3D.new()
	root.position = at
	m.add_child(root)
	var fire := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.8
	sphere.height = 1.6
	fire.mesh = sphere
	var fire_mat := StandardMaterial3D.new()
	fire_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fire_mat.albedo_color = Color(1.0, 0.26, 0.025, 0.92)
	fire_mat.emission_enabled = true
	fire_mat.emission = Color("ff4a08")
	fire_mat.emission_energy_multiplier = 3.0
	fire.material_override = fire_mat
	fire.scale = Vector3.ONE * 0.12
	root.add_child(fire)
	var core := MeshInstance3D.new()
	var core_mesh := SphereMesh.new()
	core_mesh.radius = 0.48
	core_mesh.height = 0.96
	core.mesh = core_mesh
	var core_mat := StandardMaterial3D.new()
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core_mat.albedo_color = Color(1.0, 0.82, 0.22, 0.95)
	core_mat.emission_enabled = true
	core_mat.emission = Color("ffb52e")
	core_mat.emission_energy_multiplier = 4.0
	core.material_override = core_mat
	core.scale = Vector3.ONE * 0.1
	root.add_child(core)
	var t := root.create_tween()
	t.set_parallel(true)
	t.tween_property(fire, "scale", Vector3.ONE * 4.2, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(core, "scale", Vector3.ONE * 2.3, 0.16)
	t.tween_property(fire_mat, "albedo_color", Color(1.0, 0.12, 0.015, 0.0), 0.55).set_delay(0.18)
	t.tween_property(core_mat, "albedo_color", Color(1.0, 0.5, 0.08, 0.0), 0.32).set_delay(0.12)
	var sparks := CPUParticles3D.new()
	var spark_mesh := BoxMesh.new()
	spark_mesh.size = Vector3(0.12, 0.12, 0.28)
	var spark_mat := StandardMaterial3D.new()
	spark_mat.albedo_color = Color("ff9b24")
	spark_mat.emission_enabled = true
	spark_mat.emission = Color("ff5a0a")
	spark_mat.emission_energy_multiplier = 2.5
	spark_mesh.material = spark_mat
	sparks.mesh = spark_mesh
	sparks.amount = 52
	sparks.lifetime = 1.0
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.spread = 180.0
	sparks.initial_velocity_min = 4.0
	sparks.initial_velocity_max = 12.0
	sparks.gravity = Vector3(0, -11.0, 0)
	sparks.scale_amount_min = 0.35
	sparks.scale_amount_max = 1.0
	root.add_child(sparks)
	sparks.emitting = true
	var smoke_p := CPUParticles3D.new()
	var smoke_mesh := SphereMesh.new()
	smoke_mesh.radius = 0.42
	smoke_mesh.height = 0.84
	var smoke_mat := StandardMaterial3D.new()
	smoke_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_mat.albedo_color = Color(0.16, 0.17, 0.19, 0.58)
	smoke_mesh.material = smoke_mat
	smoke_p.mesh = smoke_mesh
	smoke_p.amount = 24
	smoke_p.lifetime = 1.5
	smoke_p.one_shot = true
	smoke_p.explosiveness = 0.55
	smoke_p.spread = 35.0
	smoke_p.initial_velocity_min = 1.0
	smoke_p.initial_velocity_max = 3.5
	smoke_p.gravity = Vector3(0, -0.5, 0)
	smoke_p.scale_amount_min = 0.7
	smoke_p.scale_amount_max = 1.6
	root.add_child(smoke_p)
	smoke_p.emitting = true
	for i in 12:
		var debris := MeshInstance3D.new()
		var piece := BoxMesh.new()
		piece.size = Vector3(randf_range(0.16, 0.38), randf_range(0.12, 0.3), randf_range(0.18, 0.42))
		debris.mesh = piece
		var debris_mat := StandardMaterial3D.new()
		debris_mat.albedo_color = [Color("252a30"), Color("5a4030"), Color("9a6b36")][i % 3]
		debris_mat.metallic = 0.25
		debris_mat.roughness = 0.68
		debris.material_override = debris_mat
		root.add_child(debris)
		var direction := Vector3(randf_range(-1.0, 1.0), randf_range(0.45, 1.5), randf_range(-1.0, 1.0)).normalized()
		var target := direction * randf_range(2.0, 5.5)
		var piece_tween := root.create_tween()
		piece_tween.set_parallel(true)
		piece_tween.tween_property(debris, "position", target, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		piece_tween.tween_property(debris, "rotation", Vector3(randf_range(-8, 8), randf_range(-8, 8), randf_range(-8, 8)), 0.85)
	get_tree().create_timer(1.8).timeout.connect(root.queue_free)

func ram(tank: CharacterBody3D, _delta: float):
	if abs(m.speed) < 1.5:
		return
	var others: Array = m.cars.duplicate()
	for entry in m.life.traffic + m.life.cops:
		others.append(entry.b)
	for target in others:
		if not is_instance_valid(target) or target == tank or target.get_meta("kind", "") == "tank":
			continue
		var local_pos: Vector3 = tank.to_local(target.global_position)
		if abs(local_pos.x) < 4.0 and abs(local_pos.z) < 6.5 and target.global_position.y < 3.5:
			tank.add_collision_exception_with(target)
			target.add_collision_exception_with(tank)
			if not target.has_meta("tank_ram_destroyed"):
				target.set_meta("tank_ram_destroyed", true)
				explode(target)
	# Tank armour is invulnerable to vehicle impacts; leave throttle and momentum untouched.

func shove(delta: float):
	var all: Array = m.cars.duplicate()
	for c in m.life.traffic + m.life.cops:
		all.append(c.b)
	for o in all:
		if o.has_meta("push"):
			var push: Vector3 = o.get_meta("push")
			o.move_and_collide(push * delta)
			push = push.move_toward(Vector3.ZERO, 18.0 * delta)
			if push.length() < 0.2:
				o.remove_meta("push")
			else:
				o.set_meta("push", push)

func hit(v: Node3D, power: float):
	if v.get_meta("kind", "") == "tank":
		return
	var hp: float = v.get_meta("hp", 100.0)
	v.set_meta("hp", max(hp - power, 10.0))
	if hp - power <= 10 and not v.has_meta("doomed"):
		v.set_meta("doomed", true)
		get_tree().create_timer(3.0, false).timeout.connect(explode.bind(v))
	if v.get_meta("kind", "") == "tank":
		return
	impact_burst(v.global_position + Vector3(0, 0.9, 0), 16)
	if v.get_meta("kind", "") in ["bike", "scooter", "moto"]:
		for part in v.get_children():
			if part is MeshInstance3D and randf() < 0.4:
				part.rotation += Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
				part.material_override = m.mat(Color("30343a"))

func _physics_process(delta):
	cool -= delta
	var car: CharacterBody3D = m.car
	var tank: bool = car != null and car.get_meta("kind", "") == "tank"
	if tank:
		ram(car, delta)
	shove(delta)
	var s: float = abs(m.speed) if car else 0.0
	var braking: bool = car != null and s > 9 and ("brake" in m.held.values() or abs(m.joy.x) > 0.8 and s > 16)
	var engine_kind := "car"
	if car:
		var kind := str(car.get_meta("kind", "car"))
		if kind == "moto":
			engine_kind = "motorcycle"
		elif kind == "tank":
			engine_kind = "tank"
		elif kind == "bus":
			engine_kind = "bus"
		elif kind == "heli":
			engine_kind = "synthetic"
	for key in vehicle_engines:
		loop(vehicle_engines[key], car != null and key == engine_kind)
	loop(engine, car != null and engine_kind == "synthetic")
	loop(skid, braking)
	if car:
		var selected_engine: AudioStreamPlayer = vehicle_engines.get(engine_kind, engine)
		selected_engine.pitch_scale = clampf(0.8 + s / 20.0, 0.8, 1.7)
	var life: Node = m.life

	var listener_position: Vector3 = m.car.global_position if m.car else m.player.global_position
	var nearest_cop: Node3D = null
	var nearest_distance := 50.0
	for entry in life.cops:
		var cop: Node3D = entry.b
		if not is_instance_valid(cop):
			continue
		var distance := listener_position.distance_to(cop.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_cop = cop
	if nearest_cop != null:
		siren.global_position = nearest_cop.global_position
		if not siren.playing:
			siren.play()
	elif siren.playing:
		siren.stop()
	dust.emitting = s > 7
	smoke.emitting = car != null and car.get_meta("hp", 100.0) < 55
	if not car:
		return
	dust.position = car.position + car.basis.z * 2.2 + Vector3(0, 0.3, 0)
	smoke.position = car.position - car.basis.z * 1.6 + Vector3(0, 1.3, 0)
	if braking:
		for x in [-0.8, 0.8]:
			var mark := MeshInstance3D.new()
			var q := BoxMesh.new()
			q.size = Vector3(0.25, 0.02, 0.6)
			mark.mesh = q
			mark.material_override = m.mat(Color("151515"))
			m.add_child(mark)
			mark.global_transform = car.global_transform.translated_local(Vector3(x, 0.04, 1.3))
			marks.append(mark)
		while marks.size() > 240:
			marks.pop_front().queue_free()
	if cool <= 0 and s > 7 and not tank:
		var other: Node3D = null
		var candidates: Array = m.cars.duplicate()
		for entry in life.traffic + life.cops:
			candidates.append(entry.b)
		for candidate in candidates:
			if candidate != car and is_instance_valid(candidate) and candidate.global_position.distance_to(car.global_position) < 4.8:
				other = candidate
				break
		if other == null and car.get_slide_collision_count() > 0:
			var collider: Object = car.get_slide_collision(0).get_collider()
			if collider is CharacterBody3D and collider != car:
				other = collider
		if other or car.get_slide_collision_count() > 0:
			cool = 0.85
			var force := maxf(s, 7.0)
			play_impact(car.position, clampf(0.9 + s / 80.0, 0.9, 1.2))
			hit(car, force * 0.7)
			if other:
				hit(other, force * 1.5)
			var normal := car.get_slide_collision(0).get_normal() if car.get_slide_collision_count() > 0 else car.position - other.position
			normal.y = 0
			m.kick = normal.normalized() * (4.0 + s * 0.4)
			m.speed *= 0.45
			if s > 19 and not car.has_meta("kind"):
				flip(car)

func explode(v: Node3D):
	if not is_instance_valid(v) or v.get_meta("kind", "") == "tank":
		return
	explosion_effect(v.global_position + Vector3(0, 0.9, 0))
	play_impact(v.position, 0.85)
	var was_traffic := false
	for entry in m.life.traffic.duplicate():
		if entry.b == v:
			was_traffic = true
			m.life.traffic.erase(entry)
	for entry in m.life.cops.duplicate():
		if entry.b == v:
			m.life.cops.erase(entry)
	if was_traffic:
		m.life.schedule_traffic_respawn()
	m.cars.erase(v)
	var dead: bool = m.car == v or (m.car == null and m.player.position.distance_to(v.position) < 5.0)
	if m.car == v:
		m.player.position = v.position
		m.player.position.y = 0
		m.player.collision_layer = 1
		m.car = null
		m.speed = 0.0
	v.collision_layer = 0
	v.collision_mask = 0
	v.queue_free()
	if dead:
		m.life.wanted = 0
		m.hud.end("wasted", m.hud.HOSPITAL)

func flip(v: Node3D):
	v.set_meta("flipped", 0)
	m.player.position = v.position + v.basis.x * 2.5
	m.player.position.y = 0
	m.player.show()
	m.player.collision_layer = 1
	m.car = null
	m.speed = 0.0
	var t := v.create_tween()
	t.tween_property(v, "position:y", 3.5, 0.3)
	t.parallel().tween_property(v, "rotation:z", PI, 0.6)
	t.tween_property(v, "position:y", 1.7, 0.3).set_trans(Tween.TRANS_BOUNCE)

func turn_back(v: Node3D):
	var n: int = v.get_meta("flipped") + 1
	v.set_meta("flipped", n)
	door.play()
	var t := v.create_tween()
	if n >= 5:
		v.remove_meta("flipped")
		t.tween_property(v, "rotation:z", 0.0, 0.4)
		t.parallel().tween_property(v, "position:y", 0.0, 0.4)
	else:
		t.tween_property(v, "rotation:z", PI - 0.25 * (n % 2 * 2 - 1), 0.1)
		t.tween_property(v, "rotation:z", PI, 0.15)
