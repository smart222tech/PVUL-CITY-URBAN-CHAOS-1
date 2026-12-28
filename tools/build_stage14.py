#!/usr/bin/env python3
"""PVUL City Stage 14: visuals, animation, impacts, tank physics and intro audio."""
from pathlib import Path
import argparse
import re

def replace_once(path, old, new):
    text = path.read_text(encoding="utf-8")
    n = text.count(old)
    if n != 1:
        raise RuntimeError(f"{path.name}: expected exactly one patch target, got {n}: {old[:80]!r}")
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

def patch_main(p):
    f = p / "main.gd"
    replace_once(f, "var player: CharacterBody3D\n", "var player: CharacterBody3D\nvar player_model: Node3D\nvar walk_phase := 0.0\n")
    replace_once(f,
        '\tplayer = body(Vector3(0, 0, 4), Vector3(0.9, 1.8, 0.9))\n\tbox(player, Vector3(0, 0.95, 0), Vector3(0.8, 1.0, 0.5), Color("e0a030"))\n\tbox(player, Vector3(0, 1.7, 0), Vector3(0.45, 0.45, 0.45), Color("e8b890"))\n\tbox(player, Vector3(0, 0.25, 0), Vector3(0.6, 0.5, 0.35), Color("263050"))\n',
        '\tplayer = body(Vector3(0, 0, 4), Vector3(0.9, 1.8, 0.9))\n\tplayer_model = create_humanoid(player, Color("d18b35"), Color("29201c"), 1.0, true)\n')
    replace_once(f,
        '\tenv.environment.ambient_light_energy = 0.6\n\tadd_child(env)\n',
        '\tenv.environment.ambient_light_energy = 0.72\n\tenv.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC\n\tenv.environment.glow_enabled = true\n\tenv.environment.glow_intensity = 0.35\n\tenv.environment.glow_bloom = 0.08\n\tenv.environment.glow_hdr_threshold = 1.15\n\tenv.environment.fog_enabled = true\n\tenv.environment.fog_light_color = Color("9aaec5")\n\tenv.environment.fog_density = 0.0012\n\tadd_child(env)\n')
    replace_once(f, '\tsun.shadow_enabled = true\n\tadd_child(sun)\n', '\tsun.shadow_enabled = true\n\tsun.light_energy = 1.25\n\tsun.shadow_bias = 0.045\n\tadd_child(sun)\n')
    helper = '''func humanoid_mesh(parent: Node, mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.material_override = mat(color)
	parent.add_child(part)
	return part

func create_humanoid(parent: Node, shirt: Color, hair: Color, scale_factor: float = 1.0, is_player: bool = false) -> Node3D:
	var root := Node3D.new()
	root.name = "Humanoid"
	root.scale = Vector3.ONE * scale_factor
	parent.add_child(root)
	var skin := Color("d9a17c")
	var trousers := Color("26364d") if is_player else shirt.darkened(0.42)
	var torso := CapsuleMesh.new()
	torso.radius = 0.29
	torso.height = 0.92
	humanoid_mesh(root, torso, Vector3(0, 1.05, 0), shirt)
	var neck := CapsuleMesh.new()
	neck.radius = 0.105
	neck.height = 0.28
	humanoid_mesh(root, neck, Vector3(0, 1.57, 0), skin)
	var head := SphereMesh.new()
	head.radius = 0.235
	head.height = 0.48
	humanoid_mesh(root, head, Vector3(0, 1.83, 0), skin)
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.245
	hair_mesh.height = 0.26
	var cap := humanoid_mesh(root, hair_mesh, Vector3(0, 2.01, 0.015), hair)
	cap.scale = Vector3(1.0, 0.56, 1.0)
	for eye_x in [-0.085, 0.085]:
		var eye := SphereMesh.new()
		eye.radius = 0.025
		eye.height = 0.04
		humanoid_mesh(root, eye, Vector3(eye_x, 1.86, -0.207), Color("20202a"))
	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.105
	arm_mesh.height = 0.58
	for side in [-1, 1]:
		var arm := Node3D.new()
		arm.name = "left_arm" if side < 0 else "right_arm"
		arm.position = Vector3(side * 0.36, 1.35, 0)
		root.add_child(arm)
		humanoid_mesh(arm, arm_mesh, Vector3(0, -0.27, 0), shirt)
		var hand := SphereMesh.new()
		hand.radius = 0.105
		hand.height = 0.19
		humanoid_mesh(arm, hand, Vector3(0, -0.56, -0.015), skin)
		var leg := Node3D.new()
		leg.name = "left_leg" if side < 0 else "right_leg"
		leg.position = Vector3(side * 0.16, 0.72, 0)
		root.add_child(leg)
		var leg_mesh := CapsuleMesh.new()
		leg_mesh.radius = 0.135
		leg_mesh.height = 0.68
		humanoid_mesh(leg, leg_mesh, Vector3(0, -0.32, 0), trousers)
		var foot := BoxMesh.new()
		foot.size = Vector3(0.22, 0.13, 0.36)
		humanoid_mesh(leg, foot, Vector3(0, -0.65, -0.07), Color("171b22"))
	return root

func animate_humanoid(model: Node3D, phase: float, amount: float) -> void:
	if not is_instance_valid(model):
		return
	var swing := sin(phase) * clampf(amount, 0.0, 1.0)
	var left_arm := model.get_node_or_null("left_arm") as Node3D
	var right_arm := model.get_node_or_null("right_arm") as Node3D
	var left_leg := model.get_node_or_null("left_leg") as Node3D
	var right_leg := model.get_node_or_null("right_leg") as Node3D
	if left_arm:
		left_arm.rotation.x = swing * 0.62
	if right_arm:
		right_arm.rotation.x = -swing * 0.62
	if left_leg:
		left_leg.rotation.x = -swing * 0.72
	if right_leg:
		right_leg.rotation.x = swing * 0.72
	model.position.y = abs(swing) * 0.035

'''
    replace_once(f, "func mat(c: Color) -> StandardMaterial3D:\n", helper + "func mat(c: Color) -> StandardMaterial3D:\n")
    replace_once(f,
        '\t\tif joy.length() > 0.1:\n\t\t\tplayer.rotation.y = atan2(-joy.x, -joy.y)\n\t\tplayer.move_and_slide()\n\t\tplayer.position.y = 0\n',
        '\t\tif joy.length() > 0.1:\n\t\t\tplayer.rotation.y = atan2(-joy.x, -joy.y)\n\t\tplayer.move_and_slide()\n\t\tplayer.position.y = 0\n\t\twalk_phase += delta * (8.0 if joy.length() > 0.1 else 2.0)\n\t\tanimate_humanoid(player_model, walk_phase, joy.length())\n')
    replace_once(f,
        '\t\tmats[c].albedo_color = c\n',
        '\t\tmats[c].albedo_color = c\n\t\tmats[c].roughness = 0.78\n\t\tmats[c].metallic = 0.06\n')

