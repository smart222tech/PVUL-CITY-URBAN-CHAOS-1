extends Node2D

const PlayerScript = preload("res://player.gd")
const VehicleScript = preload("res://vehicle.gd")
const PedestrianScript = preload("res://pedestrian.gd")
const TrafficScript = preload("res://traffic.gd")

var player: PlayerCharacter
var vehicles: Array[VehicleCar] = []
var pedestrians: Array[CityPedestrian] = []
var buildings: Array[Rect2] = []
var phone_position := Vector2(640, 140)
var package_position := Vector2(2080, 1540)
var mission_active := false
var mission_complete := false
var mission_progress := 0
var wanted := 0
var police_timer := 0.0
var police_car: VehicleCar
var hud_label: Label
var mission_label: Label
var toast_label: Label
var paused := false
var touch_layer: CanvasLayer

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("25343a"))
	_build_city()
	_spawn_world()
	_spawn_traffic()
	_build_hud()
	_update_hud()

func _build_city() -> void:
	# Four-by-four urban grid: broad avenues, sidewalks and solid building footprints.
	for ix in range(5):
		var x := 160.0 + ix * 640.0
		_add_wall(Rect2(x - 90, 0, 180, 2400), false)
	for iy in range(5):
		var y := 140.0 + iy * 560.0
		_add_wall(Rect2(0, y - 90, 3200, 180), false)
	for ix in range(4):
		for iy in range(4):
			var bx := 250.0 + ix * 640.0
			var by := 230.0 + iy * 560.0
			var w := 360.0 if (ix + iy) % 2 == 0 else 420.0
			var h := 250.0 if (ix + iy) % 2 == 0 else 300.0
			var rect := Rect2(bx, by, w, h)
			buildings.append(rect)
			var body := StaticBody2D.new()
			body.position = rect.position + rect.size / 2.0
			body.collision_layer = 1
			body.collision_mask = 1
			var shape := RectangleShape2D.new()
			shape.size = rect.size
			var col := CollisionShape2D.new()
			col.shape = shape
			body.add_child(col)
			add_child(body)
			body.z_index = 2
			# Building art is drawn by the world for consistent block styling.
	# Boundary walls keep the player in the playable city.
	_add_boundary(Vector2(1600, -30), Vector2(3200, 60))
	_add_boundary(Vector2(1600, 2430), Vector2(3200, 60))
	_add_boundary(Vector2(-30, 1200), Vector2(60, 2400))
	_add_boundary(Vector2(3230, 1200), Vector2(60, 2400))

func _add_wall(rect: Rect2, _unused: bool) -> void:
	# Road geometry is visual only; roads remain traversable.
	pass

