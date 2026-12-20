extends Node3D
## Visual readout for the existing six business interiors. Uses the built
## countertops and cutting table, not new floor furniture. No game authority.
const KIT = preload("res://src/kit.gd")
const SHOP_IDS := [0, 1, 2, 11, 12, 13]
const STEEL := "69736d"
const INK := "373d38"
const IVORY := "d6cbae"
const PAPER := "b89772"
const THREADS := ["577f78", "b9886a", "ad9d69"]
const STOCK_LIMITS := [1, 5, 10]
const STAFF_LIMITS := [1, 2, 3]

var _shops: Dictionary = {}
var _material: ShaderMaterial

## 'sites' is town.sites after all stores are positioned. 'surface' is town
## shader, allowing these objects to share town palette, masks and lighting.
func bind_sites(sites: Array, surface: ShaderMaterial) -> void:
	if not _shops.is_empty():
		return
	_material = surface
	for id in SHOP_IDS:
		if id >= sites.size():
			continue
		var site: Array = sites[id]
		var place := Node3D.new()
		place.name = "ShopWorkflow%d" % id
		place.transform = site[2]
		add_child(place)
		place.hide()
		var row: Dictionary = {"root":place, "stock":[], "fabric":[], "staff":[], "tier":[], "state":[]}
		_setup(place, id, float(site[3]), float(site[4]), row)
		_shops[id] = row

func _group(parent: Node3D, label: String) -> Array:
	var bucket := Node3D.new()
	bucket.name = label
	bucket.hide()
	parent.add_child(bucket)
	var k = KIT.new()
	k.init_kit()
	k.small = true
	if _material != null:
		k.shader = _material
	return [bucket, k]

func _seal(group: Array) -> Node3D:
	var k = group[1]
	var parent: Node3D = group[0]
	k.bake_parts(parent)
	# Only the bounded static render batches are attached to the scene;
	# the temporary builder (including its empty StaticBody) is discarded.
	k.free()
	return parent

func _box(k, p: Vector3, s: Vector3, tint: String, material: int, angle := 0.0) -> void:
	k.box(p.x,p.y,p.z,s.x,s.y,s.z,tint,false,material,Vector3(0,angle,0))

func _cyl(k, p: Vector3, dia: float, h: float, tint: String, material: int, rotation := Vector3.ZERO) -> void:
	k.cyl(p.x,p.y,p.z,dia,h,tint,rotation,material)

func _tray(k, p: Vector3, width: float, depth: float, tint: String) -> void:
	_box(k,p+Vector3(0,.012,0),Vector3(width,.024,depth),tint,11)
	for side in [-1,1]:
		_box(k,p+Vector3(side*(width*.5-.009),.037,0),Vector3(.018,.05,depth),tint,11)
		_box(k,p+Vector3(0,.038,side*(depth*.5-.01)),Vector3(width-.039,.045,.02),tint,11)

func _setup(place: Node3D, id: int, width: float, depth: float, row: Dictionary) -> void:
	var cafe := id in [0,11]
	var textile := id in [2,13]
	var base := Vector3(width*.5-2.33,1.011,-2.66)
	var office := base + Vector3(.683,0,-.204)
	var upgrade := base + Vector3(.64,0,.195)
	if cafe:
		base = Vector3(.620,1.030,-depth*.58+.270)
		office = Vector3(.303,1.030,-depth*.58-.363)
		upgrade = Vector3(1.227,1.167,-depth+.291)
	elif textile:
		base = Vector3(-3.682,.870,-4.098)
		office = Vector3(width*.5-2.76,.822,-depth+1.355)
		upgrade = Vector3(width*.5-1.57,.822,-depth+1.555)

	var tray_group := _group(place,"ServiceTray")
	var tray_tint := "627469" if cafe else ("68584c" if textile else "766b58")
	_tray(tray_group[1],base,.36 if textile else .77,.205 if textile else .336,tray_tint)
	_seal(tray_group).show()
	for n in range(STOCK_LIMITS.size()):
		var stock := _group(place,"Stock%d" % (n+1))
		_merchandise(stock[1],base,id,n)
		row.stock.append(_seal(stock))
		if textile:
			var raw := _group(place,"Fabric%d" % (n+1))
			_fabric_roll(raw[1],Vector3(-3.885+.160*n,.870,-4.714),n,id)
			row.fabric.append(_seal(raw))
	for n in range(STAFF_LIMITS.size()):
		var task := _group(place,"Staff%d" % (n+1))
		_task_card(task[1],office+Vector3(n*.103,0,0),n)
		row.staff.append(_seal(task))
	var mgr := _group(place,"Manager")
	_manager_folder(mgr[1],office+Vector3(.084,0,.154))
	row["manager"] = _seal(mgr)
	for n in 2:
		var station := _group(place,"Tier%d" % (n+1))
		_workstation(station[1],upgrade,id,n+1)
		row.tier.append(_seal(station))

