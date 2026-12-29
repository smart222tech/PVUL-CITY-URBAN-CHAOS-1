extends Node

var m: Node3D
var time := 0.0
var traffic := []
var peds := []
var rng := RandomNumberGenerator.new()
var props := []
var wanted := 0
var heat := 0
var cops := []
var calm := 0.0
var caught := 0.0
var cooldown := 0.0
var traffic_respawn_pending := 0
var traffic_respawn_timer := 0.0
var cop_respawn_timer := 0.0
const TARGET_TRAFFIC := 14
var hud: Label
const NS := Color(0.01, 0.9, 0.01)
const EW := Color(0.9, 0.01, 0.01)

func _ready():
	m = get_parent()
	rng.seed = 11
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Label.new()
	hud.position = Vector2(290, 30)
	hud.add_theme_font_size_override("font_size", 40)
	hud.add_theme_color_override("font_color", Color("ff5040"))
	ui.add_child(hud)
	for i in range(-2, 3):
		for j in range(-2, 3):
			var c := Vector3(i * 30, 0, j * 30)
			for k in [-2.5, 0.0, 2.5]:
				for s in [-5.0, 5.0]:
					m.box(m, c + Vector3(k, 0.02, s), Vector3(1, 0.02, 1.8), Color("cfcfcf"))
					m.box(m, c + Vector3(s, 0.02, k), Vector3(1.8, 0.02, 1), Color("cfcfcf"))
			for p in [[Vector3(4.3, 0, 4.3), NS], [Vector3(-4.3, 0, -4.3), EW]]:
				var pole := prop(c + p[0])
				m.box(pole, Vector3(0, 1.5, 0), Vector3(0.15, 3, 0.15), Color("222222"))
				m.box(pole, Vector3(0, 3.2, 0), Vector3(0.5, 0.5, 0.5), p[1])
	for x in range(-3, 3):
		for z in range(-3, 3):
			var c := Vector3(x * 30 + 15, 0, z * 30 + 15)
			for o in [Vector3(-8, 0, 10.6), Vector3(8, 0, 10.6)]:
				var tree := prop(c + o)
				m.box(tree, Vector3(0, 0.7, 0), Vector3(0.3, 1.4, 0.3), Color("5a3b22"))
				m.box(tree, Vector3(0, 1.9, 0), Vector3(1.4, 1.3, 1.4), Color("2f7d3a"))
	var dirs := [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]
	var paint := ["d8d8d8", "e67e22", "16a085", "34495e", "f1c40f"]
	for i in 14:
		var d: Vector3 = dirs[i % 4]
		var road := float((i % 5 - 2) * 30)
		var along := float(rng.randi_range(-2, 1) * 30 + 15)
		var pos := d.abs() * along + Vector3(d.abs().z, 0, d.abs().x) * road + d.cross(Vector3.UP) * 1.8
		m.make_car(pos, Color(paint[i % 5]), atan2(-d.x, -d.z))
		var body: CharacterBody3D = m.cars.pop_back()
		var node := pos - d.cross(Vector3.UP) * 1.8
		var next := snappedf(node.dot(d) + 15.0, 30.0)
		node += d * (next - node.dot(d))
		if i % 7 == 0:
			for child in body.get_children():
				if not child is CollisionShape3D:
					child.queue_free()
			var tint := Color("f2b01e") if i == 0 else Color("3366aa")
			m.box(body, Vector3(0, 1.4, 0.4 if i else 0.0), Vector3(2.1, 2, 4.2 if i else 5.6), tint if i == 0 else Color("dddddd"))
			m.box(body, Vector3(0, 1.1, -2.4), Vector3(2.1, 1.5, 1.2), tint)
			for z in [-2.0, 2.0]:
				m.box(body, Vector3(0, 0.4, z), Vector3(2.3, 0.8, 0.8), Color("111111"))
		if i % 7 == 0:
			body.set_meta("type", "bus" if i == 0 else "truck")
			m.resize(body, 6.4 if i == 0 else 5.4, 2.2)
			m.skin(body, "bus" if i == 0 else "truck")
		traffic.append({"b": body, "d": d, "n": node, "t": d, "stuck": 0.0})
	for i in 40:
		var p := Node3D.new()
		m.add_child(p)
		var person_scale := rng.randf_range(0.88, 1.08)
		var hair := Color.from_hsv(rng.randf(), 0.48, 0.38)
		var model: Node3D = m.create_humanoid(p, Color(paint[i % 5]), hair, person_scale)
		var block := Vector3(rng.randi_range(-2, 1) * 30 + 15, 0, rng.randi_range(-2, 1) * 30 + 15)
		var corner := Vector3(9.6 if i % 2 else -9.6, 0, 9.6 if i % 4 < 2 else -9.6)
		p.position = block + corner
		peds.append({"p": p, "model": model, "phase": rng.randf_range(0.0, TAU), "b": block, "c": corner, "cross": Vector3.ZERO, "v": rng.randf_range(1.5, 2.8)})

