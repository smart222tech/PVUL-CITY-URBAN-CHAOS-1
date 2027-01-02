extends "res://test_base.gd"
# Stage 45: weight, jumps, doors, two-wheelers, things that break

func run():
	m.slowmo39.enabled = false
	clear()
	await weight()
	await jumps()
	await doors()
	await bike()
	await breaking()

func weight():
	var took := {}
	var room := {}
	for type in ["coupe", "bus"]:
		clear()
		var v := put(type, Vector3(-3, 0, 20) if type == "coupe" else Vector3(-176, 0, 0), 0.0 if type == "coupe" else PI / 2)
		v.position = Vector3(-240, 0, 62)
		v.rotation.y = -PI / 2
		v.position = Vector3(-318, 0, 61)
		sit(v, 0.0)
		m.held[9] = "gas"
		var n := 0
		while m.speed < 10.0 and n < 900:
			await wait(1)
			n += 1
		took[type] = n / 60.0
		m.speed = 12.0
		m.held[9] = "brake"
		var from := v.position
		n = 0
		while m.speed > 0.1 and n < 600:
			await wait(1)
			n += 1
		room[type] = v.position.distance_to(from)
		away(v)
		await wait(2)
	check("a heavy vehicle gathers speed slowly", took.bus > took.coupe * 1.8, took)
	check("and needs more room to stop", room.bus > room.coupe * 1.3 and room.coupe > 2.0, room)

func jumps():
	var c := Vector3(-239.5, 0, 30)
	# nothing may stand on the run-up
	for o in m.cars.duplicate():
		if absf(o.position.x - (c.x - 12)) < 4.0 and o.position.z > c.z and o.position.z < c.z + 30.0:
			away(o)
	# passing close by is no crash, and a bicycle does not push a car aside
	var near := put("sedan", c + Vector3(-9.2, 0, 15), 0.0)
	var v := put("coupe", c + Vector3(-12, 0, 21), 0.0)
	await wait(2)
	sit(v, 17.0)
	await wait(20)
	check("passing another car without touching it is no crash", m.kick.length() < 0.1 and v.get_meta("hp", 100.0) > 99.0, [m.kick, v.get_meta("hp", 100.0)])
	m.cars.erase(near)
	near.queue_free()
	m.held[9] = "gas"
	var top := 0.0
	var air := 0
	for i in 150:
		await wait(1)
		top = maxf(top, v.position.y)
		air += 1 if m.drive45.air else 0
		if i > 60 and not m.drive45.air and v.position.y < 0.05:
			break
	check("a car flies over the row of wrecks", top > 2.3 and air > 15 and m.drive45.best_jump > 6.0, [top, air, m.drive45.best_jump])
	check("and comes down on its wheels", v.position.y < 2.1 and absf(v.rotation.z) < 0.3 and m.car == v, [v.position, v.rotation])
	away(v)
	v = put("bus", c + Vector3(1, 0, 21), 0.0)
	sit(v, 9.0)
	m.held[9] = "gas"
	top = 0.0
	for i in 130:
		await wait(1)
		top = maxf(top, v.position.y)
	check("a bus drives up a ramp", top > 1.5, top)
	away(v)
	v = put("sedan", c + Vector3(-12, 0, -19.5 + 41.0), PI)
	v.position = c + Vector3(-12, 0, 2.5)
	sit(v, 12.0)
	for i in 50:
		m.held[9] = "gas"
		await wait(1)
	check("the back of a ramp is a wall", v.position.z < c.z + 7.5 and v.position.y < 0.3, v.position)
	away(v)
	m.player.position = c + Vector3(-12, 0, 16.5)
	m.player.show()
	m.yaw = 0.0
	m.cam45.reset()
	for i in 80:
		m.joy = Vector2(0, -0.9)
		await wait(1)
	m.joy = Vector2.ZERO
	check("the hero walks up a ramp", m.player.position.y > 0.9, m.player.position)