def patch_life(p):
    f = p / "life.gd"
    old = '''		m.box(p, Vector3(0, 0.8, 0), Vector3(0.6, 0.8, 0.4), Color(paint[i % 5]))
		m.box(p, Vector3(0, 1.4, 0), Vector3(0.4, 0.4, 0.4), Color("e8b890"))
		m.box(p, Vector3(0, 0.2, 0), Vector3(0.45, 0.4, 0.3), Color("263050"))
		p.scale = Vector3.ONE * rng.randf_range(0.8, 1.15)
		var hair := Color.from_hsv(rng.randf(), 0.6, 0.6)
		if i % 3 == 0:
			m.box(p, Vector3(0, 1.65, 0), Vector3(0.6, 0.12, 0.6), hair)
		elif i % 3 == 1:
			m.box(p, Vector3(0, 1.35, 0.2), Vector3(0.45, 0.6, 0.15), hair)
		else:
			m.box(p, Vector3(0, 0.85, 0.3), Vector3(0.45, 0.55, 0.25), hair)
'''
    new = '''		var person_scale := rng.randf_range(0.88, 1.08)
		var hair := Color.from_hsv(rng.randf(), 0.48, 0.38)
		var model: Node3D = m.create_humanoid(p, Color(paint[i % 5]), hair, person_scale)
'''
    replace_once(f, old, new)
    replace_once(f,
        '\t\tpeds.append({"p": p, "b": block, "c": corner, "cross": Vector3.ZERO, "v": rng.randf_range(1.5, 2.8)})',
        '\t\tpeds.append({"p": p, "model": model, "phase": rng.randf_range(0.0, TAU), "b": block, "c": corner, "cross": Vector3.ZERO, "v": rng.randf_range(1.5, 2.8)})')
    replace_once(f, '\tif w.get("down", 0.0) > 0:\n\t\tw.down -= delta\n', '\tif w.get("down", 0.0) > 0:\n\t\tm.animate_humanoid(w.model, time * 5.0 + w.phase, 0.0)\n\t\tw.down -= delta\n')
    replace_once(f, '\t\tp.position += away * 7.0 * delta\n\t\treturn\n', '\t\tp.position += away * 7.0 * delta\n\t\tm.animate_humanoid(w.model, time * 9.0 + w.phase, 1.0)\n\t\treturn\n')
    replace_once(f, '\tp.position += step.normalized() * w.v * delta\n\tp.rotation.y = atan2(-step.x, -step.z)\n', '\tp.position += step.normalized() * w.v * delta\n\tp.rotation.y = atan2(-step.x, -step.z)\n\tm.animate_humanoid(w.model, time * 6.0 + w.phase, 1.0)\n')

