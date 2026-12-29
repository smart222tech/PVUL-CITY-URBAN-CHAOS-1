extends SceneTree

func _initialize():
	call_deferred("_run")

func _run():
	var required_assets := [
		"res://assets/vehicles/references/vehicle-fleet-reference-sheet.jpg",
		"res://assets/vehicles/references/vehicle-fleet-animation-reference.gif",
		"res://assets/characters/animation-references/people-and-animals-animation-sheet.jpg",
		"res://assets/characters/references/people-and-animals-turnaround-sheet.jpg",
		"res://assets/world/buildings/references/city-service-buildings-sheet.jpg",
		"res://assets/characters/references/character-roles-sheet.jpg",
		"res://assets/characters/references/taxi-driver-turnaround-sheet.jpg",
		"res://assets/characters/references/pvul-character-roles-sheet.jpg"
	]
	for asset_path in required_assets:
		assert(FileAccess.file_exists(asset_path), "Missing Stage 18 reference asset: " + asset_path)
		var asset_file := FileAccess.open(asset_path, FileAccess.READ)
		assert(asset_file != null and asset_file.get_length() > 0, "Empty Stage 18 reference asset: " + asset_path)
		asset_file = null
	print("PVUL CITY Stage 18 asset check: " + str(required_assets.size()) + " source assets present and non-empty")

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
	await process_frame
	life_node.schedule_traffic_respawn()
	assert(life_node.traffic_respawn_pending == 1, "Destroyed traffic must enter the respawn queue")
	life_node.traffic_respawn_timer = 0.0
	life_node.update_traffic_respawn(0.1)
	assert(life_node.traffic.size() == initial_count, "Destroyed traffic must be replaced")
	assert(life_node.traffic_respawn_pending == 0, "Respawn queue must drain after replacement")

	var invalid_meshes: Array[String] = []
	var mesh_count := 0
	for node in world.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		mesh_count += 1
		if mesh_node.mesh == null:
			invalid_meshes.append(str(mesh_node.get_path()) + " [null mesh]")
		elif mesh_node.mesh.get_surface_count() == 0:
			invalid_meshes.append(str(mesh_node.get_path()) + " [" + mesh_node.mesh.get_class() + " has zero surfaces]")
	for node in world.find_children("*", "CPUParticles3D", true, false):
		var particles := node as CPUParticles3D
		if particles.mesh == null:
			invalid_meshes.append(str(particles.get_path()) + " [null particle mesh]")
		elif particles.mesh.get_surface_count() == 0:
			invalid_meshes.append(str(particles.get_path()) + " [particle mesh has zero surfaces]")
	assert(invalid_meshes.is_empty(), "Invalid 3D meshes found: " + str(invalid_meshes))
	print("PVUL CITY Stage 18.1 mesh scan: " + str(mesh_count) + " MeshInstance3D nodes checked")

	var fx_node = world.get("fx")
	assert(fx_node != null, "FX manager must be initialized")
	assert(fx_node.siren is AudioStreamPlayer3D, "Police siren must use 3D audio")
	assert(fx_node.siren.stream != null, "Police siren stream must exist")

	# Exercise the world for 90 frames before performing an orderly audio/resource shutdown.
	for frame in 90:
		await process_frame
	assert(life_node.traffic.size() == initial_count, "Ambient traffic population must remain stable during runtime")

	# Stop every audio player in the SceneTree, including autoloaded music managers.
	for node in root.find_children("*", "AudioStreamPlayer", true, false):
		var player := node as AudioStreamPlayer
		player.stop()
		player.stream = null
	for node in root.find_children("*", "AudioStreamPlayer2D", true, false):
		var player_2d := node as AudioStreamPlayer2D
		player_2d.stop()
		player_2d.stream = null
	for node in root.find_children("*", "AudioStreamPlayer3D", true, false):
		var player_3d := node as AudioStreamPlayer3D
		player_3d.stop()
		player_3d.stream = null

	# Give AudioServer time to release MP3 playback handles before the SceneTree exits.
	for frame in 8:
		await process_frame

	print("PVUL CITY Stage 18.1 smoke test: traffic respawn, 90-frame runtime, mesh integrity and 3D siren verified")
	destroyed_entry.clear()
	fx_node = null
	life_node = null
	world.queue_free()
	await process_frame
	await process_frame
	packed = null
	world = null
	await process_frame
	quit()