func _merchandise(k, base: Vector3, id: int, i: int) -> void:
	var p := base + Vector3((i-1)*.215,.024,0)
	match id:
		0: # Lime Club: fibre takeaway tub with lid and kraft wrap.
			_cyl(k,p+Vector3(0,.052,0),.132,.104,PAPER,16)
			_cyl(k,p+Vector3(0,.109,0),.146,.023,IVORY,16)
			_cyl(k,p+Vector3(0,.067,0),.136,.028,"728264",16)
		11: # Pearl: a dispatch bottle sealed for cold-counter service.
			_cyl(k,p+Vector3(0,.088,0),.102,.176,"827b55",0)
			_cyl(k,p+Vector3(0,.179,0),.068,.037,STEEL,11)
			_cyl(k,p+Vector3(0,.074,0),.106,.044,"d4c8b2",16)
		1: # Mango: two sizes of carton with folded, colored tops.
			var h := .112 if i==1 else .147
			var c: String = ["bc8e53","a9a06a","ac7e66"][i]
			_box(k,p+Vector3(0,h*.5,0),Vector3(.126,h,.105),c,16)
			_box(k,p+Vector3(0,h+.005,-.018),Vector3(.119,.016,.073),IVORY,16)
			_box(k,p+Vector3(.026,h+.021,-.022),Vector3(.034,.016,.033),STEEL,11)
			_box(k,p+Vector3(0,h*.43,.054),Vector3(.084,.038,.005),IVORY,16)
		12: # Portico: solid boxed gifts in three muted materials.
			var c: String = ["718a7c","a58976","8b7a92"][i]
			_box(k,p+Vector3(0,.066,0),Vector3(.146,.132,.135),c,16)
			_box(k,p+Vector3(0,.134,0),Vector3(.159,.029,.151),c,16)
			_box(k,p+Vector3(0,.084,.078),Vector3(.019,.157,.010),IVORY,10)
			_box(k,p+Vector3(0,.151,0),Vector3(.016,.006,.154),IVORY,10)
		2,13: # Finished output, stacked on a shallow padded tray.
			p=base+Vector3(0,.024+i*.059,0)
			var c: String = THREADS[(i+(1 if id==13 else 0))%THREADS.size()]
			_box(k,p+Vector3(0,.029,0),Vector3(.294,.058,.150),c,10,.020*(i-1))
			_box(k,p+Vector3(0,.031,.074),Vector3(.260,.011,.008),Color(c).darkened(.20).to_html(false),10)

func _fabric_roll(k, p: Vector3, i: int, id: int) -> void:
	var c: String = THREADS[(i+(1 if id==13 else 0))%THREADS.size()]
	var axis := Vector3(PI*.5,0,0)
	_cyl(k,p+Vector3(0,.066,0),.132,.352,c,10,axis)
	_cyl(k,p+Vector3(0,.066,.178),.105,.012,IVORY,16,axis)
	_cyl(k,p+Vector3(0,.066,.186),.047,.011,INK,16,axis)
	_cyl(k,p+Vector3(0,.066,.077),.134,.028,IVORY,10,axis)

func _task_card(k, p: Vector3, i: int) -> void:
	var angle := (i-1)*.07
	_box(k,p+Vector3(0,.011,0),Vector3(.074,.021,.089),PAPER,16,angle)
	_box(k,p+Vector3(0,.024,0),Vector3(.064,.008,.077),IVORY,16,angle)
	_box(k,p+Vector3(0,.030,-.023),Vector3(.037,.010,.018),STEEL,11,angle)

