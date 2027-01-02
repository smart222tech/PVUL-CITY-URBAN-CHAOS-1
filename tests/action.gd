extends "res://test_base.gd"
# Stage 45: camera, aiming, grenades, the workshop and the new district

func run():
	m.slowmo39.enabled = false
	clear()
	await camera()
	await aiming()
	await carrying()
	await reflexes()
	await workshop()
	await world()

func camera():
	m.player.show()
	m.player.position = Vector3(-318, 0, 20)
	m.player.rotation.y = 0.0
	m.view = 0
	m.cam45.reset()
	m.money.weapon = "fist"
	await wait(60)
	for view in [0, 2, 5]:
		m.view = view
		m.cam45.reset()
		await wait(30)
		var was: Vector3 = m.cam.global_position - m.focus
		m._input(finger(3, Vector2(700, 300), true))
		m._input(finger(4, Vector2(850, 300), true))
		await wait(3)
		var start: Vector3 = m.cam.global_position - m.focus
		for i in 20:
			m._input(swipe(3, Vector2(700 + i * 6, 300), Vector2(6, 0)))
			m._input(swipe(4, Vector2(850 + i * 12, 300), Vector2(12, 0)))
			await wait(1)
		m._input(finger(3, Vector2.ZERO, false))
		m._input(finger(4, Vector2.ZERO, false))
		await wait(20)
		var now: Vector3 = m.cam.global_position - m.focus
		check("view %d: two fingers begin where the camera is" % view, was.distance_to(start) < 2.5, was.distance_to(start))
		check("view %d: turned and nearer" % view, now.length() < was.length() * 0.8 and Vector2(was.x, was.z).normalized().distance_to(Vector2(now.x, now.z).normalized()) > 0.3, [was, now])
		var yaw: float = m.yaw
		for i in 60:
			m.joy = Vector2(0.5, -0.5)
			await wait(1)
		m.joy = Vector2.ZERO
		check("view %d: and it stays" % view, absf(wrapf(m.yaw - yaw, -PI, PI)) < 0.03, m.yaw - yaw)
	m.view = 0
	m.cam45.reset()

func aiming():
	m.player.position = Vector3(-318, 0, 20)
	m.player.rotation.y = 0.0
	m.yaw = 0.0
	m.money.owned = ["fist", "pistol", "smg", "shotgun"]
	m.money.weapon = "pistol"
	m.money.clip["pistol"] = 12
	await wait(40)
	var w = m.life.peds.filter(func(x): return x.get("down", 0.0) <= 0.0)[0]
	var at := Vector3(-317.0, 0, 9)
	m.aim = true
	for i in 70:
		w.p.position = at
		await wait(1)
	check("aiming narrows the view and the spread", m.cam.fov < 36.0 and m.sight45.spread < 1.0, [m.cam.fov, m.sight45.spread])
	check("the crosshair settles on somebody close to it", m.sight45.lock != null and m.sight45.on_target, [m.sight45.lock, m.sight45.on_target])
	m.money.shoot()
	await wait(2)
	check("a shot kicks", m.sight45.kick.y > 0.004, m.sight45.kick)
	check("and hits what the crosshair shows", m.sight45.hits == 1 and w.get("down", 0.0) > 0.0, [m.sight45.hits, w.get("down", 0.0)])
	m.aim = false
	m.money.weapon = "smg"
	m.money.clip["smg"] = 30
	await wait(60)
	var calm: float = m.sight45.spread
	for i in 10:
		m.money.shoot()
		await wait(4)
	check("long bursts open the crosshair", m.sight45.spread > calm * 1.3, [calm, m.sight45.spread])
	m.life.wanted = 0
	# grenade called off, then thrown
	m.money.nades = 2
	await wait(5)
	var g: Vector2 = m.money.nade_btn.get_global_rect().get_center()
	m.money._input(finger(5, g, true))
	await wait(20)
	check("the cross for calling off is shown", m.sight45.nade_x.visible)
	var x: Vector2 = m.sight45.nade_x.get_global_rect().get_center()
	m.money._input(swipe(5, x, x - g))
	await wait(2)
	m.money._input(finger(5, x, false))
	await wait(2)
	check("a throw can be called off", m.money.nades == 2 and not m.sight45.nade_x.visible, m.money.nades)
	m.money._input(finger(5, g, true))
	await wait(20)
	m.money._input(finger(5, g, false))
	await wait(2)
	check("or done", m.money.nades == 1, m.money.nades)
	await wait(200)