func crime():
	calm = 0.0
	if cooldown <= 0:
		cooldown = 0.4
		heat += 1
		if heat >= 4:
			heat = 0
			wanted = min(wanted + 1, 3)

func spawn_cop():
	var t: Vector3 = m.car.position if m.car else m.player.position
	var road := clampf(snappedf(t.z, 30.0), -60, 60)
	var d := Vector3.RIGHT if t.x > 0 else Vector3.LEFT
	var pos := Vector3(-60 if t.x > 0 else 60, 0, road) + d.cross(Vector3.UP) * 1.8
	m.make_car(pos, Color.WHITE, atan2(-d.x, -d.z))
	var b: CharacterBody3D = m.cars.pop_back()
	m.skin(b, "police")
	for other in m.cars:
		b.add_collision_exception_with(other)
		other.add_collision_exception_with(b)
	cops.append({"b": b, "d": d, "t": d, "n": Vector3(pos.x, 0, road) + d * 30, "stuck": 8.0, "direct": false})

func schedule_traffic_respawn():
	var missing := TARGET_TRAFFIC - traffic.size() - traffic_respawn_pending
	if missing > 0:
		traffic_respawn_pending += 1
		traffic_respawn_timer = maxf(traffic_respawn_timer, 1.5)

func spawn_traffic_replacement() -> bool:
	var dirs := [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]
	var paint := [Color("d8d8d8"), Color("e67e22"), Color("16a085"), Color("34495e"), Color("f1c40f")]
	var target: Vector3 = m.car.position if m.car else m.player.position
	for attempt in 16:
		var d: Vector3 = dirs[rng.randi_range(0, dirs.size() - 1)]
		var road := float(rng.randi_range(-2, 2) * 30)
		var pos := Vector3.ZERO
		if absf(d.x) > 0.5:
			pos = Vector3(-84.0 if d.x > 0 else 84.0, 0, road)
		else:
			pos = Vector3(road, 0, 84.0 if d.z < 0 else -84.0)
		pos += d.cross(Vector3.UP) * 1.8
		if pos.distance_to(target) < 38.0:
			continue
		m.make_car(pos, paint[rng.randi_range(0, paint.size() - 1)], atan2(-d.x, -d.z))
		var b: CharacterBody3D = m.cars.pop_back()
		var node := pos - d.cross(Vector3.UP) * 1.8
		var next := snappedf(node.dot(d) + 15.0, 30.0)
		node += d * (next - node.dot(d))
		traffic.append({"b": b, "d": d, "n": node, "t": d, "stuck": 0.0})
		return true
	return false

func update_traffic_respawn(delta: float):
	if traffic_respawn_pending <= 0:
		return
	if traffic.size() >= TARGET_TRAFFIC:
		traffic_respawn_pending = 0
		return
	traffic_respawn_timer -= delta
	if traffic_respawn_timer > 0:
		return
	if spawn_traffic_replacement():
		traffic_respawn_pending -= 1
		traffic_respawn_timer = 1.5
	else:
		traffic_respawn_timer = 2.0

