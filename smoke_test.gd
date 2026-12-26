extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://scenes/main.tscn")
	assert(scene != null, "Main scene must load")
	var instance := scene.instantiate()
	assert(instance != null, "Main scene must instantiate")
	root.add_child(instance)
	await process_frame
	assert(instance.get_node_or_null("Player") != null, "World must spawn the player")
	assert(instance.vehicles.size() >= 5, "World must spawn at least five vehicles")
	assert(instance.pedestrians.size() >= 10, "World must spawn pedestrian NPCs")
	print("PVUL CITY Build 001 smoke test: scene, player, vehicles and pedestrians verified")
	quit()
