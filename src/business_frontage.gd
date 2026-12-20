extends RefCounted
## Runtime shop transoms. Sync after Town.refresh() has updated the shared brand mark.
## The already authored nameboard, doors, collision and business state are unchanged.

const GROUP_NAME = "BusinessFrontages"
const HELD_WIDTH = 1.548
const FACE_HEIGHT = .148
const TRANSOM = Vector3(0., 2.325, .478)

static func sync(town: Node3D) -> void:
	var group := town.get_node_or_null(GROUP_NAME) as Node3D
	if group == null:
		group = Node3D.new()
		group.name = GROUP_NAME
		town.add_child(group)
	var ledger = town.ledger
	var state: Dictionary = ledger.state
	var emblem: Texture2D = town.brand_mark
	var brand_tint := Color(ledger.COLORS[clampi(int(state.get("color", 0)), 0, ledger.COLORS.size() - 1)])
	for id in ledger.SHOPS:
		var store: Dictionary = ledger.shop(id)
		var nameplate := group.get_node_or_null("Site%02d" % id) as Node3D
		if store.is_empty():
			if nameplate != null:
				group.remove_child(nameplate)
				nameplate.queue_free()
			continue
		if nameplate == null:
			var placement: Transform3D = town.sites[id][2]
			nameplate = _build(id, placement, town.face)
			group.add_child(nameplate)
		var owned := String(store.get("tenure", "")) == "Owned"
		var open := bool(store.get("open", false))
		var paused := bool(store.get("paused", false)) and open
		var tier := clampi(int(store.get("level", 0)), 0, 2)
		var shop_name := String(store.get("name", town.sites[id][0]))
		var status := "HOLD" if paused else ("OPEN" if open else "CLOSED")
		var tenure := "OWNED" if owned else "LEASE"
		var snapshot := [owned, status, tier, brand_tint, shop_name, int(state.get("logo", 0)), String(state.get("brand", ""))]
		if nameplate.get_meta("state_key", []) == snapshot:
			continue
		nameplate.set_meta("state_key", snapshot)
		nameplate.set_meta("site_id", id)
		nameplate.set_meta("store_name", shop_name)
		nameplate.set_meta("tenure", tenure)
		nameplate.set_meta("status", status)
		nameplate.set_meta("tier", tier)
		_show_state(nameplate, tenure, status, tier, brand_tint, emblem)

static func mount(id: int) -> Vector3:
	# Mango and Portico have visible central canopy stays (not colliders),
	# and Portico has an attached hood. Carry the plate past original geometry.
	var at := TRANSOM
	if id == 1:at.z = .809
	elif id == 12:at.z = .961
	return at

static func _build(id: int, site: Transform3D, font: Font) -> Node3D:
	var plaque := Node3D.new()
	plaque.name = "Site%02d" % id
	var at := mount(id)
	plaque.transform = site.translated_local(at)
	var extension := at.z - TRANSOM.z
	# Two matte mounting pads from the original lintel into the case. They
	# stay above the original leaf and between the two existing wall lamps.
	for side in [-1.0, 1.0]:
		_box(plaque, "MountL" if side < 0. else "MountR", Vector3(side * .627, .039, -.158 - extension * .5), Vector3(.087, .071, .328 + extension), Color("585851"))
	_box(plaque, "EnamelCase", Vector3.ZERO, Vector3(HELD_WIDTH, FACE_HEIGHT, .072), Color("2b3130"))
	_box(plaque, "BrandBand", Vector3(0., -.058, .041), Vector3(1.498, .018, .008), Color.WHITE)
	_box(plaque, "StateLamp", Vector3(-.383, .009, .04), Vector3(.031, .046, .012), Color.WHITE)
	var emblem := Sprite3D.new()
	emblem.name = "SharedEmblem"
	emblem.position = Vector3(-.587, .008, .046)
	emblem.pixel_size = .117 / 256.
	emblem.double_sided = false
	emblem.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	emblem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plaque.add_child(emblem)
	_label(plaque, "StateText", Vector3(-.035, .008, .048), font, .00112)
	_label(plaque, "TierText", Vector3(.593, .008, .068), font, .00098)
	for j in range(3):
		var x := .413 + j * .055
		_box(plaque, "Tier%d" % j, Vector3(x, .007, .045), Vector3(.033, .042, .014), Color("59605c"))
	# Added physical fittings for each upgrade, even when the shop is closed:
	# a dyed enamel cap at I and a brass holder around the tier mark at II.
	_box(plaque, "TierCap", Vector3(0., .066, .038), Vector3(1.524, .012, .053), Color.WHITE)
	_box(plaque, "TierFrame", Vector3(.593, .007, .042), Vector3(.179, .103, .035), Color("948055"))
	_box(plaque, "TierInset", Vector3(.593, .007, .061), Vector3(.153, .079, .007), Color("343a38"))
	return plaque

static func _show_state(plaque: Node3D, tenure: String, status: String, tier: int, tint: Color, emblem: Texture2D) -> void:
	var status_color := Color("d8f6ce") if status == "OPEN" else (Color("f5d59a") if status == "HOLD" else Color("e1d2be"))
	var row := plaque.get_node("StateText") as Label3D
	row.text = "%s  /  %s" % [tenure, status]
	row.modulate = status_color
	row.pixel_size = minf(.00112, .686 / maxf(1., row.font.get_string_size(row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, row.font_size).x))
	var stage := plaque.get_node("TierText") as Label3D
	stage.text = ["I", "II", "III"][tier]
	stage.modulate = Color("e9d9ab")
	var mark := plaque.get_node("SharedEmblem") as Sprite3D
	mark.texture = emblem
	mark.visible = emblem != null and emblem.get_width() > 0
	_paint(plaque.get_node("StateLamp") as MeshInstance3D, status_color)
	_paint(plaque.get_node("BrandBand") as MeshInstance3D, tint.lightened(.28))
	_paint(plaque.get_node("TierCap") as MeshInstance3D, tint.lightened(.18))
	(plaque.get_node("TierCap") as Node3D).visible = tier >= 1
	(plaque.get_node("TierFrame") as Node3D).visible = tier >= 2
	(plaque.get_node("TierInset") as Node3D).visible = tier >= 2
	for j in range(3):
		var lit := j <= tier
		_paint(plaque.get_node("Tier%d" % j) as MeshInstance3D, Color("d9bb7c") if lit else Color("59605c"))

static func _label(parent: Node3D, label_name: String, at: Vector3, font: Font, pixels: float) -> void:
	var label := Label3D.new()
	label.name = label_name
	label.position = at
	label.font = font
	label.font_size = 64
	label.pixel_size = pixels
	label.outline_size = 0
	label.double_sided = false
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	label.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(label)

static func _box(parent: Node3D, item_name: String, at: Vector3, size: Vector3, tint: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.name = item_name
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.roughness = .78
	mat.albedo_color = tint
	instance.material_override = mat
	parent.add_child(instance)

static func _paint(instance: MeshInstance3D, tint: Color) -> void:
	(instance.material_override as StandardMaterial3D).albedo_color = tint
