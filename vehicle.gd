extends CharacterBody2D
class_name VehicleCar

@export var vehicle_name := "Street Sedan"
@export var max_speed := 430.0
@export var acceleration := 390.0
@export var braking := 520.0
@export var handling := 2.5
@export var body_color := Color("d85c48")
var speed := 0.0
var occupied := false
var durability := 100.0
var heading := 0.0

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	z_index = 8
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30, 52)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

func _physics_process(delta: float) -> void:
	if occupied:
		var throttle := Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
		var steering := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
		speed = move_toward(speed, throttle * max_speed, (acceleration if throttle >= 0 else braking) * delta)
		var steering_factor := clamp(abs(speed) / 100.0, 0.15, 1.0)
		rotation += steering * handling * steering_factor * delta * sign(speed if abs(speed) > 1.0 else 1.0)
		velocity = Vector2.UP.rotated(rotation) * speed
		move_and_slide()
		if get_slide_collision_count() > 0:
			speed *= 0.72
	else:
		speed = move_toward(speed, 0.0, 110.0 * delta)
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2(0, 4), 22, Color(0, 0, 0, 0.25))
	draw_rect(Rect2(-12, -24, 24, 48), body_color, true)
	draw_rect(Rect2(-9, -15, 18, 19), Color("9bc5cf"), true)
	draw_rect(Rect2(-9, 8, 18, 9), Color("33444e"), true)
	draw_rect(Rect2(-14, -16, 3, 10), Color("20272b"), true)
	draw_rect(Rect2(11, -16, 3, 10), Color("20272b"), true)
	draw_rect(Rect2(-14, 9, 3, 10), Color("20272b"), true)
	draw_rect(Rect2(11, 9, 3, 10), Color("20272b"), true)
	draw_rect(Rect2(-8, -24, 6, 3), Color("fff1bd"), true)
	draw_rect(Rect2(2, -24, 6, 3), Color("fff1bd"), true)