def patch_extra(p):
    f = p / "extra.gd"
    replace_once(f,
        '\tfor s in [[Vector3(0, 0, -10), Vector3(20, 1.5, 0.6)], [Vector3(-10, 0, 0), Vector3(0.6, 1.5, 20)], [Vector3(10, 0, 0), Vector3(0.6, 1.5, 20)], [Vector3(-7, 0, 10), Vector3(6, 1.5, 0.6)], [Vector3(7, 0, 10), Vector3(6, 1.5, 0.6)]]:\n',
        '\t# Widen the base exit so the armored vehicle can drive through.\n\tfor s in [[Vector3(0, 0, -10), Vector3(20, 1.5, 0.6)], [Vector3(-10, 0, 0), Vector3(0.6, 1.5, 20)], [Vector3(10, 0, 0), Vector3(0.6, 1.5, 20)], [Vector3(-7.5, 0, 10), Vector3(5, 1.5, 0.6)], [Vector3(7.5, 0, 10), Vector3(5, 1.5, 0.6)]]:\n')
    replace_once(f,
        '\tmake("tank", c + Vector3(2, 0, 3), 9.0)\n',
        '\t# Tank starts aligned with the widened exit gate; a test car waits ahead.\n\tmake("tank", c + Vector3(0, 0, 3), 12.0)\n\tm.make_car(Vector3(45, 0, -1), Color("b33b2d"), PI)\n')
    replace_once(f,
        '\t\tfor x in [-1.5, 1.5]:\n\t\t\tm.box(v, Vector3(x, 0.45, 0), Vector3(0.6, 0.9, 4.8), dark)\n',
        '\t\tfor x in [-1.5, 1.5]:\n\t\t\tm.box(v, Vector3(x, 0.45, 0), Vector3(0.6, 0.9, 4.8), dark)\n\t\t\tfor z in [-1.7, -0.85, 0.0, 0.85, 1.7]:\n\t\t\t\tvar wheel := CylinderMesh.new()\n\t\t\t\twheel.top_radius = 0.34\n\t\t\t\twheel.bottom_radius = 0.34\n\t\t\t\twheel.height = 0.16\n\t\t\t\tvar roller := MeshInstance3D.new()\n\t\t\t\troller.mesh = wheel\n\t\t\t\troller.position = Vector3(x * 1.12, 0.45, z)\n\t\t\t\troller.rotation.z = PI / 2.0\n\t\t\t\troller.material_override = m.mat(Color("747b69"))\n\t\t\t\tv.add_child(roller)\n')
    replace_once(f,
        '\t\tm.box(v, Vector3(0, 1.65, -2.1), Vector3(0.3, 0.3, 3), dark)\n',
        '\t\tvar barrel := CylinderMesh.new()\n\t\tbarrel.top_radius = 0.13\n\t\tbarrel.bottom_radius = 0.18\n\t\tbarrel.height = 3.0\n\t\tvar cannon := MeshInstance3D.new()\n\t\tcannon.mesh = barrel\n\t\tcannon.position = Vector3(0, 1.68, -2.05)\n\t\tcannon.rotation.x = PI / 2.0\n\t\tcannon.material_override = m.mat(Color("333a30"))\n\t\tv.add_child(cannon)\n')
    replace_once(f,
        '\tt.tween_property(back, "modulate:a", 0.0, 0.6)\n\tt.tween_callback(layer.queue_free)\n',
        '\tt.tween_property(back, "modulate:a", 0.0, 0.6)\n\tt.tween_callback(func():\n\t\tif is_instance_valid(intro_music):\n\t\t\tintro_music.stop()\n\t\t\tintro_music.queue_free()\n\t\tlayer.queue_free()\n\t)\n')

