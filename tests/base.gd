extends Node
# Shared part of all game tests. run.sh starts the real game with one test as an autoload.
# Every check prints PASS or FAIL; the runner also fails on script errors and on a missing END line.
var m: Node
var bad := 0

func check(what: String, ok: bool, info = ""):
	if not ok:
		bad += 1
	print("%s %s  %s" % ["PASS" if ok else "FAIL", what, str(info)])

func wait(n: int):
	for i in n:
		await get_tree().physics_frame

func until(cond: Callable, most: int) -> bool:
	for i in most:
		if cond.call():
			return true
		await get_tree().physics_frame
	return cond.call()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	# boot.gd shows its cover first and builds the city under it
	while get_tree().current_scene == null or not "menu41" in get_tree().current_scene or get_tree().root.has_node("Boot"):
		await get_tree().process_frame
	m = get_tree().current_scene
	if get_script().resource_path.ends_with("test_run.gd") and has_method("run_start"):
		await call("run_start")
	await until(func(): return not m.busy and not get_tree().paused, 1200)
	m.weather59.mode = "dry"      # no rain by chance: grip would change the results
	await wait(200)
	await run()
	print("END failed=%d" % bad)
	get_tree().quit(1 if bad > 0 else 0)

func run():
	pass

# the player gets into an ordinary car and the police stay out of it
func drive_any():
	for c in m.cars:
		if not c.has_meta("kind") and not c.has_meta("flipped") and c != m.missions.prize:
			await get_in(c)
			return

func get_in(v: Node3D):
	m.player.global_position = v.global_position + v.basis.x * 2.3
	await wait(2)
	m.toggle_car()
	await until(func():
		m.life.wanted = 0
		return m.car != null and not m.busy, 300)

# ---- Stage 45: fingers and vehicles ----
func finger(i: int, at: Vector2, down: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at
	e.pressed = down
	return e

func swipe(i: int, at: Vector2, by: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = at
	e.relative = by
	return e

func put(type: String, at: Vector3, yaw: float) -> CharacterBody3D:
	m.make_car(at, Color("c0392b"), yaw)
	m.skin(m.cars[-1], type)
	return m.cars[-1]

# behind the wheel at once, for what is not about getting in
func sit(v: CharacterBody3D, speed: float):
	m.car = v
	m.player.hide()
	m.speed = speed
	m.drive45.take(v)
	m.focus = v.position

func away(v: Node3D):
	m.held.clear()
	m.car = null
	m.cars.erase(v)
	v.queue_free()

func clear():
	for e in m.life.traffic.duplicate():
		e.b.queue_free()
	m.life.traffic.clear()