func _manager_folder(k, p: Vector3) -> void:
	_box(k,p+Vector3(0,.015,0),Vector3(.218,.027,.155),"678176",10,-.05)
	_box(k,p+Vector3(.014,.029,0),Vector3(.180,.010,.121),IVORY,16,-.05)
	_box(k,p+Vector3(-.076,.039,-.024),Vector3(.040,.016,.063),STEEL,11,-.05)

func _workstation(k, p: Vector3, id: int, tier: int) -> void:
	var advanced := tier==2
	var cafe := id in [0,11]
	var textile := id in [2,13]
	if cafe:
		# A shallow service ledge: tier I divided utensil caddy, tier II
		# sealed supply case. Clears the till, display, and coffee equipment.
		_tray(k,p,.222,.124,STEEL)
		if advanced:
			_box(k,p+Vector3(0,.102,-.004),Vector3(.181,.157,.105),"8b9082",11)
			_box(k,p+Vector3(0,.188,-.004),Vector3(.193,.022,.115),STEEL,11)
			_box(k,p+Vector3(0,.191,.035),Vector3(.080,.020,.024),INK,11)
			_box(k,p+Vector3(0,.104,.050),Vector3(.171,.037,.011),IVORY,16)
		else:
			for x in [-.050,.050]:
				_cyl(k,p+Vector3(x,.071,0),.091,.094,IVORY,0)
				_cyl(k,p+Vector3(x,.118,0),.094,.014,INK,11)
	elif textile:
		# Textile work kits on the existing back desk, not loose on the aisle.
		_box(k,p+Vector3(0,.018,0),Vector3(.345,.036,.191),STEEL,11)
		if advanced:
			_box(k,p+Vector3(.096,.115,0),Vector3(.080,.208,.126),STEEL,11)
			_box(k,p+Vector3(.000,.207,-.012),Vector3(.248,.056,.118),"a4aa9b",11)
			_cyl(k,p+Vector3(-.098,.150,0),.027,.063,INK,11)
			_box(k,p+Vector3(-.085,.045,.022),Vector3(.146,.019,.117),IVORY,10)
		else:
			for x in [-.09,.09]:
				_cyl(k,p+Vector3(x,.086,0),.077,.104,"788b77",10)
				_cyl(k,p+Vector3(x,.137,0),.089,.017,IVORY,16)
	else:
		# Packing bench: stacked folded wrapping vs tier-two tape dispenser.
		_box(k,p+Vector3(0,.012,0),Vector3(.253,.024,.170),PAPER,16)
		if advanced:
			_box(k,p+Vector3(0,.052,0),Vector3(.196,.065,.124),STEEL,11)
			_cyl(k,p+Vector3(-.030,.112,0),.092,.093,IVORY,16,Vector3(0,0,PI*.5))
			_box(k,p+Vector3(.07,.092,0),Vector3(.048,.024,.090),INK,11)
		else:
			_box(k,p+Vector3(0,.041,0),Vector3(.211,.041,.131),IVORY,16)

func _band(value: int, limits: Array) -> int:
	var n := 0
	for bound in limits:
		if value >= bound:
			n += 1
	return n

## Call after shop state changes, including load and manager ticks. Quantized
## shelf quantities are visual bands (0, 1–4, 5–9, 10+), never save data.
func refresh(stores: Dictionary) -> void:
	for id in _shops:
		var row: Dictionary = _shops[id]
		var store: Dictionary = stores.get(str(id),{})
		var display_open := bool(store.get("open",false)) and not bool(store.get("paused",false))
		var key := [
			not store.is_empty(),
			_band(int(store.get("stock",0)),STOCK_LIMITS),
			_band(int(store.get("fabric",0)),STOCK_LIMITS),
			_band(int(store.get("staff",0)),STAFF_LIMITS) if display_open else 0,
			bool(store.get("manager",false)) and int(store.get("staff",0))>0 and display_open,
			clampi(int(store.get("level",0)),0,2),
		]
		if row.state==key:
			continue
		row.state = key
		row.root.visible = key[0]
		for j in row.stock.size():
			row.stock[j].visible = j<key[1]
		for j in row.fabric.size():
			row.fabric[j].visible = j<key[2]
		for j in row.staff.size():
			row.staff[j].visible = j<key[3]
		row.manager.visible = key[4]
		for j in row.tier.size():
			row.tier[j].visible = (j+1)==key[5]
