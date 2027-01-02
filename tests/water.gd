extends "res://test_base.gd"
# Stage 60: the river: swimming, diving, climbing out, sinking vehicles, floating things, limp bodies.

func sunk_after(kind: String, at: Vector3, most: int) -> Dictionary:
	m.make_car(at, Color.WHITE, 0.3)
	var v = m.cars[-1]
	m.skin(v, kind)
	if kind == "moto":
		v.set_meta("kind", "moto")
	m.drive45.throw(v, Vector3.ZERO, Vector3.ZERO)
	var w = m.water60
	var r := {"afloat": 0, "under": -1, "nose": 0.0, "v": v}
	for i in most:
		await wait(1)
		if not w.holds(v):
			continue
		if v.has_meta("sunk"):
			r.under = i
			break
		r.afloat += 1
		r.nose = minf(r.nose, v.global_basis.z.y * -1.0)
	return r

func run():
	var w = m.water60
	m.slowmo39.enabled = false
	m.life.wanted = 0
	check("the ground: town, river, bridge", w.base(Vector3(50, 0, 0)) == 0.0 and w.base(Vector3(119, 0, -30)) < -4.0 and w.base(Vector3(119, 0, w.crossings[0][0] + 3.0)) == 0.0, w.crossings)
	# over the rail into the water
	m.player.position = Vector3(108, 0, -30)
	m.player.rotation.y = -PI / 2
	m.yaw = -PI / 2
	m.money.weapon = "pistol"
	await wait(5)
	m.jump()
	check("JUMP at the railing climbs over it", not w.move.is_empty())
	await until(func(): return w.swimming, 200)
	await wait(200)
	check("the hero floats with the head above the water", w.swimming and absf(m.player.position.y + 1.45 - w.LEVEL) < 0.2, m.player.position)
	check("no weapon in the hands while swimming", m.money.weapon == "fist")
	var from: Vector3 = m.player.position
	m.joy = Vector2(0, -1)
	await wait(90)
	var slow: float = m.player.position.x - from.x
	check("swims where the stick points, lying in the water", slow > 1.5 and w.flat > 0.9, [slow, w.flat])
	from = m.player.position
	m.sprint = true
	await wait(90)
	check("the fast crawl is faster", m.player.position.x - from.x > slow * 1.2, m.player.position.x - from.x)
	m.sprint = false
	m.joy = Vector2.ZERO
	m.jump()
	await wait(90)
	check("dives and uses up the air", w.diving and m.player.position.y < w.LEVEL - 2.2 and w.air < w.AIR, [m.player.position.y, w.air])
	w.air = 0.1
	await wait(150)
	check("comes up again when the air is gone", not w.diving and m.player.position.y > w.LEVEL - 1.7, m.player.position.y)
	m.joy = Vector2(0, 1)
	var out: bool = await until(func(): return not w.swimming and w.move.is_empty(), 1200)
	m.joy = Vector2.ZERO
	await wait(5)
	check("climbs out over the bank", out and m.player.position.x < 109.5 and m.player.position.y >= 0.0 and not m.busy, m.player.position)
	check("and has the weapon back", m.money.weapon == "pistol" and m.player.collision_layer == 1)
	check("stands upright on land", m.player_person.model.position.length() < 0.05 or await until(func(): return m.player_person.model.position.length() < 0.05, 60))
	# through the railing with a car
	m.make_car(Vector3(100, 0, -40), Color.RED, -PI / 2)
	var v = m.cars[-1]
	m.player.hide()
	m.car = v
	m.drive45.take(v)
	m.speed = 5.0
	await wait(80)
	var kept: int = w.smashed
	v.position = Vector3(99, 0, -40)
	m.speed = 20.0
	m.drive45.take(v)
	var fell: bool = await until(func(): return w.holds(v), 200)
	check("the railing holds a slow car and breaks under a fast one", kept == 0 and w.smashed == 1 and fell, [kept, w.smashed, v.position])
	await wait(70)
	check("the car floats at first", v.position.y > w.LEVEL - 2.6 and m.car == v, v.position)
	m.toggle_car()
	await wait(5)
	check("EXIT works in the water", m.car == null and w.swimming and m.player.position.distance_to(v.position) < 4.5)
	await until(func(): return v.has_meta("sunk"), 1500)
	await wait(200)
	check("the car goes down", v.has_meta("sunk") and v.position.y < w.LEVEL - 1.3 and not v in m.cars, v.position)
	m.player.position = Vector3(106, 0, -30)
	await wait(20)
	check("leaves the water when put somewhere else", not w.swimming)
	# how long others take
	var car: Dictionary = await sunk_after("sedan", Vector3(119, 1, -70), 1500)
	var bike: Dictionary = await sunk_after("moto", Vector3(119, 1, -80), 1500)
	var bus: Dictionary = await sunk_after("bus", Vector3(119, 2, -90), 2600)
	check("a motorbike sinks at once, a car later, a bus last", bike.under > 0 and car.under > 0 and bike.afloat < car.afloat * 0.5 and (bus.under < 0 or bus.afloat > car.afloat * 1.3), [bike.afloat, car.afloat, bus.afloat])
	check("the heavy nose goes first", car.nose < -0.25, car.nose)
	# things
	m.player.position = Vector3(107, 0, -30)
	await wait(40)
	var crate = m.props30.spawn("crate", Vector3(115, 1, -27))
	var bin = m.props30.spawn("bin", Vector3(117, 1, -31))
	var bar = m.props30.spawn("barrel", Vector3(113, 1, -33))
	await wait(240)
	check("crate, bin and barrel float", [crate, bin, bar].all(func(b): return absf(b.global_position.y - w.LEVEL) < 0.45), [crate.global_position.y, bin.global_position.y, bar.global_position.y])
	var z: float = crate.global_position.z
	await wait(120)
	check("and drift with the river", crate.global_position.z > z + 0.2, crate.global_position.z - z)
	# a limp body
	var e = m.life.peds[0]
	var who = e.p.get_meta("person")
	e.p.position = Vector3(108.5, 0, -36)
	e.p.visible = true
	await wait(3)
	m.money.knock(e, Vector3.RIGHT, 3.0, Vector3(5.5, 4.5, 0), false)
	await wait(200)
	check("a limp body floats", who.doll != null and who.doll.pos[1].y > w.LEVEL - 0.9 and who.doll.pos[1].y < w.LEVEL + 0.3, who.doll.pos[1] if who.doll else null)
	# somebody else crosses the river: swims instead of walking on it
	var n := Node3D.new()
	var p = load("res://person.gd").new()
	n.add_child(p)
	m.add_child(n)
	n.position = Vector3(114, 0, -28)
	for i in 90:
		n.position.x += 0.02
		await wait(1)
	check("people swim as well", absf((p.model.global_transform * Vector3(0, 1.32, 0)).y - w.LEVEL + 0.13) < 0.15 and w.poses.has(p) and w.poses[p].amount > 0.9, p.model.global_transform * Vector3(0, 1.32, 0))
	n.position = Vector3(106, 0, -28)
	await wait(60)
	check("and walk again on land", p.model.position.length() < 0.01 and not w.poses.has(p), p.model.position)
	n.queue_free()
	# a grenade falls in and sinks
	var g = load("res://nade48.gd").new()
	g.kind = "grenade"
	m.add_child(g)
	g.position = Vector3(119, 2, -30)
	await wait(100)
	check("a grenade sinks", is_instance_valid(g) and g.position.y < w.LEVEL - 0.5, g.position if is_instance_valid(g) else null)