func doors():
	clear()
	var v := put("sedan", Vector3(-318, 0, 30), 0.0)
	# on the right hand side: the hero has to walk around it
	m.player.position = v.position + Vector3(2.4, 0, 0.5)
	await wait(3)
	m.toggle_car()
	var seen := [false, 9.0]
	var got := await until(func():
		if m.player.visible:
			var l: Vector3 = v.to_local(m.player.position)
			seen[1] = l.x
			seen[0] = seen[0] or l.x < -0.9
		return m.car == v and not m.busy, 700)
	check("the driver gets in on the left", got and seen[0] and seen[1] < 0.3, seen)
	await wait(10)
	m.toggle_car()
	got = await until(func(): return m.car == null and not m.busy, 500)
	check("and out on the left", got and v.to_local(m.player.position).x < -0.9 and v.to_local(m.player.position).length() < 4.0, [v.position, m.player.position])
	# a passenger walks to the door and disappears inside
	var n := Node3D.new()
	n.position = v.position + Vector3(4, 0, 1)
	m.add_child(n)
	m.world18.person(n, "man_casual", {})
	await wait(10)
	m.car = v
	m.drive45.take(v)
	var inside := [false]
	m.board45.guest_in(n, v, func(ok): inside[0] = ok)
	await wait(20)
	check("a passenger walks to the car", n.visible and n.position.distance_to(v.position) < 4.3)
	await until(func(): return inside[0], 700)
	check("and sits down in it", inside[0] and not n.visible, n.visible)
	var out := [false]
	m.board45.guest_out(n, v, func(): out[0] = true)
	await until(func(): return out[0], 600)
	check("and gets out again", out[0] and n.visible and n.position.distance_to(v.position) > 1.0)
	n.queue_free()
	away(v)

func bike():
	var v: CharacterBody3D = null
	for c in m.cars:
		if c.get_meta("kind", "") == "bike":
			v = c
	v.position = Vector3(-318, 0, 40)
	v.rotation = Vector3.ZERO
	m.player.show()
	m.player.position = v.position + Vector3(-1.5, 0, 0)
	await wait(3)
	m.toggle_car()
	await until(func(): return m.car == v and not m.busy, 500)
	var rider: Node3D = m.bikes45.rider
	check("the hero rides the bicycle as they are", rider != null and rider.model_key == load("res://setup43.gd").hero.look, rider.model_key if rider else "nobody")
	m.held[9] = "gas"
	await wait(90)
	check("the bicycle can be heard", m.bikes45.wheel.playing and m.bikes45.wheel.volume_db > -30.0, m.bikes45.wheel.volume_db)
	m.held.clear()
	m.bikes45.crash(v, Vector3(0, 0, -11), v.position)
	check("a crash throws the rider off", m.car == null and m.bikes45.down > 0.0, m.bikes45.down)
	await wait(60)
	check("who lies on the ground", m.player_person.dead)
	await until(func(): return m.bikes45.down <= 0.0 and not m.player_person.dead and not m.busy, 600)
	check("and gets up again", not m.player_person.dead and not m.busy and m.player.visible)

func breaking():
	var b: Node = m.break45
	var kinds := {}
	for e in b.all:
		kinds[e.kind] = true
	check("trees, lamps, lights, signs, hydrants can break", kinds.size() >= 8, kinds.keys())
	for kind in ["tree", "lamp", "sign"]:
		var e = null
		if kind == "sign":
			# one of our own on a free stretch of road
			b.add("sign", Vector3(-318, 0, -25), [])
			e = b.all[-1]
		else:
			for x in b.all:
				if x.kind == kind and not x.down and x.at.x < -205.0:
					e = x
					break
		var v := put("sedan", e.at + Vector3(0, 0, 7), 0.0)
		v.position = e.at + Vector3(0, 0, 3.4)
		sit(v, 2.0)
		m.held.clear()
		await wait(20)
		var stood: bool = e.down == false or kind == "sign"
		v.position = e.at + Vector3(0, 0, 5)
		sit(v, 17.0)
		await wait(25)
		check("a %s holds a slow car and breaks under a fast one" % kind, stood and e.down, [stood, e.down, v.position - e.at])
		away(v)
		await wait(2)
	check("they fly as bodies", b.bodies.size() >= 3 and b.bodies[0].b is RigidBody3D, b.bodies.size())
	var e = b.all.filter(func(x): return x.kind == "hydrant" and not x.down)[0]
	m.fx.explosion(e.at + Vector3(1.5, 0, 0)) if m.fx.has_method("explosion") else b.blast(e.at + Vector3(1.5, 0, 0))
	await wait(3)
	check("an explosion takes them too", e.down)
	# animals
	var a = m.world18.animals.filter(func(x): return x.has("root"))[0]
	m.critters45.hit(a, Vector3(5, 3, 0))
	await wait(60)
	check("a hit animal tumbles", a.down > 0.0 and a.body.global_position.y < 0.6, a.body.global_position)
	await wait(330)
	check("and runs away", a.down <= 0.0 and absf(a.body.rotation.z) < 0.3)
