extends SceneTree

func _initialize() -> void:
	var door := load("res://assets/audio/vehicles/car-door-opening-and-closing-01.mp3")
	var gravel := load("res://assets/audio/vehicles/car-on-gravel-01.mp3")
	assert(door is AudioStream, "CC0 vehicle door audio must import")
	assert(gravel is AudioStream, "CC0 gravel impact audio must import")
	print("PVUL CITY Stage 18.2 audio smoke test: both CC0 MP3 streams loaded")
	quit()
