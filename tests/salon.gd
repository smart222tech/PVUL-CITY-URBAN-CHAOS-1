extends "res://test_base.gd"
# Stage 63: the salon — hair, beard, glasses, hats and clothes for money, saved; long hair that swings

func heads() -> int:
	var n := 0
	for h in m.player_person.find_children("Style", "BoneAttachment3D", true, false):
		n += h.find_children("*", "MeshInstance3D", true, false).size()
	return n

func tail() -> Node:
	for h in m.player_person.find_children("Style", "BoneAttachment3D", true, false):
		for c in h.get_children():
			if "mats" in c:
				return c
	return null

func place(p: Vector3):
	m.player.global_position = p
	m.player.velocity = Vector3.ZERO
	m.focus = p

func run():
	var S = m.salon63
	var Setup = load("res://setup43.gd")
	var Looks = load("res://looks63.gd")
	m.money.cash = 1000
	Setup.hero.merge({"name": "T", "gender": "male", "look": "player", "hair": "", "hair_c": "", "beard": "", "glasses": "", "hat": "none", "hat_c": ""}, true)
	m.world18.set_hero()
	check("nothing is changed on somebody who was never here", heads() == 0)
	# every model can be taken apart
	for k in Looks.HAIR:
		var key: String = Looks.HAIR[k]
		if key != "":
			check("there is hair to take from %s" % key, Looks.piece(key, "hair") != null)
	for k in ["moustache", "goatee", "full"]:
		check("a beard grows: %s" % k, Looks.beard_mesh("player", k).get_surface_count() == 1)
	# the ring opens the menu, only once per visit
	clear()
	place(S.SPOT)
	await until(func(): return S.open, 120)
	check("the ring opens the salon", S.open and get_tree().paused)
	check("nothing chosen costs nothing", S.cost() == 0)
	S.choose("hair", "tail")
	S.choose("hair_c", "8f2f1a")
	S.choose("beard", "full")
	S.choose("hat", "cap")
	var sum: int = S.cost()
	check("the price is the sum of what was chosen", sum == 120 + 60 + 50 + 90 + 20, sum)
	check("trying on is free", m.money.cash == 1000 and Setup.hero.hair == "")
	S.close()
	check("leaving changes nothing", Setup.hero.hair == "" and m.money.cash == 1000 and not get_tree().paused)
	await wait(40)
	check("it does not open again while one stands there", not S.open)
	S.show_menu()
	m.money.cash = 10
	S.choose("hair", "tail")
	S.pay()
	check("without money there is no haircut", Setup.hero.hair == "" and S.open and m.money.cash == 10)
	m.money.cash = 1000
	S.choose("beard", "full")
	S.choose("hat", "cap")
	S.pay()
	check("paid", m.money.cash == 1000 - 280, m.money.cash)
	await wait(5)
	check("the hero wears it", heads() >= 4, heads())
	check("the hair hangs on the head", tail() != null)
	var cfg := ConfigFile.new()
	cfg.load("user://cfg.ini")
	var keep: Dictionary = Setup.hero.duplicate()
	Setup.hero.hair = ""
	Setup.hero.hat = "none"
	Setup.read(cfg)
	check("it is saved", Setup.hero.hair == keep.hair and Setup.hero.hat == keep.hat and Setup.hero.beard == keep.beard, Setup.hero)
	# a save of an older version knows nothing about hair
	var old := ConfigFile.new()
	old.set_value("hero", "name", "Old")
	Setup.hero.hair = ""
	Setup.hero.hat = "none"
	Setup.read(old)
	check("an old save still loads", Setup.hero.name == "Old" and Setup.hero.hat == "none")
	# swinging
	place(Vector3(-318, 0, 90))
	await wait(60)
	var t = tail()
	var calm: float = t.off.length()
	check("hair hangs still when nobody moves", calm < 0.06 and t.v.length() < 0.25, [calm, t.v.length()])
	var most := 0.0
	m.joy = Vector2(0, -1)
	for i in 60:
		await wait(1)
		most = maxf(most, t.off.length())
	check("it trails behind a runner", most > 0.02 and most > calm, most)
	m.joy = Vector2.ZERO
	await wait(90)
	check("and comes to rest", t.v.length() < 0.25, t.v.length())
