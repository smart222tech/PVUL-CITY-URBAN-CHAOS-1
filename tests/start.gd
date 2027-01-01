extends "res://test_base.gd"
# First start: language, hero, settings; then the view, the map, the doors and the voices.

func press(at: Vector2, on: bool, id := 0):
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = at
	e.pressed = on
	Input.parse_input_event(e)

func drag(from: Vector2, to: Vector2, id := 0):
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = to
	e.relative = to - from
	Input.parse_input_event(e)

func inside(n: Node) -> Array:
	var s := get_viewport().get_visible_rect().grow(1)
	var out := []
	for c in n.find_children("*", "Button", true, false):
		if c.is_visible_in_tree() and not s.encloses(c.get_global_rect()):
			out.append(c.text)
	return out

func run_start():
	RenderingServer.render_loop_enabled = false
	var s: Node = m.setup43
	check("questions wait for the intro", not s.active)
	check("questions appear", await until(func(): return s.active, 900))
	check("city waits", get_tree().paused and get_viewport().disable_3d)
	for l in ["en", "de", "ru"]:
		for k in s.T.en:
			if not s.T[l].has(k) or not m.map43.NAMES[l].has("title"):
				check("text %s %s" % [l, k], false)
		m.ui.set_lang(l)
		for i in 3:
			s.step = i
			s.build()
			await wait(2)
			check("%s question %d fits" % [l, i], inside(s).is_empty(), inside(s))
	m.ui.set_lang("ru")
	s.step = 1
	for g in s.LOOKS:
		s.hero.gender = g
		for look in s.LOOKS[g]:
			s.hero.look = look
			s.build()
			await wait(1)
			check("%s: %s" % [g, look], s.doll.model != null and s.doll.anim.is_playing())
	s.hero.gender = "female"
	s.hero.look = "woman_dress"
	s.build()
	s.field.text = "  Alex "
	s.go(2)
	m.menu41.opt.cap = 0
	m.menu41.store()
	s.go(3)
	await wait(20)
	check("game starts", not get_tree().paused and not s.active and not get_viewport().disable_3d)
	check("chosen hero", m.player_person.model_key == "woman_dress" and s.hero.name == "Alex")
	check("asked only once", not s.needed())

func run():
	m.money.owned = ["fist", "pistol"]
	m.money.weapon = "pistol"
	await wait(60)
	check("new hero holds the gun", m.gunplay.gun != null and m.gunplay.gun.visible and m.gunplay.pose.amount > 0.5)
	m.money.weapon = "fist"
	# six views
	var seen := []
	for i in 6:
		m.next_view()
		await wait(40)
		seen.append(m.view)
		var d: float = m.cam.global_position.distance_to(m.player.global_position)
		check("view %d" % m.view, d < 60.0 and (m.view == 1 or d > 1.5), d)
	check("all views", seen.size() == 6 and seen.min() == 0 and seen.max() == 5 and m.view == 0, seen)
	# map: tap, pinch, target
	var c: Vector2 = m.hud.map.position + Vector2(115, 115) * m.hud.map.scale
	press(c, true)
	press(c, false)
	await wait(3)
	check("a tap opens the map", m.map43.showing and get_tree().paused)
	var z: float = m.map43.zoom
	press(Vector2(500, 360), true, 0)
	press(Vector2(700, 360), true, 1)
	drag(Vector2(700, 360), Vector2(900, 360), 1)
	await wait(2)
	check("two fingers zoom in", m.map43.zoom > z * 1.5, [z, m.map43.zoom])
	z = m.map43.zoom
	drag(Vector2(900, 360), Vector2(600, 360), 1)
	await wait(2)
	check("two fingers zoom out", m.map43.zoom < z * 0.7)
	press(Vector2(600, 360), false, 1)
	press(Vector2(500, 360), false, 0)
	await wait(2)
	check("zooming sets no target", m.map43.mark == null)
	z = m.map43.zoom
	m.map43.keys[1].pressed.emit()
	check("plus button", m.map43.zoom > z)
	m.map43.keys[2].pressed.emit()
	press(Vector2(420, 300), true)
	press(Vector2(420, 300), false)
	await wait(2)
	check("a tap sets a target", m.map43.mark != null)
	m.map43.keys[0].pressed.emit()
	await wait(3)
	check("map closes", not get_tree().paused and not m.map43.visible)
	check("the way is shown", m.hud.route().size() > 1 and m.hud.dots[0].visible and m.hud.dots[0].position.y > 0.3)
	m.player.global_position = m.map43.mark.position
	await wait(3)
	check("target reached", m.map43.mark == null)
	# real doors on every vehicle
	var Doors = load("res://doors43.gd")
	for k in Doors.SPEC:
		m.make_car(Vector3(300, 0, 300), Color("2e6fd0"), 0.0)
		var v: Node3D = m.cars.pop_back()
		m.skin(v, k)
		await wait(2)
		var body: Node3D = v.get_child(v.get_child_count() - 1)
		var before := []
		for mi in body.find_children("*", "MeshInstance3D", true, false):
			before.append([mi, mi.mesh])
		var leaf = m.door(v, -1.0)
		var cut: int = leaf.triangles
		leaf.close()
		check("door of " + k, cut > 60 and before.all(func(x): return x[0].mesh == x[1]), cut)
		v.queue_free()
	# voices
	var ids := {}
	for i in 12:
		ids[m.sound34.pick("scream_f").resource_path] = true
		ids[m.sound34.pick("scream_m").resource_path] = true
	check("screams differ", ids.size() >= 7, ids.size())
	for g in ["dog_big", "dog_small", "cat", "hiss", "punch", "swing", "grunt"]:
		check("sound " + g, m.sound34.pick(g) != null and m.sound34.pick(g).get_length() > 0.1)
	# pedal
	await drive_any()
	await wait(10)
	check("standing: reverse", m.brake.get_child(0).text == m.ui.t("reverse"))
	m.speed = 12.0
	await wait(1)
	check("driving: brake", m.brake.get_child(0).text == m.ui.t("brake"))
