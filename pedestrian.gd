extends CharacterBody2D
class_name CityPedestrian

var direction := Vector2.RIGHT
var change_timer := 0.0
var walk_speed := 48.0
var shirt_color := Color("d2a35d")

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	var shape := CircleShape2D.new()
	shape.radius = 8
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	z_index = 6

func _physics_process(delta: float) -> void:
	change_timer -= delta
	if change_timer <= 0.0:
		direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		change_timer = randf_range(1.0, 3.5)
	velocity = direction * walk_speed
	move_and_slide()
	if get_slide_collision_count() > 0:
		direction = -direction
		change_timer = 0.4

func _draw() -> void:
	draw_circle(Vector2(0, 2), 9, Color(0, 0, 0, 0.2))
	draw_circle(Vector2.ZERO, 7, Color("d8ad88"))
	draw_rect(Rect2(-6, 2, 12, 10), shirt_color, true)
