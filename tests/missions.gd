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

func run():
	ms = m.missions
	ms.done_count = 0
	m.daynight.t = 0.45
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
	await wait(80)
	await offer("debt")
	var deb: Node3D = ms.npcs[0].n
	m.player.position = deb.position + Vector3(8, 0, 0)
	await wait(20)
	check("debtor runs away", ms.step == "catch_debtor", ms.step)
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
	await wait(60)
	for i in 14:
		for e in ms.npcs:
			if e.state != "down":
				m.player.position = e.n.position + Vector3(0, 0, 0.5)
				m.busy = false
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
