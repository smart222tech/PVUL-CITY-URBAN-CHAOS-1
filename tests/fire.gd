extends "res://test_base.gd"
# Explosions and fire: what burns, for how long, and that it always ends.
var F: Node

func lit() -> int:
	return F.fires.filter(func(f): return not f.free).size()

func car_at(at: Vector3) -> Node3D:
	m.make_car(at, Color("2e6fd0"), 0.0)
	return m.cars[-1]

func run():
	m.quality39.choose("high")      # a slow machine would lower the number of fires by itself
	F = m.fire44
	m.life.set_physics_process(false)
	for e in m.life.traffic:
		e.b.position += Vector3(0, 0, 400)
	m.player.global_position = Vector3(30, 0, 52)
	await wait(5)
	check("nothing burns at the start", lit() == 0, lit())
	# a car: light smoke, dark smoke, flames, explosion, burnt shell
	var v := car_at(Vector3(30, 0, 20))
	var steps := []
	for hp in [90.0, 50.0, 30.0]:
		v.set_meta("hp", hp)
		await wait(40)
		steps.append([v.get_meta("fire_step", 0), F.burning(v)])
	check("damage shows as smoke first", steps == [[0, false], [1, false], [2, false]], steps)
	v.set_meta("hp", 12.0)
	m.fx.hit(v, 30.0, v.global_position + Vector3(0, 0, -3))
	await wait(60)
	check("a wrecked car burns before it explodes", is_instance_valid(v) and F.burning(v))
	var gone := await until(func(): return not is_instance_valid(v), 420)
	check("and then it explodes", gone)
	await wait(30)
	check("the shell burns on the road", m.crash.wrecks.size() > 0 and F.burning(m.crash.wrecks[-1].n))
	check("a scorch mark stays", F.marks.any(func(n): return n.visible))
	# a grenade sets its surroundings on fire
	var at := Vector3(30, 0, -20)
	m.player.global_position = at + Vector3(0, 0, 16)
	await wait(5)
	var box: Node3D = m.props30.spawn("cardboard", at + Vector3(1.5, 0, 0))
	var crate: Node3D = m.props30.spawn("crate", at + Vector3(-2, 0, 0))
	var far_box: Node3D = m.props30.spawn("cardboard", at + Vector3(0, 0, 11))
	var tree: Node3D = m.plant(at + Vector3(0, 0, -3), 0)
	var w: Dictionary = m.life.peds[0]
	w.p.position = at + Vector3(2.5, 0, 1)
	await wait(45)
	var calls: int = F.next_boom
	m.money.blast(at, 6.0)
	await wait(6)
	check("one explosion", F.next_boom == calls + 1)
	check("a box, a crate, a tree and a person burn", F.burning(box) and F.burning(crate) and F.burning(tree) and w.p.has_meta("ablaze"), [F.burning(box), F.burning(crate), F.burning(tree), w.p.has_meta("ablaze")])
	check("what is far away does not", not F.burning(far_box))
	check("never more fires than allowed", F.fires.size() <= F.limit, [F.fires.size(), F.limit])
	await wait(280)
	check("the cardboard box is burnt up", not is_instance_valid(box))
	check("the crate is charred", is_instance_valid(crate) and F.meshes(crate)[0].material_overlay == F.char_mat)
	# the hero may run through a fire but not stand in it
	var place := Vector3(30, 0, -50)
	m.life.wanted = 0
	m.player.global_position = place
	F.burn(null, place, 1.2, 30.0, true)
	await wait(40)
	check("the hero catches fire", F.burning(m.player))
	check("a moment in the fire is survived", m.hud.overlay == null)
	m.player.global_position = place + Vector3(0, 0, 8)
	await wait(260)
	check("out of the fire he lives", m.hud.overlay == null and not F.burning(m.player))
	m.player.global_position = place
	check("standing in it is deadly", await until(func(): return m.hud.overlay != null, 300))
	await until(func(): return m.hud.overlay == null and not m.busy, 900)
	# a lot at once
	for i in 12:
		m.fx.explosion_effect(m.player.global_position + Vector3(12 + i % 4 * 3, 0.5, i * 2))
		await wait(4)
	check("many explosions stay inside the limit", F.fires.size() <= F.limit and F.booms.size() == F.BOOMS, F.fires.size())
	m.quality39.choose("low")
	check("a lower quality puts the surplus out", await until(func(): return F.fires.size() <= F.limit, 400), [F.fires.size(), F.limit])
	m.player.global_position = Vector3(30, 0, 52)
	check("every fire goes out", await until(func(): return lit() == 0, 2600), lit())
	# signs on the houses
	var wide := []
	for lang in ["en", "de", "ru"]:
		m.ui.set_lang(lang)
		for s in m.signs:
			if s[0].has_meta("room") and ThemeDB.fallback_font.get_string_size(s[0].text, HORIZONTAL_ALIGNMENT_LEFT, -1, s[0].font_size).x * s[0].pixel_size > float(s[0].get_meta("room")) + 0.01:
				wide.append(s[0].text)
	check("shop signs fit their boards in three languages", wide.is_empty(), wide)
