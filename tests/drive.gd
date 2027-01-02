extends "res://test_base.gd"
# Stage 45: weight, jumps, doors, two-wheelers, things that break

func run():
	await wet_roads()
	await drifting()
	await panel()
	m.slowmo39.enabled = false
	clear()
	await weight()
	await jumps()
	await doors()
	await bike()
	await breaking()
	await wheels()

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

# ---- Stage 59: rain, slides, nitro, the controls of a car ----
func slide_run(hand: bool, wet: float) -> Dictionary:
	clear()
	m.weather59.wet = wet
	m.weather59.mode = "rain" if wet > 0.0 else "dry"
	m.slowmo39.enabled = false
	var v := put("coupe", Vector3(-317, 0, 60), 0.0)
	await wait(3)
	v.collision_mask = 0           # open ground: nothing in the way
	v.collision_layer = 0
	sit(v, 17.0)
	m.held[9] = "gas"
	m.joy = Vector2(1, 0)
	if hand:
		m.held[8] = "hand"
	await wait(30)
	m.held.erase(8)
	await wait(50)
	var r := {"angle": absf(m.drift59.angle), "slide": m.drift59.slide, "points": m.drift59.points, "times": m.drift59.times}
	var cash: int = m.money.cash
	# caught by steering against it
	m.joy.x = -0.5
	await wait(40)
	m.joy.x = 0.0
	await wait(70)
	r.after = absf(m.drift59.angle)
	r.speed = m.speed
	await wait(70)
	r.paid = m.money.cash - cash
	away(v)
	m.joy = Vector2.ZERO
	await wait(2)
	return r

func wet_roads():
	var W = m.weather59
	check("dry roads hold fully and carry no water", W.grip() == 1.0 and W.wet == 0.0 and W.layer_mats[0].next_pass == null, [W.grip(), W.wet])
	W.mode = "rain"
	W.wet = 0.0
	await until(func(): return W.rain > 0.95, 1000)
	check("rain sets in by itself", W.rain > 0.95 and W.drop_node.visible and W.sound.playing, W.rain)
	W.wet = 1.0
	await wait(3)
	check("wet asphalt gets its mirror and less grip", W.layer_mats[0].next_pass == W.wet_mt and W.grip() < 0.8, W.grip())
	var stop := []
	for wet in [0.0, 1.0]:
		clear()
		W.mode = "rain" if wet > 0.0 else "dry"
		W.wet = wet
		var v := put("sedan", Vector3(-318, 0, 61), 0.0)
		await wait(3)
		sit(v, 15.0)
		m.joy = Vector2(0.7, 0)
		await wait(45)
		stop.append(absf(wrapf(v.rotation.y, -PI, PI)))
		m.joy = Vector2.ZERO
		away(v)
		await wait(2)
	check("the same bend is wider in the wet", stop[1] < stop[0] - 0.04, stop)
	W.mode = "dry"
	W.wet = 0.5
	await wait(150)
	check("the roads dry again", W.wet == 0.0 and W.layer_mats[0].next_pass == null, W.wet)

func drifting():
	var a := await slide_run(true, 0.0)
	check("the handbrake lets the tail go", a.angle > 0.45 and a.slide > 0.5, a)
	check("steering against it catches the car", a.after < 0.15 and a.speed > 12.0, a)
	check("a drift brings points, a multiplier and money", a.points > 200.0 and a.times > 1.2 and a.paid > 8, a)
	var b := await slide_run(false, 0.0)
	var c := await slide_run(false, 1.0)
	check("gas alone: no slide on dry ground, a slide on wet", b.slide < 0.1 and c.slide > 0.5, [b, c])
	m.weather59.wet = 0.0
	m.weather59.mode = "dry"
	m.drift59.points = 900.0
	m.drift59.drop()
	check("a crash costs the points", m.drift59.points == 0.0)
	var fast := []
	for nitro in [false, true]:
		clear()
		var v := put("coupe", Vector3(-318, 0, 90), 0.0)
		await wait(3)
		v.collision_mask = 0
		sit(v, 8.0)
		m.drift59.nos = 1.0
		m.held[9] = "gas"
		if nitro:
			m.held[8] = "nitro"
		await wait(90)
		fast.append([m.speed, m.drift59.nos, m.drift59.flame_node.visible])
		away(v)
		await wait(2)
	check("nitro pushes hard and uses up the bottle", fast[1][0] > fast[0][0] + 5.0 and fast[1][1] < 0.75 and fast[1][2] and not fast[0][2], fast)
	m.drift59.nos = 0.2