func police(delta: float):
	cooldown -= delta
	calm += delta
	cop_respawn_timer = maxf(0.0, cop_respawn_timer - delta)
	if cops.size() < wanted and cop_respawn_timer <= 0.0:
		spawn_cop()
		cop_respawn_timer = 3.0
	while cops.size() > wanted:
		var removed: Dictionary = cops.pop_back()
		if is_instance_valid(removed.b):
			removed.b.queue_free()
	var t: Vector3 = m.car.position if m.car else m.player.position
	var near := false
	for c in cops:
		var b: CharacterBody3D = c.b
		var to: Vector3 = t - b.position
		if to.length() < 30:
			calm = 0.0
		if to.length() < 6.5:
			near = true
		if to.length() < 16:
			c.direct = true
			c.stun = c.get("stun", 0.0) - delta
			if to.length() > 5.5 and c.stun <= 0:
				b.velocity = to.normalized() * 13.0
				b.move_and_slide()
				b.position.y = 0
			b.rotation.y = atan2(-to.x, -to.z)
		else:
			if c.direct:
				c.direct = false
				var n := Vector3(snappedf(b.position.x, 30.0), 0, snappedf(b.position.z, 30.0)).clamp(Vector3(-60, 0, -60), Vector3(60, 0, 60))
				c.d = Vector3.RIGHT if t.x > n.x else Vector3.LEFT
				c.t = c.d
				c.n = n
				c.erase("chosen")
				b.position = n
			drive(c, delta)
	caught = caught + delta if near and (not m.car or abs(m.speed) < 3) else 0.0
	if caught > 2.0:
		wanted = 0
		caught = 0.0
		if m.car:
			m.speed = 0.0
			m.player.position = m.car.position + Vector3(2, 0, 0)
			m.player.position.y = 0
			m.extra.rider(m.car, false)
			m.car = null
		m.player.show()
		m.player.collision_layer = 1
		m.hud.end("busted", m.hud.STATION)
	if wanted > 0 and calm > 12.0:
		wanted -= 1
		calm = 0.0
	hud.text = "%s: %d/3" % [m.ui.t("wanted"), wanted] if wanted > 0 else ""
	if m.car and abs(m.speed) > 8:
		for o in traffic + cops:
			if o.b.position.distance_to(m.car.position) < 3.0:
				crime()

	if m.car and abs(m.speed) > 2 and m.car.position.y < 1.0:
		var half: float = 4.2 if m.car.get_meta("type", "") in ["bus", "truck"] else 3.0
		for w in peds:
			var rel: Vector3 = m.car.to_local(w.p.global_position)
			if w.get("down", 0.0) <= 0 and abs(rel.x) < 1.7 and abs(rel.z) < half:
				crime()
				var dir: Vector3 = w.p.position - m.car.position
				dir.y = 0
				m.money.knock(w, (dir.normalized() - m.car.basis.z * signf(m.speed)).normalized(), 3.0 + abs(m.speed) * 0.35)
	hit_props()

