extends "res://test_base.gd"
# All six story missions from the offer to the reward.
var ms: Node

func talk():
	var k := 0
	while m.dialog.box.visible and k < 30:
		m.dialog.show_next()
		k += 1
		await wait(2)

func offer(kind: String):
	m.life.wanted = 0
	ms.offer()
	await talk()
	await wait(3)
	check("offer " + kind, ms.active == kind, ms.active)

func drive_to(t: Node3D):
	if m.car == null or t == null or not is_instance_valid(t):
		check("car and target exist", false)
		return
	m.car.position = Vector3(t.global_position.x + 2, 0, t.global_position.z)
	m.speed = 0
	await wait(15)
	await talk()

func done(n: int):
	check("mission %d done" % n, ms.done_count == n, ms.done_count)

# every place a mission can send the player to can be reached from the road
func places():
	var bad_places := []
	for i in 150:
		var p: Vector3 = ms.spot(35.0, 110.0)
		if not ms.is_free(p, 0.7):
			bad_places.append(p)
	check("mission places are free", bad_places.is_empty(), bad_places)
	bad_places = []
	for i in 150:
		var p: Vector3 = m.jobs.spot(35.0, 110.0)
		if not ms.is_free(p, 0.7):
			bad_places.append(p)
	check("job places are free", bad_places.is_empty(), bad_places)
	for p in [["boss", ms.BOSS_POS + Vector3(-1.2, 0, 1.2)], ["workshop", ms.GARAGE], ["hideout", ms.HIDEOUT]]:
		check(p[0] + " is free", ms.is_free(p[1], 0.7))
	ms.begin("heist")
	check("bank door is free", ms.is_free(ms.address.position, 0.7), ms.address.position)
	await wait(2)
	check("target has a light", ms.beacon.visible)
	m.hud.end("busted", m.hud.STATION)
	await wait(5)
	check("arrest ends the mission", ms.active == "")
	await until(func(): return m.hud.overlay == null, 500)
	await talk()
	ms.begin("rival")
	var r = ms.rival
	m.life.traffic.erase(r)
	r.b.queue_free()
	await wait(5)
	check("a rival that left is no victory", ms.active == "" and ms.done_count == 0)
	await talk()

func run():
	ms = m.missions
	ms.done_count = 0
	m.daynight.t = 0.45
	m.player.position = ms.BOSS_POS + Vector3(-1.2, 0, 1.2)
	await wait(5)
	await places()
	m.player.position = ms.BOSS_POS + Vector3(-1.2, 0, 1.2)
	await wait(5)
	await offer("delivery")
	await drive_any()
	await wait(5)
	check("step after getting in", ms.step == "deliver", ms.step)
	await drive_to(ms.address)
	done(1)
	m.speed = 0
	await wait(2)
	m.toggle_car()
	await until(func(): return m.car == null and not m.busy, 600)
	check("gets out of the car", m.car == null and not m.busy, [m.busy, m.speed, m.car.position if m.car else null, m.shop45.busy])
	await offer("debt")
	var deb: Node3D = ms.npcs[0].n
	m.player.position = deb.position + Vector3(8, 0, 0)
	await wait(20)
	check("debtor runs away", ms.step == "catch_debtor", [ms.step, m.player.position, deb.position, m.car, m.busy])
	m.player.position = deb.position + Vector3(0, 0, 0.5)
	check("debtor can be hit", ms.hit(m.player.position, Vector3.FORWARD, 2.4, -1.0))
	await wait(150)
	await talk()
	done(2)
	await offer("steal")
	await get_in(ms.prize)
	await wait(5)
	await talk()
	m.life.wanted = 0
	check("sits in the stolen car", m.car == ms.prize and m.car != null)
	await drive_to(ms.target)
	done(3)
	await wait(60)
	await offer("rival")
	m.fx.hit(ms.rival.b, 200.0)
	await wait(260)
	await talk()
	done(4)
	await offer("gang")
	m.player.position = ms.npcs[0].n.position + Vector3(6, 0, 0)
	await wait(12)
	var foe: Node3D = ms.npcs[0].n
	check("attackers face the hero", (-foe.basis.z).dot((m.player.position - foe.position).normalized()) > 0.8)
	await wait(48)
	for i in 14:
		for e in ms.npcs:
			if e.state != "down":
				m.player.position = e.n.position + Vector3(0, 0, 0.5)
				m.busy = false
				m.health61.hp = 100.0      # three against one can also be lost, that is not the question here
				ms.hit(m.player.position, Vector3.FORWARD, 2.4, -1.0)
				await wait(5)
				break
	await wait(10)
	await talk()
	done(5)
	await offer("heist")
	m.player.position = ms.address.position
	await wait(20)
	await talk()
	await wait(520)
	await talk()
	check("alarm after the robbery", ms.step == "escape" and m.life.wanted > 0, "%s %d" % [ms.step, m.life.wanted])
	m.player.position = ms.target.position
	await wait(10)
	await talk()
	done(6)
