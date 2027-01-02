extends "res://test_base.gd"
# Stage 61: the hero's health and vest, the police that shoot, falls, first aid, death, saves and the chimes.

func run():
	var H = m.health61
	m.slowmo39.enabled = false
	m.life.wanted = 0
	var place := Vector3(-30, 0, 14)
	m.player.global_position = place
	m.focus = place
	await wait(10)
	check("starts healthy", H.hp == 100.0 and H.vest == 0.0, [H.hp, H.vest])
	H.hurt(20.0, "bullet")
	check("a bullet takes health", is_equal_approx(H.hp, 80.0), H.hp)
	H.heal("vest")
	H.hurt(20.0, "bullet")
	check("the vest takes most of it", is_equal_approx(H.hp, 75.0) and is_equal_approx(H.vest, 85.0), [H.hp, H.vest])
	H.hurt(20.0, "fall")
	check("but not a fall", is_equal_approx(H.hp, 55.0), H.hp)
	check("first aid", H.heal("aid") and H.hp == 100.0 and not H.heal("aid"))
	m.money.cash = 1000
	H.hp = 30.0
	H.buy("aid")
	check("first aid costs money", H.hp == 100.0 and m.money.cash == 850, m.money.cash)
	H.buy("aid")
	check("not paid twice", m.money.cash == 850)
	# half of it comes back with time
	H.hp = 40.0
	H.calm = 99.0
	await wait(200)
	check("rest brings back half at most", is_equal_approx(H.hp, 50.0), H.hp)
	# falls
	H.hp = 100.0
	m.jump()
	await wait(80)
	check("a jump is harmless", H.hp == 100.0, H.hp)
	m.player.global_position = place + Vector3(0, 7, 0)
	m.vy = 0.0
	await wait(90)
	check("seven metres hurt", H.hp < 75.0 and H.hp > 20.0, H.hp)
	check("and throw down", m.busy)
	check("up again", await until(func(): return not m.busy, 400))
	# a fist, a blast
	H.hp = 100.0
	H.vest = 0.0
	m.money.blast(m.player.global_position + Vector3(5.5, 0, 0), 6.0)
	await wait(3)
	check("an explosion near by hurts", H.hp < 90.0 and H.hp > 20.0, H.hp)
	await until(func(): return not m.busy, 500)
	# a car without a driver slides into the hero
	m.player.global_position = place
	await wait(20)
	H.hp = 100.0
	for v in m.cars.duplicate():
		if v.global_position.distance_to(place) < 22.0:
			m.cars.erase(v)
			v.queue_free()
	m.make_car(place + Vector3(0, 0, 14), Color.RED, 0.0)
	m.skin(m.cars[-1], "coupe")
	m.drive45.throw(m.cars[-1], Vector3(0, 0, -20), Vector3.ZERO)
	check("a car runs into the hero", await until(func(): return H.log.get("car", 0.0) > 10.0, 120), [H.log, m.cars[-1].global_position, m.player.global_position])
	check("and throws him over", m.busy and H.hp > 0.0, H.hp)
	await until(func(): return not m.busy, 500)
	m.cars.pop_back().queue_free()
	m.player.global_position = place
	# the police
	m.life.wanted = 2
	for i in 2:
		m.life.spawn_cop()
	await wait(2)
	for c in m.life.cops:
		c.b.global_position = m.player.global_position + Vector3(3 if c == m.life.cops[0] else -3, 0, -14)
		m.officers.spawn(c)
	H.hp = 100.0
	var had: int = H.shots
	check("officers shoot at two stars", await until(func(): return H.shots > had, 400), [m.officers.list.size(), m.hud.overlay != null])
	var armed: Array = m.officers.list.filter(func(o): return o.has("gun") and o.gun.visible)
	check("with a gun in the hand", armed.size() > 0 and armed[0].gun.global_position.distance_to(armed[0].n.global_position) < 2.2)
	m.life.wanted = 0
	m.officers.clear()
	await until(func(): return m.hud.overlay == null and not m.busy, 700)
	# death
	m.player.global_position = place
	await wait(5)
	H.hurt(500.0, "bullet", Vector3.INF, Vector3(0, 1, 3))
	check("dead at zero", H.dying and H.hp == 0.0)
	check("wasted", await until(func(): return m.hud.overlay != null, 200))
	check("hospital", await until(func(): return m.hud.overlay == null and not m.busy and not H.dying, 700))
	await wait(5)
	check("healthy, standing, in front of it", H.hp == 100.0 and not m.player_person.dead and m.player.global_position.distance_to(m.hud.HOSPITAL) < 2.0 and m.player.collision_layer == 1, [H.hp, m.player.global_position])
	# saves
	H.hp = 64.0
	H.vest = 31.0
	var c := ConfigFile.new()
	H.write(c)
	H.hp = 1.0
	H.vest = 0.0
	H.read(c)
	check("kept in a saved game", H.hp == 64.0 and H.vest == 31.0)
	H.read(ConfigFile.new())
	check("an old save without it is healthy", H.hp == 100.0 and H.vest == 0.0)
	# chimes
	for n in m.chime61.TUNES:
		m.chime61.play(n)
		var d: PackedByteArray = m.chime61.made[n].data
		var loud := 0
		for i in range(0, d.size(), 2):
			loud = maxi(loud, absi(d.decode_s16(i)))
		check("chime %s is heard and clean" % n, loud > 3000 and loud < 30000, loud)
	var b := Button.new()
	m.add_child(b)
	var clicks: int = m.chime61.heard.click
	b.pressed.emit()
	check("every button clicks", m.chime61.heard.click == clicks + 1)
	b.queue_free()
