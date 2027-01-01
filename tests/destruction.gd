extends "res://test_base.gd"
# Walls, fences and glass break only when they should, and grow back.
var D: Node

func broken(s) -> int:
	return s.sections.filter(func(c): return c.broken).size()

func ram(s, idx: int, sp: float):
	var sec = s.sections[idx]
	var n: Vector3 = sec.xf.basis.z
	var o: Vector3 = sec.xf.origin * Vector3(1, 0, 1)
	var c := Vector3(floorf(o.x / 30.0) * 30.0 + 15.0, 0, floorf(o.z / 30.0) * 30.0 + 15.0)
	if (o - c).dot(n) < 0:
		n = -n
	m.car.global_position = o + n * 6.0
	m.car.rotation = Vector3(0, atan2(n.x, n.z), 0)
	m.car.set_meta("hp", 100.0)
	m.kick = Vector3.ZERO
	await wait(1)
	m.speed = sp
	for i in int(540.0 / sp):
		if m.speed > 0.5:
			m.speed = maxf(m.speed, sp * 0.9)
		await wait(1)

func run():
	D = m.destruct32
	var area := 0.0
	for c in D.voronoi(Vector2(1.1, 0.9), 12, Vector2(0.3, 0)):
		for i in c.size():
			area += c[i].cross(c[(i + 1) % c.size()]) * 0.5
	check("pieces cover the whole panel", absf(area - 0.99) < 0.01, area)
	m.life.set_physics_process(false)
	await drive_any()
	for mat in ["glass", "wood", "brick", "concrete"]:
		var need: float = D.MATS[mat]["break"]
		var hit := 0
		var tries := 0
		# a parked car or a pole can stand in front of a structure: then take the next one
		for s in D.structures.filter(func(x): return x.mat == mat and x.sections.size() >= 4 and broken(x) == 0).slice(0, 4):
			tries += 1
			await ram(s, 2, need * 0.75)
			check(mat + " survives a slow car", broken(s) == 0, broken(s))
			await ram(s, 2, need + 2.0)
			hit = broken(s)
			if hit > 0:
				break
		check(mat + " breaks at speed", hit > 0, "%d sections, structure %d" % [hit, tries])
	await wait(260)
	var hanging: int = D.frags.filter(func(f): return f.life > 0 and f.n.position.y > 0.5 and f.v == Vector3.ZERO).size()
	check("no piece hangs in the air", hanging == 0, hanging)
	var b = D.structures.filter(func(x): return broken(x) == 0)[0]
	D.blast(b.center, 7.0)
	check("explosion breaks a structure", broken(b) > 0, broken(b))
	m.car = null
	m.player.global_position = Vector3(0, 0, 500)
	for s in D.structures:
		for c in s.sections:
			c.t = 0.0
	await wait(3)
	var left := 0
	for s in D.structures:
		left += broken(s)
	check("everything grows back", left == 0, left)
