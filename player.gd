extends CharacterBody2D
class_name PlayerCharacter

@export var walk_speed := 230.0
@export var acceleration := 1500.0
var current_vehicle: VehicleCar = null
var health := 100
var money := 2500
var armor := 25
var facing := Vector2.DOWN
var player_collision: CollisionShape2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	z_index = 10
	var shape := CircleShape2D.new()
	shape.radius = 11
	player_collision = CollisionShape2D.new()
	player_collision.shape = shape
	add_child(player_collision)

func _physics_process(delta: float) -> void:
	if current_vehicle != null:
		global_position = current_vehicle.global_position
		return
	var direction := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	).normalized()
	if direction.length() > 0.1:
		facing = direction
	velocity = velocity.move_toward(direction * walk_speed, acceleration * delta)
	if direction == Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta * 1.4)
	move_and_slide()
	queue_redraw()

func enter_vehicle(car: VehicleCar) -> void:
	current_vehicle = car
	player_collision.set_deferred("disabled", true)
	visible = false
	velocity = Vector2.ZERO

func exit_vehicle(exit_position: Vector2) -> void:
	current_vehicle = null
	global_position = exit_position
	player_collision.set_deferred("disabled", false)
	visible = true

func _draw() -> void:
	if not visible:
		return
	draw_circle(Vector2(0, 3), 12, Color(0, 0, 0, 0.28))
	draw_circle(Vector2.ZERO, 10, Color("e8b17c"))
	draw_circle(Vector2(0, -3), 7, Color("f4c89d"))
	draw_rect(Rect2(-8, 2, 16, 13), Color("28a9a0"), true)
	draw_circle(Vector2(0, -5), 2, Color("263746"))