# Stage 57: bodies with reflexes
func reflexes():
	m.slowmo39.enabled = false
	var at := Vector3(-317.0, 0, 9)
	m.player.position = at + Vector3(0, 0, -5)
	m.car = null
	var w = m.life.peds[2]
	var p = w.p.get_meta("person")
	await ready_at(w, at)
	check("a shove starts a body with reflexes", m.money.stagger(w, Vector3(0, 0.2, 2.2)) and p.doll != null and p.doll.mood == 0)
	var d = p.doll
	var n := 0
	while p.doll != null and n < 300:
		await wait(1)
		n += 1
	check("they step and keep their balance", d.steady and d.steps > 0 and not "fall" in d.path, [d.path, d.steps, n])
	await wait(40)
	check("and go on on their own feet", w.get("down", 0.0) <= 0.0 and not p.dead and p.lying.is_empty(), [w.get("down", 0.0), p.dead])
	await ready_at(w, at)
	m.sight45.strike({"what": "ped", "who": w, "at": at + Vector3(0.05, 0.5, -0.1)}, Vector3(0, 0, 1), "pistol")
	d = p.doll
	await until(func(): return p.doll == null, 400)
	check("a shot leg gives way, hands first", d.bad != 0 and d.path == ["stagger", "fall", "down"] and d.braced, [d.bad, d.path, d.braced])
	await until(func(): return not p.dead, 300)
	check("and they limp afterwards", p.limp > 0.0 and p.limp_leg == d.bad, [p.limp, p.limp_leg])
	await until(func(): return p.lying.is_empty(), 200)
	p.limp = 0.0
	await ready_at(w, at)
	m.money.knock(w, Vector3(0, 0, 1), 6.0)
	await wait(50)
	d = p.doll
	var hips: Vector3 = d.pos[0]
	var got: Dictionary = m.sight45.trace(hips + Vector3(0, 1.2, -2.5), (hips - hips - Vector3(0, 1.2, -2.5)).normalized(), 30.0)
	check("a lying body can be hit", got.what == "body" and got.who == d, got.what)
	var old: Vector3 = d.speed_of(0)
	d.blow(hips, Vector3(0, 0, 5))
	check("and the bullet pushes it", d.speed_of(0).z - old.z > 4.0, d.speed_of(0) - old)
	await until(func(): return p.doll == null, 500)
	check("nobody stays in the list", not d in m.sight45.Alive.all)

func ready_at(w: Dictionary, at: Vector3):
	var p = w.p.get_meta("person")
	p.dead = false
	for i in 100:
		w.b = at
		w.c = Vector3.ZERO
		w.down = 0.0
		w.soft = 0.0
		w.talk = 0.0
		w.panic = 0.0
		w.erase("cower")
		w.erase("chat")
		w.p.position = at
		w.p.rotation = Vector3.ZERO
		await wait(1)
	p.position = Vector3.ZERO

