extends "res://test_base.gd"
# Touch buttons, menu pages, translations and the report.
# words that are the same in English and German
const SAME := ["ATM", "AUTOBAHN", "GAS", "BANK", "PARK", "PIZZA", "CAFE", "RIVAL", "Bonus", "Job", "Radio", "Auto", "Ultra", "ULTRA", "PAUSE", "Version"]

func touch(at: Vector2, on: bool):
	var e := InputEventScreenTouch.new()
	e.index = 3
	e.position = at
	e.pressed = on
	Input.parse_input_event(e)

func compare(name: String, en: Dictionary, de: Dictionary, ru: Dictionary, signs_in_russian := false):
	var missing := []
	var english := []
	for k in en:
		if not de.has(k):
			missing.append("de:" + k)
		elif en[k] is String and en[k] == de[k] and not en[k] in SAME:
			english.append(k)
		elif en[k] is Array:
			for x in de[k]:
				if x in en[k]:
					english.append(k)
		if not ru.has(k) and not (signs_in_russian and k.to_upper() == k):
			missing.append("ru:" + k)
		for other in [de, ru]:
			if other.has(k) and en[k] is String and other[k].count("%d") != en[k].count("%d"):
				missing.append("%d in " + k)
	check(name + ": nothing missing", missing.is_empty(), missing)
	check(name + ": no English in German", english.is_empty(), english)

func run():
	RenderingServer.render_loop_enabled = false   # drawing is only needed for the layout, not for pictures
	var D: Dictionary = m.dialog.TEXT
	compare("dialogues", D.en, D.de, D.ru)
	compare("menu", m.menu41.T.en, m.menu41.T.de, m.menu41.T.ru)
	compare("interface", m.ui.T.en, m.ui.T.de, m.ui.T.ru, true)
	compare("interface 2", m.ui.EXTRA.en, m.ui.EXTRA.de, m.ui.EXTRA.ru)
	m.ui.set_lang("de")
	check("dialogue follows the language", m.dialog.text("delivery_1") == D.de.delivery_1)
	await drive_any()
	await wait(20)
	var c: Vector2 = m.gas.get_global_rect().get_center()
	touch(c, true)
	await wait(30)
	check("gas pedal drives", m.speed > 2.0 and m.gas.press > 0.9, m.speed)
	touch(c, false)
	await wait(30)
	check("gas pedal comes back up", m.gas.press == 0.0)
	for l in ["en", "de", "ru"]:
		m.ui.set_lang(l)
		for p in m.menu41.PAGES:
			m.menu41.open(p[0])
			await wait(3)
			var s: ScrollContainer = m.menu41.list.get_parent()
			check("%s page %s fits" % [l, p[0]], m.menu41.list.size.y <= s.size.y and m.menu41.list.size.x <= s.size.x, "%d of %d" % [m.menu41.list.size.y, s.size.y])
	push_error("test error for the report")
	await wait(3)
	var r: String = m.menu41.report()
	check("report names the version", r.contains(m.menu41.version()))
	check("report contains the error", r.contains("test error for the report"), r)
	m.menu41.licences = true
	m.menu41.build()
	await wait(2)
	check("licences shown", m.menu41.list.get_child_count() == 2)
	m.menu41.close()
	check("menu closes", not get_tree().paused)
