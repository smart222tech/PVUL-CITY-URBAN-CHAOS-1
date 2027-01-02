extends "res://test_base.gd"
# Stage 64: the vehicle database and the dealership — every model of the catalogue is complete and really differs,
# buying, owning, saving, delivery, and how the new cars drive

func place(p: Vector3):
	m.player.global_position = p
	m.player.velocity = Vector3.ZERO
	m.focus = p

# best speed after some seconds of full gas on the straight road through the west
func launch(type: String, frames: int) -> Array:
	var v := put(type, Vector3(-209, 0, 42), 0.0)
	await wait(4)
	sit(v, 0.0)
	m.held[7] = "gas"
	var from := v.global_position
	var best := 0.0
	for i in frames:
		await wait(1)
		best = maxf(best, m.speed)
	m.held.clear()
	var far := from.distance_to(v.global_position)
	away(v)
	await wait(4)
	return [best, far]

func run():
	var F = load("res://fleet64.gd")
	var D = m.dealer64
	var VG = load("res://vehicle_glb.gd")
	clear()
	# the database
	var seen := {}
	for id in F.CARS:
		var c: Dictionary = F.CARS[id]
		var full := true
		for k in ["maker", "model", "category", "rarity", "description", "length", "width", "maximum_speed", "acceleration", "braking", "handling", "mass", "durability", "fuel_capacity", "price", "unlock", "engine", "drive", "power", "door", "cabin", "paints"]:
			full = full and c.has(k)
		check("%s: every field is there" % id, full)
		check("%s: maker and class are known" % id, F.MAKERS.has(c.maker) and F.CATEGORIES.has(c.category))
		for l in ["en", "de", "ru"]:
			full = full and c.description.get(l, "") != ""
		check("%s: described in three languages" % id, full)
		check("%s: a model of its own" % id, ResourceLoader.exists(VG.path(id)) and not seen.has(VG.path(id)))
		seen[VG.path(id)] = true
		check("%s: has an engine" % id, m.sound34.CLASS.has(c.engine) and m.sound34.streams.has("eng_%s_drive" % c.engine))
		var v := put(id, Vector3(-209, 0, 20), 0.0)
		await wait(3)
		var body = null
		for n in v.get_children():
			if "kind" in n and "wheels" in n:
				body = n
		check("%s: loads with four wheels" % id, body != null and body.wheels.size() == 4)
		check("%s: drives by its own numbers" % id, absf(m.profile(v)[1] - c.maximum_speed) < 0.01 and m.drive45.FEEL.has(id) and m.chassis62.KINDS.has(id))
		away(v)
	# classes feel different
	var slow: Array = await launch("hatchback", 200)
	var street: Array = await launch("redline", 200)
	var top: Array = await launch("phantomx", 200)
	check("the supercar leaves the street coupe behind, and that one a small car", top[1] > street[1] + 2.0 and street[1] > slow[1] + 2.0, [slow, street, top])
	var muscle: Array = await launch("raven", 200)
	var hyper: Array = await launch("volterra", 200)
	check("the hypercar is the fastest, the compact the slowest of the catalogue", hyper[1] > top[1] and muscle[1] > slow[1] and F.CARS.vortexcity.maximum_speed < F.CARS.novara.maximum_speed, [hyper, muscle])
	# Stage 65: air
	var A = m.air65
	var x := put("volterra", Vector3(-209, 0, 42), 0.0)
	await wait(3)
	sit(x, 32.0)
	A.begin(x, 32.0, false, 0.016)
	var d1: float = A.down
	A.begin(x, 16.0, false, 0.016)
	check("the wing presses with the square of the speed", d1 > 0.09 and absf(d1 / maxf(A.down, 0.001) - 4.0) < 0.1, [d1, A.down])
	for i in 30:
		A.begin(x, 32.0, true, 0.016)
	check("the tail stands up under braking and holds", A.flap > 0.95 and A.stop(32.0) > 5.0 and A.down > d1, [A.flap, A.stop(32.0)])
	var flap = null
	for n in x.get_children():
		if "flap" in n and n.flap:
			flap = n
	check("one can see it", flap != null)
	var flat_z: Transform3D = flap.flap.transform
	flap.lift_flap(1.0)
	var fb: AABB = flap.flap.get_aabb()
	var front_edge := Vector3(fb.get_center().x, fb.end.y, fb.end.z)
	check("its front edge rises", (flap.flap.transform * front_edge).y > (flat_z * front_edge).y + 0.15, [(flat_z * front_edge).y, (flap.flap.transform * front_edge).y])
	away(x)
	# in the wake of a bus
	var y := put("redline", Vector3(-209, 0, 42), 0.0)
	var big := put("bus", Vector3(-209, 0, 29), 0.0)
	await wait(3)
	sit(y, 24.0)
	check("nothing in front, nothing to gain", A.wake(y, 24.0) == 0.0)
	m.life.traffic.append({"b": big})
	var w: float = A.wake(y, 24.0)
	m.life.traffic.pop_back()
	check("behind a bus the air helps", w > 0.5, w)
	away(y)
	away(big)
	await wait(3)
	# the showroom
	m.money.cash = 30000
	m.money.cars = []
	place(D.HOUSE + Vector3(0, 0, 10))
	await wait(60)
	check("the doors open for people", D.gap > 0.9, D.gap)
	place(D.DESK)
	await until(func(): return D.open, 120)
	check("the counter opens the catalogue", D.open and get_tree().paused)
	D.at = D.ids().find("phantomx")
	D.buy()
	check("too expensive: nothing happens", m.money.cash == 30000 and m.money.cars.is_empty() and D.open)
	D.at = D.ids().find("redline")
	D.colour = 1
	D.fill()
	D.buy()
	check("bought", m.money.cash == 30000 - F.CARS.redline.price and m.money.cars.size() == 1 and not D.open and not get_tree().paused, m.money.cars)
	await wait(5)
	var mine: CharacterBody3D = m.cars[-1]
	check("it waits on the bay in the chosen colour", mine.get_meta("type") == "redline" and mine.global_position.distance_to(D.BAY) < 1.0 and mine.get_meta("paint").to_html(false) == F.CARS.redline.paints[1])
	D.at = D.ids().find("redline")
	D.buy()
	check("nobody pays twice", m.money.cars.size() == 1 and m.money.cash == 30000 - F.CARS.redline.price)
	# saved
	m.money.cars = []
	var cfg := ConfigFile.new()
	cfg.load("user://money.ini")
	m.money.cars = cfg.get_value("m2", "cars", [])
	check("the garage is saved", m.money.cars.size() == 1 and m.money.cars[0].id == "redline")
	m.shop45.apply(mine, "paint", Color("27ae60"))
	m.shop45.apply(mine, "engine", Color.WHITE)
	check("the workshop's work is remembered", m.money.cars[0].paint == "27ae60" and m.money.cars[0].tune.get("engine", 0) == 1, m.money.cars[0])
	# far away and brought back
	mine.global_position = Vector3(-209, 0, 42)
	await wait(3)
	D.bring()
	await wait(5)
	var count := 0
	for v in m.cars:
		if is_instance_valid(v) and v.get_meta("mine", "") == "redline":
			count += 1
	var again: CharacterBody3D = m.cars[-1]
	check("delivered, and there is only one", count == 1 and again.global_position.distance_to(D.BAY) < 1.0, count)
	check("with colour and engine as it was", again.get_meta("paint").to_html(false) == "27ae60" and again.get_meta("tune").get("engine", 0) == 1)
	place(again.global_position + Vector3(-2.2, 0, 0))
	await wait(10)
	await get_in(again)
	check("one can get in and drive away", m.car == again)
	# strength counts
	var a := put("redline", Vector3(-209, 0, 30), 0.0)
	var b := put("phantomx", Vector3(-209, 0, 42), 0.0)
	m.fx.hit(a, 20.0)
	m.fx.hit(b, 20.0)
	check("the light supercar suffers more from the same blow", b.get_meta("hp") < a.get_meta("hp") - 2.0, [a.get_meta("hp"), b.get_meta("hp")])