def patch_fx(p):
    f = p / "fx.gd"
    replace_once(f,
        '''	if v.get_meta("kind", "") in ["bike", "scooter", "moto"]:
		for part in v.get_children():
			if part is MeshInstance3D and randf() < 0.4:
				part.rotation += Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
				part.material_override = m.mat(Color("2a2a2a"))
		return
	for i in 2:
		m.box(v, Vector3(randf_range(-0.8, 0.8), randf_range(0.8, 1.3), randf_range(-1.9, 1.9)), Vector3(0.5, 0.2, 0.4), Color("1b1b1b"))
''',
        '''	if v.get_meta("kind", "") == "tank":
		return
	impact_burst(v.global_position + Vector3(0, 0.9, 0), 16)
	if v.get_meta("kind", "") in ["bike", "scooter", "moto"]:
		for part in v.get_children():
			if part is MeshInstance3D and randf() < 0.4:
				part.rotation += Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
				part.material_override = m.mat(Color("30343a"))
''')
    helpers = '''func impact_burst(at: Vector3, count: int = 18) -> void:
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

'''
    replace_once(f, "func ram(tank: CharacterBody3D, delta: float):\n", helpers + "func ram(tank: CharacterBody3D, delta: float):\n")
    text = f.read_text(encoding="utf-8")
    a, b = text.index("func ram(tank: CharacterBody3D, delta: float):\n"), text.index("\nfunc shove(delta: float):\n")
    ram = '''func ram(tank: CharacterBody3D, _delta: float):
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
'''
    f.write_text(text[:a] + ram + text[b:], encoding="utf-8")
    replace_once(f,
        'func hit(v: Node3D, power: float):\n\tvar hp: float = v.get_meta("hp", 100.0)\n',
        'func hit(v: Node3D, power: float):\n\tif v.get_meta("kind", "") == "tank":\n\t\treturn\n\tvar hp: float = v.get_meta("hp", 100.0)\n')
    start = '\tif cool <= 0 and s > 7 and not tank:\n'
    end = '\nfunc explode(v: Node3D):\n'
    text = f.read_text(encoding="utf-8")
    a, b = text.index(start), text.index(end)
    collision = '''	if cool <= 0 and s > 7 and not tank:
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
'''
    f.write_text(text[:a] + collision + text[b:], encoding="utf-8")
    start = "func explode(v: Node3D):\n"
    end = "\nfunc flip(v: Node3D):\n"
    text = f.read_text(encoding="utf-8")
    a, b = text.index(start), text.index(end)
    explode = '''func explode(v: Node3D):
	if not is_instance_valid(v) or v.get_meta("kind", "") == "tank":
		return
	explosion_effect(v.global_position + Vector3(0, 0.9, 0))
	play_impact(v.position, 0.85)
	for list in [m.life.traffic, m.life.cops]:
		for entry in list.duplicate():
			if entry.b == v:
				list.erase(entry)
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
'''
    f.write_text(text[:a] + explode + text[b:], encoding="utf-8")

