extends "res://test_base.gd"
# Settings and save files: write, change everything, load, new game.

func reloaded():
	await wait(5)
	await until(func(): return get_tree().current_scene != null and get_tree().current_scene != m, 300)
	m = get_tree().current_scene
	await wait(120)

func with_wanted() -> bool:
	m.life.wanted = 1
	var ok: bool = m.saves.autosave()
	m.life.wanted = 0
	return ok

func run():
	# files written by tests/run.sh in the format of Stage 40
	check("old save: money", m.money.cash == 555, m.money.cash)
	check("old save: guns", m.money.owned == ["fist", "pistol"] and m.money.clip.get("pistol") == 5, m.money.owned)
	check("old save: missions", m.missions.done_count == 3, m.missions.done_count)
	check("old settings: language", m.ui.lang == "de", m.ui.lang)
	check("settings reach the game", is_equal_approx(m.gas.scale.x, 1.44) and m.cam_far == 1.3 and not m.fx.shaking and Engine.max_fps == 30)
	Engine.max_fps = 0
	m.money.cash = 7350
	m.money.owned = ["fist", "pistol", "smg"]
	m.money.clip = {"pistol": 3, "smg": 20}
	m.money.reserve = {"pistol": 20, "smg": 60}
	m.money.weapon = "smg"
	m.money.nades = 3
	m.missions.done_count = 2
	await drive_any()
	var at: Vector3 = m.car.global_position
	m.menu41.open("saves")
	m.life.wanted = 2
	m.menu41.press_save(1, false)
	check("no saving while wanted", not FileAccess.file_exists("user://slot1.cfg"))
	m.life.wanted = 0
	m.menu41.press_save(1, false)
	check("slot written", m.saves.info(1).get("cash") == 7350, m.saves.info(1))
	check("automatic save", m.saves.autosave() and m.saves.info(0).get("cash") == 7350)
	check("no automatic save while wanted", not with_wanted())
	m.money.cash = 1
	m.missions.done_count = 0
	m.money.save()
	m.missions.save()
	m.saves.load_slot(1)
	await reloaded()
	check("loaded money", m.money.cash == 7350, m.money.cash)
	check("loaded missions", m.missions.done_count == 2, m.missions.done_count)
	check("loaded guns", m.money.weapon == "smg" and m.money.nades == 3 and int(m.money.clip["pistol"]) == 3)
	check("loaded place", m.player.global_position.distance_to(at) < 4.0, m.player.global_position.distance_to(at))
	check("loaded car", m.cars.any(func(c): return c.global_position.distance_to(at) < 3.0))
	check("game runs after loading", not get_tree().paused and not m.busy)
	m.saves.new_game()
	await until(func(): return get_tree().current_scene != null and get_tree().current_scene != m and get_tree().current_scene.setup43.active, 400)
	m = get_tree().current_scene
	check("new game asks for the hero", m.setup43.active and m.setup43.step == 1)
	m.setup43.hero.look = "woman_casual"
	m.setup43.go(2)
	m.setup43.go(3)
	await wait(30)
	check("hero of the new game", m.player_person.model_key == "woman_casual" and not get_tree().paused, m.player_person.model_key)
	check("new game", m.money.cash == 100 and m.missions.done_count == 0, m.money.cash)
	check("new game keeps the slots", m.saves.info(1).get("cash") == 7350)