func panel():
	var D = m.dash59
	clear()
	var v := put("coupe", Vector3(-318, 0, 61), 0.0)
	await wait(3)
	sit(v, 6.0)
	await wait(3)
	check("the dashboard shows in a car", D.on and D.visible and not m.base.visible)
	m._input(finger(3, D.arrow_at(-1), true))
	await wait(20)
	var left: float = m.joy.x
	m._input(swipe(3, D.arrow_at(1), Vector2(150, 0)))
	await wait(40)
	var right: float = m.joy.x
	m._input(finger(3, D.arrow_at(1), false))
	await wait(20)
	check("arrows steer, also when the thumb slides over, and let go", left < -0.9 and right > 0.9 and m.joy.x == 0.0, [left, right, m.joy.x])
	var got := []
	for e in [[D.nitro_at(), "nitro"], [D.hand_at(), "hand"], [m.gas.get_global_rect().get_center(), "gas"], [m.brake.get_global_rect().get_center(), "brake"]]:
		m._input(finger(4, e[0], true))
		got.append(m.held.get(4, "") == e[1])
		m._input(finger(4, e[0], false))
		got.append(not m.held.has(4))
	check("nitro, handbrake and both pedals answer", not false in got, got)
	D.arrows = false
	await wait(2)
	check("the stick can be chosen instead", m.base.visible and not D.press(3, D.arrow_at(-1)))
	D.arrows = true
	away(v)
	await wait(3)
	check("on foot the stick is back", m.base.visible and not D.on)

# Stage 62: weight that moves, and every wheel on its own piece of ground
func one(kind: String, at: Vector3, v0: float, pedal: String, x: float, n: int) -> Dictionary:
	clear()
	var v := put(kind, at, 0.0)
	await wait(2)
	v.collision_mask = 0
	v.collision_layer = 0
	sit(v, v0)
	var C = m.chassis62
	var r := {"spin": 0.0, "lean": 0.0, "shift": Vector2.ZERO, "front": 1.0, "rear": 1.0, "over": false, "wheels": C.load}
	for i in n:
		if pedal != "":
			m.held[9] = pedal
		m.joy.x = x
		await wait(1)
		r.spin = maxf(r.spin, C.spin)
		r.lean = maxf(r.lean, absf(C.lean))
		if C.shift.length() > r.shift.length():
			r.shift = C.shift
			r.front = C.front
			r.rear = C.rear
			r.wheels = C.load.duplicate()
		if C.going_over:
			r.over = true
			break
	r.room = v.global_position.distance_to(at)
	r.turn = wrapf(v.rotation.y, -PI, PI)
	r.v = v
	m.joy = Vector2.ZERO
	m.held.clear()
	if not r.over:
		away(v)
	await wait(2)
	return r

func wheels():
	m.slowmo39.enabled = false
	m.weather59.mode = "dry"
	m.weather59.wet = 0.0
	m.life.set_physics_process(false)
	var road := Vector3(-60, 0, 84)
	var a := await one("sedan", road, 15.0, "brake", 0.0, 50)
	check("braking presses the front wheels down", a.shift.x > 0.2 and a.front > a.rear and a.wheels[0] > a.wheels[2] * 1.8, a)
	var b := await one("coupe", road, 0.0, "gas", 0.0, 60)
	check("gas presses the rear down, and they spin at first", b.shift.x < -0.1 and b.wheels[2] > b.wheels[0] and b.spin > 0.3, b)
	var c := await one("sedan", road, 15.0, "", 0.7, 40)
	check("a bend to the right presses the left wheels", c.shift.y < -0.2 and c.wheels[0] > c.wheels[1] * 1.5 and c.lean < 0.02, c)
	m.weather59.mode = "rain"
	m.weather59.wet = 1.0
	var w := await one("sedan", road, 20.0, "brake", 0.0, 75)
	m.weather59.mode = "dry"
	m.weather59.wet = 0.0
	var d := await one("sedan", road, 20.0, "brake", 0.0, 75)
	check("a wet road needs more room to stop", w.room > d.room + 1.0, [w.room, d.room])
	# two wheels beside the autobahn: it pulls that way
	var C = m.chassis62
	var edge := Vector3(-322.0 + 5.4, 0, 52)
	var e := await one("sedan", edge, 16.0, "brake", 0.0, 40)
	check("half on the grass it turns to that side", e.turn < -0.008, e.turn)
	# tall and short
	var s := await one("coupe", road, 17.0, "gas", 1.0, 130)
	check("a low car stays on its wheels", s.lean < 0.02 and not s.over, s)
	var t := await one("truck", road, 17.0, "gas", 1.0, 110)
	check("a truck lifts its inner wheels", t.lean > 0.04 or t.over, t)
	if t.over:
		C.going_over = false
		away(t.v)
	var open := Vector3(-250, 0, 120)
	m.health61.hp = 100.0
	var o := await one("ambulance", open, 17.0, "gas", 1.0, 260)
	check("an ambulance goes over in a mad bend", o.over and C.going_over and m.car == o.v, o)
	check("it comes to rest", await until(func(): return not C.going_over, 900), o.v.global_position)
	await wait(3)
	check("the driver is hurt and out, or goes on", m.health61.hp < 100.0 and (m.car == null) == o.v.has_meta("flipped"), [m.health61.hp, m.car, o.v.has_meta("flipped")])
	check("and can act again", await until(func(): return not m.busy, 400))
	m.car = null
	away(o.v)
	m.life.set_physics_process(true)
