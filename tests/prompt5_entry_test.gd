extends SceneTree
# Test the playable management screens using the same input path as the game.
const GAME = preload("res://scenes/hotso.tscn")
var g
var total := 0
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, label: String) -> void:
	total += 1
	if not value:
		failures.append(label)
		push_error(label)

func key(code: int, letter: int = 0) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code as Key
	event.keycode = code as Key
	event.pressed = true
	event.unicode = letter
	root.push_input(event, true)

func row(action) -> bool:
	for i in g.actions.size():
		if g.actions[i][1] == action:
			g.cursor = i
			key(KEY_ENTER)
			return true
	return false

func run() -> void:
	if OS.get_environment("HOTSO_P5_ENTRY") != OS.get_environment("XDG_DATA_HOME") or not OS.get_environment("HOTSO_P5_ENTRY").is_absolute_path():
		push_error("Use isolated XDG_DATA_HOME and set HOTSO_P5_ENTRY to the same absolute path.")
		quit(2)
		return
	g = GAME.instantiate()
	root.add_child(g)
	await process_frame
	g.QA = true
	g.m.cash = 20000
	key(KEY_B)
	check(g.mode == "portfolio", "B opens the network panel")
	var preset: PackedByteArray = g.town.brand_image(g.m.logo,g.m.color,g.town.brand_initials).get_data()
	check(row("monogram") and g.editing == "monogram", "custom logo editing available")
	for ch in "a7z!":
		key(KEY_A,ch.unicode_at(0))
	key(KEY_ENTER)
	check(g.m.get("monogram") == "A7Z" and g.town.brand_initials == "A7Z", "monogram parsed and activated")
	check(g.town.brand_image(g.m.logo,g.m.color,g.town.brand_initials).get_data() != preset, "custom badge produces different actual image bytes")
	check(g.ledger.save("user://prompt5-monogram-fixture.json"), "write isolated badge fixture")
	var restored = g.ledger.get_script().new()
	check(restored.restore("user://prompt5-monogram-fixture.json") and restored.state.get("monogram") == "A7Z", "valid monogram restored in v1")
	check(row("logo") and not g.m.has("monogram") and g.town.brand_initials.is_empty(), "preset clears custom monogram")
	check(row("nav:expansion"), "expansion entry exists")
	check(g.mode == "expansion", "expansion view opens")
	check(row("crossing_locked") and g.mode == "expansion" and g.guide == 4, "locked crossing does not overwrite destination")
	check(row("track:1") and g.mode == "play" and g.guide == 1, "track Mango from network")

	g.body.position = g.town.sites[1][2] * Vector3(0, 0.05, 0.94)
	key(KEY_E)
	check(g.mode == "site" and g.focus_id == 1, "E uses Mango's existing physical door")
	check(row("rent") and not g.ledger.shop(1).is_empty(), "lease through playable menu")
	check(row("stock") and g.ledger.shop(1).stock == 10, "inventory purchase is written")
	check(row("open") and g.ledger.shop(1).open, "open Mango using keyboard")
	check(row("store") and g.editing == "store", "start branch name editing")
	for ch in "Mango 27":
		key(KEY_A, ch.unicode_at(0))
	key(KEY_ENTER)
	check(g.ledger.shop(1).name == "Mango 27", "custom branch label saved")
	check("MANGO 27" in g.town.signs[1].text, "same branch label appears on physical facade")
	key(KEY_ESCAPE)
	key(KEY_B)
	check(row("shop:1") and g.mode == "report", "reports available remotely without HQ")
	check(not row("close") and g.ledger.shop(1).open, "read-only report cannot close store")
	check(row("back") and g.mode == "portfolio", "back returns to network")
	check(row("nav:properties") and row("track:3") and g.guide == 3, "garage tracked from asset portfolio")

	g.m.permits = true
	g.body.position = g.town.sites[10][2] * Vector3(0, 0.05, 1.0)
	key(KEY_E)
	check(g.mode == "site" and g.focus_id == 10, "E uses Azure Hall doorway")
	check(row("hq") and g.m.hq == 1, "physical HQ purchase")
	key(KEY_ESCAPE)
	key(KEY_B)
	check(row("shop:1") and g.mode == "site", "HQ opens branch controls remotely")
	check(row("hire") and g.ledger.shop(1).staff == 1, "hire employee")
	check(row("manager") and g.ledger.shop(1).manager, "assign manager")
	check(row("upgrade") and g.ledger.shop(1).level == 1, "upgrade premises")
	check(g.town.extras[1][1].visible, "upgrade changes original world props")
	check(row("close") and not g.ledger.shop(1).open, "pause trading remotely")
	key(KEY_ESCAPE)
	check(g.mode == "portfolio", "Escape returns from remote management")

	g.body.position = g.town.sites[0][2] * Vector3(0, 0.05, 1.0)
	g.transition("play")
	key(KEY_E)
	check(g.mode == "site" and g.focus_id == 0, "E uses Lime Club doorway")
	check(row("buy") and row("stock"), "buy cafe and buy ingredients")
	check(row("prep") and g.ledger.report(0).ready == 5, "prepare five food servings in game")
	print("HOTSO_P5_ENTRY ",total-failures.size(),"/",total," ",failures)
	g.shutdown(0 if failures.is_empty() else 1)
