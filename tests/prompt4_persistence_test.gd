extends SceneTree
## Synthetic, frozen Prompt 3 save fixtures. Never read or write the live save.
## Run: godot --headless --path . --script res://tests/prompt4_persistence_test.gd

const Ledger = preload("res://src/ledger.gd")
# Legacy order: skin, top, hair color, trousers, hairstyle, face, jacket, shoes.
const LEGACY_CHOICE_COUNTS := [5, 7, 5, 5, 6, 5, 2, 4]
var checks := 0
var failures: Array[String] = []

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures.append(label)

func legacy_save() -> Dictionary:
	return {
		"version": 1, "cash": 5428, "name": "María", "brand": "Brisa", "logo": 3,
		"color": 4, "rep": 38, "day": 17, "minute": 810, "weather": 1,
		"permits": true, "stores": {
			"1": {"name": "Brisa · Mango", "tenure": "Lease", "open": true,
				"stock": 7, "fabric": 0, "level": 1, "staff": 1, "manager": true,
				"sales": 563, "cost": 285, "units": 34, "paused": false},
			"2": {"name": "Reef Works", "tenure": "Owned", "open": false,
				"stock": 3, "fabric": 10, "level": 0, "staff": 0, "manager": false,
				"sales": 69, "cost": 120, "units": 3, "paused": false}
		}, "homes": {"6": 1}, "rides": ["Roadster", "Launch"], "wardrobe": [],
		"hq": 1, "job": 0, "jobs": 4, "base": 6, "look": [4,1,1,0,0,0,0,0], "clock": 2.75
	}

func write_fixture(path: String, fixture: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(fixture))
	file.close()
	return true

func run_case(folder: String, index: int) -> void:
	var expected := legacy_save()
	for slot in LEGACY_CHOICE_COUNTS.size():
		expected.look[slot] = (index + slot) % LEGACY_CHOICE_COUNTS[slot]
	if index % 2 == 0:
		expected.wardrobe = ["outfit", "watch"]
	var path := folder.path_join("fixture-%d.json" % index)
	var updated := folder.path_join("updated-%d.json" % index)
	var label := "case %d: " % index
	check(write_fixture(path, expected), label + "fixture write")
	var ledger := Ledger.new()
	if not ledger.restore(path):
		check(false, label + "read legacy fixture")
		return
	check(JSON.stringify(ledger.state) == JSON.stringify(expected), label + "all legacy fields")
	# Compare integers strictly as JSON numbers initially load as floats.
	for value in ledger.state.look:
		check(typeof(value) == TYPE_INT, label + "integral wardrobe index")
	if expected.wardrobe.is_empty():
		var changed: Dictionary = expected.duplicate(true)
		changed.wardrobe = ["watch", "outfit"]
		changed.look[6] = 1
		changed.look[7] = 3
		changed.cash -= 330
		check(ledger.transact(2, "watch") == "Saved", label + "watch purchase")
		check(ledger.transact(2, "outfit") == "Saved", label + "outfit purchase")
		expected = changed
	for owned in ["outfit", "watch"]:
		check(ledger.transact(2, owned) == "Unavailable", label + "reject repeat " + owned)
	check(ledger.save(updated), label + "save")
	var reloaded := Ledger.new()
	check(reloaded.restore(updated), label + "restore updated")
	check(JSON.stringify(reloaded.state) == JSON.stringify(expected), label + "look, ownership, cash and all world state")
	var shop_units_before := int(expected.stores["1"].units)
	reloaded.tick(-1)
	check(reloaded.shop(1).units > shop_units_before and reloaded.shop(2) == expected.stores["2"],
		label + "manager trades independently; closed shop unchanged")

func _initialize() -> void:
	# Engine allocates a fresh temporary directory and removes it when the reference dies.
	var temp := DirAccess.create_temp("hotso-prompt4-persistence-")
	if temp == null:
		printerr("Cannot allocate synthetic test directory: ", DirAccess.get_open_error())
		quit(1)
		return
	for i in 7:
		run_case(temp.get_current_dir(), i)
	# create_temp auto-removal requires the directory to be empty.
	for filename in temp.get_files():
		temp.remove(filename)
	print("HOTSO Prompt 4 persistence: %d/%d checks; %d legacy look profiles; failures=%s" %
		[checks - failures.size(), checks, 7, failures])
	quit(0 if failures.is_empty() else 1)