# Stage 56: lift, carry, put down, throw
func carrying():
	var C: Node = m.carry56
	var P: Node = m.props30
	m.life.wanted = 0
	m.player.position = Vector3(-318, 0, 20)
	m.player.rotation.y = 0.0
	m.money.weapon = "pistol"
	await wait(5)
	var b: RigidBody3D = P.spawn("chair", Vector3(-318, 0, 19))
	await wait(45)
	check("a thing in front can be taken", C.candidate() == b and C.btn.visible, C.candidate())
	var spot: Vector2 = C.btn.get_global_rect().get_center()
	C._input(finger(6, spot, true))
	await wait(50)
	check("it is in the hands, the gun is not", C.item == b and m.money.weapon == "fist" and b.global_position.y > 0.9, b.global_position)
	var was: Vector3 = m.player.position
	m.joy = Vector2(0, -1)
	await wait(40)
	m.joy = Vector2.ZERO
	await wait(20)
	check("and comes along", m.player.position.distance_to(was) > 1.5 and b.global_position.distance_to(m.player.position) < 1.7, m.player.position)
	C._input(finger(6, spot, true))
	await wait(60)
	check("put down in front, gun back", C.item == null and b.global_position.y < 0.6 and m.money.weapon == "pistol", [b.global_position, m.money.weapon])
	C.lift(b)
	await wait(45)
	var w = m.life.peds.filter(func(x): return x.get("down", 0.0) <= 0.0)[0]
	var f: Vector2 = m.money.fire.get_global_rect().get_center()
	m.money._input(finger(7, f, true))
	await wait(30)
	check("the arc shows where it will fly", m.money.arc[3].visible)
	var aim: Vector3 = C.arc_point(0.9) * Vector3(1, 0, 1)
	w.p.position = aim
	m.money._input(finger(7, f, false))
	for i in 90:
		if w.get("down", 0.0) <= 0.0:
			w.p.position = aim
		await wait(1)
	check("thrown, it knocks somebody over", C.item == null and w.get("down", 0.0) > 0.0, w.get("down", 0.0))
	m.life.wanted = 0
	C.lift(b)
	if C.item == null:
		m.player.position = b.global_position * Vector3(1, 0, 1) + Vector3(0, 0, 1)
		await wait(30)
		C.lift(b)
	m.busy = true
	await wait(3)
	m.busy = false
	check("arrest and boarding let it fall", C.item == null and not b.has_meta("held") and not b.freeze)
	m.life.wanted = 0

func workshop():
	m.life.wanted = 0
	clear()
	m.money.cash = 5000
	var v := put("sedan", m.shop45.spot(), PI / 2)
	sit(v, 0.0)
	m.fx.hit(v, 50.0, v.position + Vector3(0, 0, 2))
	var hp: float = v.get_meta("hp")
	check("the car is damaged", hp < 90.0, hp)
	check("the workshop opens when the car stops there", await until(func(): return m.shop45.open, 200))
	m.shop45.buy(m.shop45.repair_cost(), "repair")
	await until(func(): return not m.shop45.busy, 700)
	check("repaired and paid for", v.get_meta("hp") == 100.0 and m.money.cash < 5000, [v.get_meta("hp"), m.money.cash])
	m.shop45.buy(150, "paint", Color("27ae60"))
	await until(func(): return not m.shop45.busy, 700)
	check("painted", v.get_meta("custom") == Color("27ae60"))
	m.shop45.buy(500, "engine")
	await until(func(): return not m.shop45.busy, 700)
	check("tuned", v.get_meta("tune").engine == 1 and v.position.y < 0.01 and not get_tree().paused)
	away(v)
	m.player.show()

func world():
	var w: Node = m.west45
	check("the new district has homes, a yard and ramps", w.kerbs.size() > 20 and w.ramps > 15, [w.kerbs.size(), w.ramps])
	var path: Array = w.route(Vector3(5, 0, 10), Vector3(-294, 0, -48))
	var on := true
	for i in range(1, path.size() - 2):
		for k in 10:
			var p: Vector3 = (path[i] as Vector3).lerp(path[i + 1], k / 10.0)
			on = on and w.on_road(p)[0].distance_to(p) < 1.0
	check("the route to it follows roads", path.size() > 6 and on, path.size())