func _add_boundary(pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var shape := RectangleShape2D.new()
	shape.size = size
	var col := CollisionShape2D.new()
	col.shape = shape
	body.add_child(col)
	add_child(body)

func _spawn_world() -> void:
	player = PlayerScript.new()
	player.name = "Player"
	player.global_position = Vector2(360, 140)
	add_child(player)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.zoom = Vector2(0.9, 0.9)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 3200
	camera.limit_bottom = 2400
	player.add_child(camera)
	camera.make_current()
	var car_specs := [
		[Vector2(470, 140), Color("d85c48"), 470.0, "Comet Sport"],
		[Vector2(760, 700), Color("e2b64c"), 360.0, "Metro Sedan"],
		[Vector2(1110, 140), Color("4d91b8"), 330.0, "Harbor Van"],
		[Vector2(1370, 700), Color("5d9c68"), 390.0, "Ranger Coupe"],
		[Vector2(1900, 140), Color("a17ac4"), 430.0, "Nightline GT"],
		[Vector2(2500, 1260), Color("c4cbd0"), 350.0, "Utility Wagon"],
		[Vector2(800, 1820), Color("d3a05b"), 380.0, "Taxi"],
		[Vector2(2100, 1820), Color("6e9aab"), 410.0, "Street Racer"],
		[Vector2(2780, 700), Color("bd665f"), 340.0, "Delivery Van"],
		[Vector2(1450, 2380), Color("8eaa6b"), 370.0, "City Compact"]
	]
	for spec in car_specs:
		var car: VehicleCar = VehicleScript.new()
		car.global_position = spec[0]
		car.body_color = spec[1]
		car.max_speed = spec[2]
		car.vehicle_name = spec[3]
		add_child(car)
		vehicles.append(car)
	for i in range(26):
		var npc: CityPedestrian = PedestrianScript.new()
		var lane_x := [160.0, 800.0, 1440.0, 2080.0, 2720.0][i % 5]
		var lane_y := [140.0, 700.0, 1260.0, 1820.0][int(i / 5) % 4]
		npc.global_position = Vector2(lane_x + randf_range(-48, 48), lane_y + randf_range(-48, 48))
		npc.shirt_color = [Color("d2a35d"), Color("6b9f9a"), Color("a76f83"), Color("8799b4")][i % 4]
		add_child(npc)
		pedestrians.append(npc)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(290, 104)
	layer.add_child(panel)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 19)
	panel.add_child(hud_label)
	mission_label = Label.new()
	mission_label.position = Vector2(330, 22)
	mission_label.add_theme_font_size_override("font_size", 20)
	mission_label.add_theme_color_override("font_color", Color("ffe5a0"))
	layer.add_child(mission_label)
	toast_label = Label.new()
	toast_label.position = Vector2(0, 130)
	toast_label.size = Vector2(1280, 45)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 23)
	toast_label.add_theme_color_override("font_color", Color("ffffff"))
	layer.add_child(toast_label)
	var pause_button := _make_button(layer, "Ⅱ", Vector2(1190, 18), Vector2(70, 58))
	pause_button.pressed.connect(_toggle_pause)
	# On-screen directional pad and action buttons. Keyboard remains available for desktop testing.
	_make_hold_button(layer, "▲", Vector2(90, 535), Vector2(68, 58), "move_up")
	_make_hold_button(layer, "▼", Vector2(90, 650), Vector2(68, 58), "move_down")
	_make_hold_button(layer, "◀", Vector2(18, 592), Vector2(68, 58), "move_left")
	_make_hold_button(layer, "▶", Vector2(162, 592), Vector2(68, 58), "move_right")
	_make_hold_button(layer, "GAS", Vector2(1090, 570), Vector2(85, 72), "accelerate")
	_make_hold_button(layer, "BRAKE", Vector2(1180, 650), Vector2(85, 58), "brake")
	_make_hold_button(layer, "◀ TURN", Vector2(990, 650), Vector2(85, 58), "steer_left")
	_make_hold_button(layer, "TURN ▶", Vector2(1080, 650), Vector2(85, 58), "steer_right")
	var action_button := _make_button(layer, "ENTER / ACTION", Vector2(1010, 520), Vector2(250, 44))
	action_button.pressed.connect(_interact)
	var hint := Label.new()
	hint.text = "WASD / ARROWS: MOVE & DRIVE     E: ENTER / ANSWER PHONE     ESC: PAUSE"
	hint.position = Vector2(330, 680)
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color("c4d0d2"))
	layer.add_child(hint)
	touch_layer = layer

func _make_button(parent: Node, caption: String, pos: Vector2, size: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = size
	button.add_theme_font_size_override("font_size", 17)
	button.modulate = Color(1, 1, 1, 0.88)
	parent.add_child(button)
	return button

func _make_hold_button(parent: Node, caption: String, pos: Vector2, size: Vector2, action: String) -> void:
	var button := _make_button(parent, caption, pos, size)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))

func _toggle_pause() -> void:
	paused = not paused
	get_tree().paused = paused
	toast_label.text = "PAUSED" if paused else ""

func _process(delta: float) -> void:
	if paused:
		return
	if toast_label.text != "":
		toast_label.modulate.a = maxf(0.0, toast_label.modulate.a - delta * 0.35)
		if toast_label.modulate.a <= 0.02:
			toast_label.text = ""
			toast_label.modulate.a = 1.0
	if mission_active and player.global_position.distance_to(package_position) < 55.0:
		mission_active = false
		mission_complete = true
		mission_progress = 1
		queue_redraw()
		player.money += 1500
		_show_toast("PACKAGE DELIVERED — $1,500 EARNED")
	if wanted > 0:
		police_timer += delta
		if police_timer > 0.5 and is_instance_valid(police_car):
			police_timer = 0.0
			var target := player.global_position if player.current_vehicle == null else player.current_vehicle.global_position
			var to_player := (target - police_car.global_position).normalized()
			police_car.rotation = lerp_angle(police_car.rotation, to_player.angle() + PI / 2.0, 0.12)
			police_car.global_position += to_player * 36.0
	_update_hud()

