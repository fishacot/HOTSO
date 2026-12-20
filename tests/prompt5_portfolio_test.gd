extends SceneTree
## Uses a synthetic version-1 save in an engine-allocated temp directory.
## Run: godot --headless --path . --script res://tests/prompt5_portfolio_test.gd
const Ledger = preload("res://src/ledger.gd")
const Portfolio = preload("res://src/portfolio.gd")
const Town = preload("res://src/town.gd")
const Ride = preload("res://src/ride.gd")

class Fixture:
	var ledger: RefCounted
	func _init(value: RefCounted):
		ledger = value

var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures.append(text)

func row_named(rows: Array, title: String) -> Dictionary:
	for row in rows:
		if row.label.begins_with(title + " · "):
			return row
	return {"label": "", "id": ""}

func decor(town, location: int) -> int:
	var count := 0
	for group in town.extras[location]:
		if group.visible:
			count += 1
	return count

func read_without_mutation(game) -> Array:
	var before := JSON.stringify(game.ledger.state)
	var view := Portfolio.rows(game)
	var summary := Portfolio.summary(game)
	check(before == JSON.stringify(game.ledger.state), "properties view must not change state")
	check(view.size() == 11, "all six homes, four vehicles and HQ")
	check(summary.size() == 3, "concise overview")
	for row in view:
		var id: String = row.id
		check(id.begins_with("track:") and id.get_slice(":", 1).is_valid_int()
			and int(id.get_slice(":", 1)) in [3, 5, 6, 7, 8, 10, 14, 15, 16],
			"track-only action for " + row.label)
	return view

func run() -> void:
	var l := Ledger.new()
	var m: Dictionary = l.state
	var game := Fixture.new(l)
	var temp := DirAccess.create_temp("hotso-prompt5-portfolio-")
	if temp == null:
		printerr("Unable to allocate isolated save directory")
		quit(1)
		return
	var filepath := temp.get_current_dir().path_join("legacy-portfolio.json")
	# Same untouched save schema, with owner-independent synthetic starting funds.
	m.cash = 25000
	check(l.save(filepath), "write synthetic version-1 fixture")
	check(l.restore(filepath) and l.state.version == 1, "restore synthetic fixture")
	m = l.state
	var t := Town.new()
	t.ledger = l
	root.add_child(t)
	var initial := read_without_mutation(game)
	check(row_named(initial, "Parents' home").label.ends_with("Current base"), "family base, not claimed as owned")
	check(row_named(initial, "Sky Loft").label.ends_with("$6800 · Bridge locked"), "Azure list price and bridge")
	check(row_named(initial, "Azure Hall").label.ends_with("$4200 · Bridge locked"), "HQ cost and bridge")
	check(Portfolio.summary(game)[0] == "Home base: Parents' home", "active starting base")
	check(decor(t, 10) == 0 and decor(t, 6) == 0, "no decor until ownership milestones")
	var cash: int = m.cash
	check(l.transact(14, "home") == "Bridge locked" and m.cash == cash, "no Azure purchase before unlocking")
	check(l.transact(10, "hq") == "Bridge locked" and m.cash == cash, "no HQ purchase before unlocking")
	for i in [0, 1]:
		l.transact(i, "rent")
		l.transact(i, "open")
	check(not m.permits, "two open sites alone do not unlock Azure")
	m.rep = 20
	l.unlock()
	check(m.permits, "two open sites plus reputation unlock Azure")
	t.refresh()
	check(t.gate.collision_layer == 0, "unlocked physical crossing")
	check(not row_named(Portfolio.rows(game), "Azure Hall").label.contains("locked"), "bridge label updates")
	cash = m.cash
	check(l.transact(6, "home") == "Saved" and m.cash == cash - 580 and m.base == 6, "home title and active base transaction")
	for level in [1, 2]:
		cash = m.cash
		check(l.transact(6, "decorate") == "Saved" and m.cash == cash - 150, "home furnishings debit")
		t.refresh()
		check(decor(t, 6) == level, "visible physical home furnishing level")
	check(row_named(Portfolio.rows(game), "Cove Studio").label.ends_with("Base · Furnished 2/2"), "owned active base and furnishings")
	cash = m.cash
	check(l.transact(6, "decorate") == "Unavailable" and m.cash == cash, "home upgrade cap")
	check(l.transact(5, "move") == "Saved" and m.base == 5, "switch back to family home")
	check(row_named(Portfolio.rows(game), "Cove Studio").label.ends_with("Owned · Furnished 2/2"), "ownership survives moving")
	for i in Ledger.RIDES.size():
		var ride_name: String = Ledger.RIDES[i]
		var listing := row_named(initial, ride_name)
		check(listing.id == "track:3" and listing.label.contains("$%d" % Ledger.COST[i]), "all rides buy at Motor Pool at actual price")
		cash = m.cash
		var message: String = l.transact(3, ride_name)
		var wet := i >= 2
		check(m.cash == cash - Ledger.COST[i] and message.ends_with("West Marina" if wet else "Motor Pool"), "ownership debit and actual bay destination")
		var ride := Ride.new()
		root.add_child(ride)
		ride.build(i)
		check(ride.position == Ride.PADS[i], "ride starts in original assigned pad")
		check(ride.position.x < -45. if wet else ride.position.x > 20., "ride physically at its site")
		var row := row_named(Portfolio.rows(game), ride_name)
		check(row.id == ("track:16" if wet else "track:3") and row.label.contains("Owned"), "owned ride points to its garage or berth")
		cash = m.cash
		check(l.transact(3, ride_name) == "Unavailable" and m.cash == cash, "no repeat vehicle debit")
		ride.free()
	for level in [1, 2, 3]:
		cash = m.cash
		check(l.transact(10, "hq") == "Saved" and m.hq == level and m.cash == cash - (4200 if level == 1 else 850), "HQ exact tier charge")
		t.refresh()
		check(decor(t, 10) == level, "visible physical HQ tier")
		check(Portfolio.hq_benefit(level).begins_with("Remote management on."), "HQ benefit identified")
		var row := row_named(Portfolio.rows(game), "Azure Hall")
		check(row.id == "track:10" and row.label.contains("HQ %d/3" % level), "HQ tier and track destination")
		check(row.label.contains("Refit $850") == (level < 3), "refit availability and matching price")
	cash = m.cash
	check(l.transact(10, "hq") == "Unavailable" and m.cash == cash, "HQ upgrade cap")
	var final_view := read_without_mutation(game)
	var final_summary := Portfolio.summary(game)
	check(l.save(filepath), "save progression state")
	var reloaded := Ledger.new()
	check(reloaded.restore(filepath) and JSON.stringify(l.state) == JSON.stringify(reloaded.state), "all legacy fields round-trip")
	var reload_view := Fixture.new(reloaded)
	check(Portfolio.rows(reload_view) == final_view and Portfolio.summary(reload_view) == final_summary, "identical ownership screen after restart/load")
	check(reloaded.state.rides.size() == 4 and reloaded.state.hq == 3 and reloaded.state.homes["6"] == 2, "final title and upgrade state")
	t.free()
	print("HOTSO PROMPT 5 PORTFOLIO ", checks - failures.size(), "/", checks, " passed")
	for failure in failures:
		printerr(failure)
	quit(0 if failures.is_empty() else 1)