func hit_props():
	if not m.car or abs(m.speed) < 4 or m.car.position.y > 1.0:
		return
	for prop in props.duplicate():
		if prop.position.distance_to(m.car.position) < 2.4:
			props.erase(prop)
			var away: Vector3 = prop.position - m.car.position
			var axis := Vector3.UP.cross(away).normalized()
			if axis.length() > 0.5:
				prop.create_tween().tween_property(prop, "quaternion", Quaternion(axis, 1.5), 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			m.speed *= 0.8
			m.fx.impact.position = prop.position
			m.fx.impact.play()

func prop(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	m.add_child(n)
	props.append(n)
	return n

func green(d: Vector3) -> bool:
	var t := fmod(time, 14.0)
	return t < 5.5 if abs(d.z) > 0.5 else (t > 7.0 and t < 12.5)

func _physics_process(delta):
	time += delta
	update_traffic_respawn(delta)
	m.mat(NS).albedo_color = Color.GREEN if green(Vector3.FORWARD) else Color.RED
	m.mat(EW).albedo_color = Color.GREEN if green(Vector3.RIGHT) else Color.RED
	var night := (1.0 - cos(time * TAU / 180.0)) / 2.0
	m.sun.light_energy = lerp(1.0, 0.15, night)
	m.env.environment.ambient_light_energy = lerp(0.6, 0.3, night)
	for c in traffic:
		drive(c, delta)
	for w in peds:
		walk(w, delta)
	police(delta)

func drive(c: Dictionary, delta: float):
	var b: CharacterBody3D = c.b
	if b.has_meta("push"):
		return
	var d: Vector3 = c.d
	var right := d.cross(Vector3.UP)
	if c.get("back", 0.0) > 0:
		c.back -= delta
		c.jam = 0.0
		b.move_and_collide(-d * 4.0 * delta)
		return
	var rest: float = (c.n - b.position).dot(d)
	var blocked := false
	var others: Array = m.cars.duplicate()
	if m.player.visible:
		others.append(m.player)
	if c.stuck < 7.0:
		for o in traffic:
			others.append(o.b)
	for o in others:
		var rel: Vector3 = o.position - b.position
		if o != b and rel.dot(d) > 0 and rel.dot(d) < 6.0 and abs(rel.dot(right)) < 1.8:
			blocked = true
	var red := not c.has("direct") and rest < 7.5 and rest > 6.5 and not green(d)
	c.stuck = c.stuck + delta if blocked else (0.0 if c.stuck < 7.0 or c.stuck > 9.0 else c.stuck + delta)
	if not blocked and not red:
		var hit_something := b.move_and_collide(d * (14.0 if c.has("direct") else 9.0) * delta)
		c.jam = c.get("jam", 0.0) + delta if hit_something else 0.0
		if c.jam > 2.5:
			c.back = 0.8
		var side: float = (c.n + right * 1.8 - b.position).dot(right)
		b.move_and_collide(right * clamp(side, -6.0 * delta, 6.0 * delta))
		b.position.y = 0
		b.rotation.y = lerp_angle(b.rotation.y, atan2(-d.x, -d.z), 8.0 * delta)
	if c.t == d and rest < 6.0 and not c.has("chosen"):
		var options := []
		for t in [d, right, -right]:
			var goal: Vector3 = c.n + t * 30.0
			if abs(goal.x) <= 60 and abs(goal.z) <= 60:
				options.append(t)
		c.t = options[rng.randi() % options.size()]
		if c.has("direct"):
			var goal_pos: Vector3 = m.car.position if m.car else m.player.position
			for t in options:
				if (c.n + t * 30.0).distance_to(goal_pos) < (c.n + c.t * 30.0).distance_to(goal_pos):
					c.t = t
		c.chosen = true
	var limit := 1.8 if c.t == right else (-1.8 if c.t == -right else 0.0)
	if c.has("chosen") and rest <= limit:
		c.d = c.t
		c.n += c.t * 30.0
		c.erase("chosen")

func walk(w: Dictionary, delta: float):
	var p: Node3D = w.p
	if w.get("down", 0.0) > 0:
		m.animate_humanoid(w.model, time * 5.0 + w.phase, 0.0)
		w.down -= delta
		if w.down <= 0:
			p.rotation.x = 0
			p.position = w.b + w.c
		return
	if w.get("panic", 0.0) > 0:
		w.panic -= delta
	if m.car and abs(m.speed) > 4 and p.position.distance_to(m.car.position) < 7.0:
		var away: Vector3 = (p.position - m.car.position).normalized()
		p.position += away * 7.0 * delta
		m.animate_humanoid(w.model, time * 9.0 + w.phase, 1.0)
		return
	var goal: Vector3 = w.b + w.c
	var step := goal - p.position
	if w.cross != Vector3.ZERO and step.length() > 10.0 and not green(w.cross):
		return
	if step.length() < 0.2:
		w.cross = Vector3.ZERO
		var axis := Vector3(1, 0, 0) if rng.randf() < 0.5 else Vector3(0, 0, 1)
		var next: Vector3 = w.b + axis * w.c.sign() * 30.0
		if rng.randf() < 0.3 and abs(next.x) < 60 and abs(next.z) < 60:
			w.b = next
			w.c -= axis * w.c * 2.0
			w.cross = axis
		else:
			w.c -= axis * w.c * 2.0
		return
	p.position += step.normalized() * w.v * (3.0 if w.get("panic", 0.0) > 0 else 1.0) * delta
	p.rotation.y = atan2(-step.x, -step.z)
	m.animate_humanoid(w.model, time * 6.0 + w.phase, 1.0)