func _interact() -> void:
	if player.current_vehicle != null:
		var car := player.current_vehicle
		car.occupied = false
		player.exit_vehicle(car.global_position + Vector2(38, 0).rotated(car.rotation))
		_show_toast("ON FOOT — " + car.vehicle_name)
		return
	var nearest: VehicleCar = null
	var nearest_distance := 78.0
	for car in vehicles:
		if not is_instance_valid(car) or car.occupied:
			continue
		var distance := player.global_position.distance_to(car.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = car
	if nearest != null:
		nearest.occupied = true
		player.enter_vehicle(nearest)
		_show_toast("ENTERED " + nearest.vehicle_name.to_upper())
		return
	if player.global_position.distance_to(phone_position) < 100.0:
		if not mission_active and not mission_complete:
			mission_active = true
			mission_progress = 0
			queue_redraw()
			_show_toast("MISSION ACCEPTED: STREET ERRAND")
		elif mission_active:
			_show_toast("MISSION: COLLECT THE GOLDEN PACKAGE")
		else:
			_show_toast("MISSION COMPLETED — COME BACK SOON")
		return
	_show_toast("NOTHING TO INTERACT WITH")

func _show_toast(message: String) -> void:
	toast_label.text = message
	toast_label.modulate.a = 1.0

func _update_hud() -> void:
	if not is_instance_valid(hud_label):
		return
	var vehicle_text := "ON FOOT" if player.current_vehicle == null else player.current_vehicle.vehicle_name.to_upper()
	hud_label.text = "PVUL CITY  |  BUILD 001\n$ %s     HEALTH %d     ARMOR %d\n%s     WANTED %s" % [str(player.money), player.health, player.armor, vehicle_text, "★".repeat(wanted)]
	if mission_active:
		mission_label.text = "MISSION: Find the GOLD PACKAGE  •  %d / 1" % mission_progress
	elif mission_complete:
		mission_label.text = "MISSION COMPLETE — REWARD $1,500"
	else:
		mission_label.text = "PHONE BOOTH: Downtown — press E / ACTION"

func _draw() -> void:
	# Asphalt grid and sidewalks.
	draw_rect(Rect2(0, 0, 3200, 2400), Color("26343a"), true)
	for x in range(160, 3201, 640):
		draw_rect(Rect2(x - 90, 0, 180, 2400), Color("485156"), true)
		draw_rect(Rect2(x - 100, 0, 10, 2400), Color("b2a98d"), true)
		draw_rect(Rect2(x + 90, 0, 10, 2400), Color("b2a98d"), true)
		for y in range(0, 2400, 90):
			draw_rect(Rect2(x - 3, y, 6, 42), Color("d4c99c"), true)
	for y in range(140, 2401, 560):
		draw_rect(Rect2(0, y - 90, 3200, 180), Color("485156"), true)
		draw_rect(Rect2(0, y - 100, 3200, 10), Color("b2a98d"), true)
		draw_rect(Rect2(0, y + 90, 3200, 10), Color("b2a98d"), true)
		for x in range(0, 3200, 90):
			draw_rect(Rect2(x, y - 3, 42, 6), Color("d4c99c"), true)
	# Buildings, roof blocks, entrances and rooftop details.
	for i in range(buildings.size()):
		var r := buildings[i]
		var base := [Color("66716d"), Color("77736a"), Color("586a70"), Color("777b72")][i % 4]
		draw_rect(Rect2(r.position + Vector2(9, 12), r.size), Color(0, 0, 0, 0.28), true)
		draw_rect(r, base, true)
		draw_rect(Rect2(r.position + Vector2(12, 12), r.size - Vector2(24, 24)), base.lightened(0.12), false, 4.0)
		for wx in range(int(r.position.x + 28), int(r.end.x - 20), 54):
			for wy in range(int(r.position.y + 30), int(r.end.y - 20), 48):
				draw_rect(Rect2(wx, wy, 24, 16), Color("a9b9b1"), true)
		draw_rect(Rect2(r.position.x + 18, r.position.y + 18, 42, 10), Color("354348"), true)
	# Payphone marker.
	draw_circle(phone_position, 24, Color("f0c44f", 0.18))
	draw_rect(Rect2(phone_position + Vector2(-9, -18), Vector2(18, 36)), Color("d7a93e"), true)
	draw_rect(Rect2(phone_position + Vector2(-6, -13), Vector2(12, 12)), Color("273b42"), true)
	draw_circle(phone_position + Vector2(0, -24), 5, Color("ffe18b"))
	# Mission package target.
	if mission_active:
		draw_circle(package_position, 30, Color("e9bb48", 0.2))
		draw_rect(Rect2(1868, 1448, 24, 24), Color("e9bb48"), true)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_interact()
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()
	if event is InputEventMouseButton and event.pressed:
		# Desktop quick interaction: clicking the mission package completes the first objective.
		var world_mouse := get_global_mouse_position()
		if mission_active and world_mouse.distance_to(package_position) < 60.0:
			_show_toast("COLLECT THE PACKAGE BY DRIVING OR WALKING TO IT")


func _spawn_traffic() -> void:
	# Clockwise routes follow the right-hand side of the road grid.
	var colors := [Color("c79a5b"), Color("6998ac"), Color("a87986"), Color("8ba66a"), Color("b4bfc1"), Color("b96d58")]
	for ix in range(3):
		for iy in range(3):
			var x := 160.0 + ix * 640.0
			var y := 140.0 + iy * 560.0
			var points: Array[Vector2] = [
				Vector2(x + 35, y + 35),
				Vector2(x + 605, y + 35),
				Vector2(x + 605, y + 525),
				Vector2(x + 35, y + 525)
			]
			var car = TrafficScript.new()
			car.phase = float((ix + iy) % 3) * 0.2
			add_child(car)
			car.z_index = 7
			car.configure(points, colors[(ix * 3 + iy) % colors.size()], 95.0 + (ix + iy) * 12.0, player)
