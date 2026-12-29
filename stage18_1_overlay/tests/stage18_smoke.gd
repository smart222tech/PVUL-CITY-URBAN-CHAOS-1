extends SceneTree

func _initialize():
	call_deferred("_run")

func _run():
	var packed: PackedScene = load("res://main.tscn")
	assert(packed != null, "Main scene must load")
	var world: Node = packed.instantiate()
	root.add_child(world)
	await process_frame
	var life_node = world.get("life")
	assert(life_node != null, "Life manager must be initialized")
	var initial_count: int = life_node.traffic.size()
	assert(initial_count == 14, "Initial ambient traffic count must be 14")
	var destroyed_entry: Dictionary = life_node.traffic.pop_back()
	destroyed_entry.b.queue_free()
	life_node.schedule_traffic_respawn()
	assert(life_node.traffic_respawn_pending == 1, "Destroyed traffic must enter the respawn queue")
	life_node.traffic_respawn_timer = 0.0
	life_node.update_traffic_respawn(0.1)
	assert(life_node.traffic.size() == initial_count, "Destroyed traffic must be replaced")
	assert(life_node.traffic_respawn_pending == 0, "Respawn queue must drain after replacement")
	var fx_node = world.get("fx")
	assert(fx_node != null, "FX manager must be initialized")
	assert(fx_node.siren is AudioStreamPlayer3D, "Police siren must use 3D audio")
	assert(fx_node.siren.stream != null, "Police siren stream must exist")
	print("PVUL CITY Stage 18.1 smoke test: scene, traffic respawn and 3D siren verified")
	world.queue_free()
	quit()