def update_docs(p):
    additions = {
        "README.md": "\n\n## Stage 14 — Visual & Physics Polish\nProportioned procedural humanoids with gait animation, filmic lighting, particle impacts, layered explosions with flying debris, tank ram-through/armour behavior, and start-screen music stopping at the gameplay transition.\n",
        "CHANGELOG.md": "\n\n## Stage 14\n- Replaced player and pedestrian block figures with articulated humanoids and walk cycles.\n- Improved filmic lighting, fog and subtle glow.\n- Replaced cube flashes with sparks, smoke, fireball and flying debris.\n- Tank destroys vehicles on contact, ignores their collision bodies and remains immune to vehicle damage.\n- Widened base exit and added a vehicle in the tank test lane.\n- Start-screen music stops when the intro overlay closes.\n",
        "ROADMAP.md": "\n\n## Stage 14 — Visual & Physics Polish\n- [x] Humanoid proportions and walk animation.\n- [x] Lighting and post-processing.\n- [x] Particle impacts and layered explosions.\n- [x] Tank ram-through and armour immunity.\n- [x] Stop intro music at gameplay transition.\n",
        "DEVELOPMENT_STATUS.md": "\n\n## Stage 14 status\nVisual/animation/impact changes are implemented in the Stage 14 build pipeline. Godot import, parse, headless runtime and Android export are verified by the Stage 14 CI workflow; device-level gameplay still requires user testing.\n",
        "BUILD_REPORT.md": "\n\n## Stage 14 build\n- Intro track stops as the start-screen overlay closes.\n- Player and pedestrians use articulated humanoids with gait animation.\n- Filmic tonemapping, subtle glow and distance fog.\n- Impacts use sparks; destruction uses fireball, smoke, sparks and animated debris.\n- Tank destroys vehicles without taking vehicle damage; widened base exit and test car added.\n- Automated validation: Godot import, editor parse, headless runtime smoke test and Android debug export.\n"
    }
    hotfix_notes = {
        "README.md": "\n\n## Stage 14.2 — Startup Hotfix\nFixed the inferred-type failure in the pedestrian model declaration in life.gd. Android CI now fails on script parse/load/runtime errors.\n",
        "CHANGELOG.md": "\n\n## Stage 14.1\n- Fixed the untyped pedestrian model variable in generated life.gd using an explicit Node3D type.\n- Retained strict GDScript startup error checks in Android CI.\n- Incremented Android version code to 16 and app version to 0.14.2.\n",
        "ROADMAP.md": "\n\n## Stage 14.2 — Startup Reliability\n- [x] Add an explicit Node3D type to the pedestrian model variable generated in life.gd.\n- [x] Make CI fail on GDScript parse/load/runtime errors.\n",
        "DEVELOPMENT_STATUS.md": "\n\n## Stage 14.2 status\nPedestrian model type-inference hotfix applied. Release is pending strict CI validation and Android device testing.\n",
        "BUILD_REPORT.md": "\n\n## Stage 14.2 hotfix\n- Fixed `life.gd` pedestrian model type inference with an explicit `Node3D` declaration.\n- Strict CI validation identified the failure before APK export.\n- App version 0.14.2 / Android version code 16.\n"
    }
    for name, addition in hotfix_notes.items():
        path = p / name
        if path.exists():
            path.write_text(path.read_text(encoding="utf-8").rstrip() + addition, encoding="utf-8")
    for name, addition in additions.items():
        path = p / name
        if path.exists():
            text = path.read_text(encoding="utf-8")
            if "Stage 14" not in text:
                path.write_text(text.rstrip() + addition, encoding="utf-8")
    project = p / "project.godot"
    text = re.sub(r'config/version="[^"]*"', 'config/version="0.14.2"', project.read_text(encoding="utf-8"), count=1)
    project.write_text(text, encoding="utf-8")
    preset = p / "export_presets.cfg"
    text = preset.read_text(encoding="utf-8")
    text = re.sub(r'version/code=\d+', 'version/code=16', text)
    text = re.sub(r'version/name="[^"]*"', 'version/name="0.14.2"', text)
    preset.write_text(text, encoding="utf-8")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", type=Path, required=True)
    args = parser.parse_args()
    p = args.project.resolve()
    patch_main(p)
    patch_life(p)
    patch_extra(p)
    patch_fx(p)
    update_docs(p)
    print("Stage 14 patches applied")

if __name__ == "__main__":
    main()
