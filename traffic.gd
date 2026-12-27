extends Node2D
# Ambient traffic follows rectangular routes along the existing road grid.
var route: Array[Vector2] = []
var next_point := 1
var speed := 115.0
var tint := Color("709eae")
var wait_time := 0.0
var heading := 0.0
var player: Node2D
var phase := 0.0

func configure(points: Array[Vector2], color: Color, pace: float, target: Node2D) -> void:
	route = points
	tint = color
	speed = pace
	player = target
	global_position = route[0]
	heading = (route[1] - route[0]).angle() + PI / 2.0

func _physics_process(delta: float) -> void:
	if route.size() < 2:
		return
	if wait_time > 0.0:
		wait_time -= delta
		return
	var destination := route[next_point]
	var direction := (destination - global_position).normalized()
	# Slow down near the player instead of driving through them.
	if is_instance_valid(player) and global_position.distance_to(player.global_position) < 70.0:
		return
	var distance := global_position.distance_to(destination)
	if distance <= speed * delta:
		global_position = destination
		next_point = (next_point + 1) % route.size()
		wait_time = 0.35 + phase
		heading = (route[next_point] - global_position).angle() + PI / 2.0
	else:
		global_position += direction * speed * delta
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, heading, Vector2.ONE)
	draw_rect(Rect2(-13, -23, 26, 49), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(-12, -24, 24, 48), tint)
	draw_rect(Rect2(-9, -15, 18, 12), Color("a6c4ce"))
	draw_rect(Rect2(-9, 8, 18, 9), Color("344751"))
	draw_rect(Rect2(-9, -23, 6, 3), Color("fff0b0"))
	draw_rect(Rect2(3, -23, 6, 3), Color("fff0b0"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
