extends "res://tests/scene_detail_gate.gd"
# Keep the previous stage history intact; extend its geometry regression with
# Prompt 5 source pins and verify the exact untouched movement paths.
const P5_CHANGES = {
	"src/main.gd":"be9ee61cddb6ecfbc25f8729c716597898ea840660b05a3b47864007ccb3dd54",
	"src/ledger.gd":"6bc3d367f63307083194e4866e78b7756c16061e4b9e1eca00039ba7cfc3cbce",
}
const MOVEMENT_PINS = {
	"player physics and timing": [
		"func _physics_process(",
		"\nfunc chase(",
		"ed6d447d8f3377f327666423a9b20163e66a55e0c85fc6db83652c39c65cca02"
	],
	"vehicle movement, boarding support and exit": [
		"func chase(",
		"\nfunc closest(",
		"6553deb6297b090fa62f97866c3cfd97215041deaec9ae921f9bc49711ee7de3"
	],
	"play mode controls": [
		"\tmatch k:\n\t\tKEY_ESCAPE:transition(\"pause\")",
		"\nfunc ",
		"e48b94b8604b4d70fc7e48e3f29bbcdc9529d518dc4b9bc3c3c5b732b4e4790b"
	]
}

func run():
	var allowed := OS.get_environment("P4_QA_DATA").simplify_path()
	if allowed.is_empty() or not allowed.is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(allowed+"/"):
		printerr("Set P4_QA_DATA to the same fresh absolute path as XDG_DATA_HOME.")
		quit(2)
		return
	candidate=true
	for path in SOURCE_PINS:
		check(FileAccess.get_sha256("res://"+path)==P5_CHANGES.get(path,SOURCE_PINS[path]),"approved stage source pin "+path)
	var source := FileAccess.get_file_as_string("res://src/main.gd").replace("\r\n","\n")
	for label in MOVEMENT_PINS:
		var p: Array = MOVEMENT_PINS[label]
		var start := source.find(p[0])
		var end := source.find(p[1],start+1)
		check(start>=0 and end>start and source.substr(start,end-start).sha256_text()==p[2],label)
	game=load("res://scenes/hotso.tscn").instantiate()
	game.town.solid.free()
	game.town.gate.free()
	game.town.free()
	game.town=TraceTown.new()
	root.add_child(game)
	game.QA=true
	game.set_process(false)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	geometry()
	collisions()
	lighting()
	game.m.cash=100000
	# Opening the same crossing as in normal progression is outside the world
	# collider fingerprint; restore its prior flag before examining the scene.
	var initial_permit: bool = game.m.permits
	game.m.permits=true
	for id in game.ledger.SHOPS:
		for action in ["buy","stock","hire","manager","upgrade","upgrade","open"]:
			check(game.ledger.transact(id,action)=="Saved","prepare physical shop "+str(id)+"/"+action)
	game.m.permits=initial_permit
	game.town.refresh()
	await physics_frame
	check(game.town.get_node("BusinessFrontages").get_child_count()==6,"six physical business addresses")
	collisions()
	print("HOTSO_P5_SCENE_METRICS ",JSON.stringify(metrics))
	print("HOTSO_P5_SCENE_CHECKS ",checks," FAILURES ",JSON.stringify(errors))
	await game.shutdown(0 if errors.is_empty() else 1)
