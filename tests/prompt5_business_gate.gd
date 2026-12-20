extends SceneTree
## Independently run each mode in a new Godot process; never touches live saves.
## P5_QA_DATA and XDG_DATA_HOME must name the same freshly created absolute directory.
const Ledger=preload("res://src/ledger.gd")
const PINS={
	"src/ride.gd":"a82bb237ef65d19fdce0d1981c0a3d593ef839547516010db101d34399c94fc8",
	"src/walker.gd":"940c0b247a267ac565f509d3ff011b7868a7a3e0ba4f2e51984b6d502855872e",
	"assets/locals.glb":"1ae9b1460968e8be9fff90e9edb76ce34db0c0062d8d44a2887fe5b4f2e89ad5",
	"assets/architecture.glb":"9b8f9d8dbaf6fa8b9aabc481d96b299603b59eea3a47a87f5e4347c90d8a4b93",
}
var checks:=0
var failures:Array[String]=[]
var group:={}
var metrics:={}
var base_path=""
var candidate_file=""
var expected_file=""
var expected_sha=""
var phase=""
var game

func _initialize():
	call_deferred("run")

func run():
	var data:=OS.get_environment("P5_QA_DATA").simplify_path()
	var user_dir:=OS.get_user_data_dir().simplify_path()
	if data=="" or not data.is_absolute_path() or not user_dir.begins_with(data+"/"):
		printerr("QA aborted: must use an isolated P5_QA_DATA and XDG_DATA_HOME.")
		quit(2)
		return
	var box:=data.path_join("business-test")
	DirAccess.make_dir_recursive_absolute(box)
	base_path=box.path_join("legacy.json")
	candidate_file=box.path_join("checkpoint.json")
	expected_file=box.path_join("expected.json")
	expected_sha=box.path_join("expected.sha256")
	var argv:=OS.get_cmdline_user_args()
	phase=argv[0] if argv.size()==1 else ""
	match phase:
		"--prepare-v1":prepare_v1()
		"--exercise-p5":exercise()
		"--reload-p5":reload()
		"--world-p5":await world()
		_:
			printerr("Choose --prepare-v1, --exercise-p5, --reload-p5, or --world-p5.")
			quit(2)
			return
	print("HOTSO_P5_METRICS ",JSON.stringify(metrics))
	print("HOTSO_P5_PHASE ",phase," CHECKS ",checks," FAILURES ",JSON.stringify(failures))
	if is_instance_valid(game):await game.shutdown(0 if failures.is_empty() else 1)
	else:quit(0 if failures.is_empty() else 1)

func expect(ok:bool,label:String):
	checks+=1
	if not ok:failures.append(label)

func json_write(path:String,payload:Variant)->bool:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify(payload))
	f.close()
	return true

func legacy()->Dictionary:
	return {
		"version":1,"cash":24000,"name":"Inés","brand":"Bay & Reed","logo":3,"color":4,"rep":32,
		"day":17,"minute":1410,"weather":1,"permits":true,
		"stores":{
			"1":{"name":"Bay Market","tenure":"Lease","open":true,"stock":1,"fabric":0,"level":1,"staff":1,"manager":true,"sales":1200,"cost":400,"units":50,"paused":false},
			"2":{"name":"Bay Tailors","tenure":"Owned","open":false,"stock":6,"fabric":10,"level":1,"staff":0,"manager":false,"sales":350,"cost":250,"units":12,"paused":false},
		},
		"homes":{"6":1},"rides":["Roadster","Launch"],"wardrobe":["watch"],"hq":1,"job":0,"jobs":4,
		"base":6,"look":[4,2,3,1,4,2,1,3],"clock":2.75
	}

func prepare_v1():
	var original:=legacy()
	expect(json_write(base_path,original),"frozen synthetic legacy fixture")
	var p:=Ledger.new()
	expect(p.restore(base_path),"legacy file reload before changes")
	expect(JSON.stringify(original)==JSON.stringify(p.state),"legacy file all counters, appearance and active delivery")
	expect(p.state.look==original.look and p.state.rides==original.rides,"wardrobe identities and acquired vehicle IDs")
	metrics["legacy_sha256"]=FileAccess.get_sha256(base_path)
	metrics["legacy_cash"]=p.state.cash

func fresh()->RefCounted:
	return Ledger.new()

func blocked(l,site,action,label):
	var was:=JSON.stringify(l.state)
	var result:String=l.transact(site,action)
	expect(not result.is_empty() and result!="Saved","rejection message "+label)
	expect(was==JSON.stringify(l.state),"atomic reject "+label)

func preserves(old:Dictionary,updated:Dictionary,place:String):
	for key in old:
		expect(updated.has(key),"preserved key "+place+" "+str(key))
		if not updated.has(key):continue
		if old[key] is Dictionary and updated[key] is Dictionary:preserves(old[key],updated[key],place+"."+str(key))
		else:expect(JSON.stringify(updated[key])==JSON.stringify(old[key]),"preserved value "+place+" "+str(key))

func mark_check(l,i,label):
	var r:Dictionary=l.report(i)
	expect(not r.is_empty(),"present report "+label)
	if r.is_empty():return {}
	var breakdown:Dictionary=r.get("costs",{})
	var sum:=0
	for k in ["supplies","rent","wages","overhead","hiring","upgrades","preparation","legacy"]:
		expect(breakdown.has(k) and int(breakdown.get(k,-1))>=0,"report category "+label+" "+k)
		sum+=int(breakdown.get(k,0))
	expect(sum==r.cost,"cost sum equals operating costs "+label)
	expect(r.profit==r.sales-r.cost and r.cashflow==r.profit-r.capital,"business profit and cashflow reconciliation "+label)
	return r

func retail():
	var l=fresh()
	expect(l.report(1).is_empty(),"no fake report for unowned shop")
	blocked(l,1,"open","no premises")
	blocked(l,1,"rent","unfunded lease")
	blocked(l,999,"rent","unknown site")
	blocked(l,5,"rent","home cannot be a business")
	blocked(l,12,"buy","bridge locked")
	blocked(l,4,"deliver","no parcel assigned")
	l.state.cash=3000
	expect(l.transact(1,"rent")=="Saved" and l.state.cash==2890,"retail lease deposit")
	expect(l.shop(1).tenure=="Lease" and not l.shop(1).open,"one stable branch acquired closed")
	expect(l.report(1).capital==110 and l.report(1).cost==0,"lease capital deposit separate")
	blocked(l,1,"rent","duplicate rent")
	blocked(l,1,"prep","retail not café")
	blocked(l,1,"make","retail cannot make apparel")
	blocked(l,1,"manager","employee required")
	expect(l.transact(1,"open")=="Saved","open local retail")
	blocked(l,1,"open","cannot re-open")
	expect(l.transact(1,"stock")=="Saved" and l.shop(1).stock==10,"buy ten retail units")
	var cash:int=l.state.cash
	l.tick(1)
	expect(l.shop(1).units==1 and l.shop(1).stock==9 and l.state.cash==cash+8,"manual counter one sale, exactly $3 fees")
	cash=l.state.cash
	l.tick(-1)
	expect(l.shop(1).units==1 and l.state.cash==cash-2,"unattended no manager only lease fee; zero sales")
	expect(l.transact(1,"hire")=="Saved" and l.report(1).costs.hiring==25,"one-time staff hire")
	expect(l.transact(1,"manager")=="Saved" and l.shop(1).manager,"manager flag")
	l.shop(1).stock=2
	l.shop(1).fabric=0
	cash=l.state.cash
	l.tick(-1)
	expect(l.shop(1).stock==10 and l.shop(1).units==3,"unattended auto-reorder, two retail sales")
	expect(l.state.cash==cash-16,"manager fee 8 + restock 30 - sales 22")
	var r=mark_check(l,1,"retail")
	expect(r.costs.supplies==60 and r.costs.rent==6 and r.costs.wages==5,"categorized retail stock/rent/wages")
	expect(r.costs.overhead==2 and r.costs.hiring==25,"split base/manager fees and hire costs")
	var existing:=JSON.stringify(l.shop(1))
	expect(l.transact(1,"buy")=="Freehold purchased" and l.shop(1).tenure=="Owned","lease converts to freehold")
	var previous:Dictionary=JSON.parse_string(existing)
	previous.erase("tenure")
	previous.erase("capital")
	previous.erase("recent")
	previous.erase("daily")
	# Explicit checks avoid coupling to optional accounting container keys.
	for k in ["stock","fabric","sales","units","cost","staff","manager","level","open","name"]:
		expect(l.shop(1)[k]==previous[k],"conversion retains "+k)
	expect(l.report(1).capital==860,"capital tracks lease deposit plus conversion")
	expect(l.transact(1,"fire")=="Saved" and not l.shop(1).manager,"last employee dismissal clears manager")
	expect(l.transact(1,"close")=="Saved","manual close")
	var closed:=JSON.stringify(l.shop(1))
	l.tick(1)
	expect(closed==JSON.stringify(l.shop(1)),"no closed-shop stock/cost/sale tick")
	metrics["retail"]={"sales":r.sales,"cost":r.cost,"profit":r.profit,"units":r.units}

func cafe():
	var l=fresh()
	l.state.cash=2000
	for action in ["rent","open","stock"]:
		expect(l.transact(0,action)=="Saved","cafe "+action)
	var cash:int=l.state.cash
	expect(l.transact(0,"prep")=="Saved","manual café kitchen batch")
	var r:Dictionary=l.report(0)
	expect(r.stock==5 and r.ready==5 and l.state.cash==cash-10,"five prepared servings consume raw supplies and $10")
	expect(r.costs.preparation==10 and r.prepared_price==r.price+6,"recipe economics")
	cash=l.state.cash
	l.tick(0)
	r=l.report(0)
	expect(r.stock==5 and r.ready==4 and r.prepared_units==1 and r.units==1,"prepared-first service, not double-sale")
	expect(r.sales==20 and l.state.cash==cash+17,"one premium serving with $3 fees")
	expect(l.transact(0,"hire")=="Saved" and l.transact(0,"manager")=="Saved","cafe manager activated")
	for i in 16:l.tick(-1)
	r=mark_check(l,0,"cafe")
	expect(r.units>15 and r.prepared_units>5 and r.costs.preparation>10,"manager replenishes and prepares offsite after manual recipe")
	expect(r.stock>=0 and r.ready>=0 and r.fabric==0,"cafe stock domains")
	metrics["cafe"]={"sales":r.sales,"cost":r.cost,"profit":r.profit,"units":r.units,"prepared_units":r.prepared_units}

func apparel():
	var l=fresh()
	l.state.cash=3000
	for action in ["buy","open","stock"]:
		expect(l.transact(2,action)=="Saved","apparel "+action)
	expect(l.shop(2).stock==0 and l.shop(2).fabric==10,"apparel does not sell input fabric")
	l.tick(2)
	expect(l.shop(2).units==0 and l.shop(2).fabric==10,"manual raw fabric cannot be sold")
	blocked(l,2,"prep","apparel not café")
	expect(l.transact(2,"make")=="Saved" and l.shop(2).stock==10 and l.shop(2).fabric==0,"make converts once")
	blocked(l,2,"make","no duplicate sewing")
	l.tick(2)
	expect(l.shop(2).units==1 and l.shop(2).sales==23,"one appropriate apparel retail unit")
	for action in ["hire","manager"]:
		expect(l.transact(2,action)=="Saved","apparel "+action)
	for i in 7:l.tick(-1)
	var r=mark_check(l,2,"apparel")
	expect(r.stock>=0 and r.fabric==0 and r.units>=15,"unattended sewing and reorder, no input sold")
	expect(r.costs.supplies>=120 and r.costs.wages==35,"manager supply purchase and steady wages")
	metrics["apparel"]={"sales":r.sales,"cost":r.cost,"profit":r.profit,"units":r.units}

func boundaries():
	var l=fresh()
	l.state.cash=2200
	expect(l.transact(4,"pickup").contains("Mango") and l.state.job==1,"original first parcel")
	blocked(l,4,"pickup","duplicate parcel")
	blocked(l,2,"deliver","wrong parcel destination")
	var cash:int=l.state.cash
	expect(l.transact(1,"deliver").contains("+$165") and l.state.cash==cash+165 and l.state.jobs==1 and l.state.job==-1,"exact delivery credit")
	blocked(l,1,"deliver","duplicate payment")
	blocked(l,-1,"rent","negative location ID")
	for id in [0,1]:
		for a in ["rent","open","stock"]:expect(l.transact(id,a)=="Saved","unlock preparation "+str(id)+" "+a)
	l.state.rep=19
	expect(not l.state.permits,"permit not granted at 19")
	l.tick(1)
	expect(l.state.rep==20 and l.state.permits,"existing two branches/20 reputation gate")
	blocked(l,999,"buy","invalid location after unlocking bridge")
	l.shop(1).stock=1
	l.state.cash=0
	var u:int=l.shop(1).units
	l.tick(1)
	expect(l.state.cash==0 and l.shop(1).stock==1 and l.shop(1).units==u and l.shop(1).paused,"never charge/sell when fees fail")
	blocked(l,1,"upgrade","unfunded upgrade")
	blocked(l,1,"stock","unfunded stock")
	metrics["permit_clock"]=l.state.minute

func exercise():
	for path in PINS:
		expect(FileAccess.get_sha256("res://"+path)==PINS[path],"untouched existing world/character asset "+path)
	var l=fresh()
	if not l.has_method("report") or not l.has_method("rename_business"):
		expect(false,"Prompt 5 implementation unavailable")
		return
	if not l.restore(base_path):
		expect(false,"load prior exact v1 profile")
		return
	preserves(legacy(),l.state,"legacy")
	var before:=JSON.stringify(l.state)
	var v1_report:Dictionary=mark_check(l,1,"legacy branch")
	expect(v1_report.costs.legacy==400 and v1_report.capital==0,"legacy total preserved without fabricated history")
	expect(JSON.stringify(l.state)==before,"inspect report does not migrate mutable state")
	v1_report.costs.legacy=0
	expect(l.report(1).costs.legacy==400,"legacy preview detached from state")
	var untouched_hash:=FileAccess.get_sha256(base_path)
	retail()
	cafe()
	apparel()
	boundaries()
	merge_milestones(l)
	expect(FileAccess.get_sha256(base_path)==untouched_hash,"legacy bytes never written")
	expect(l.save(candidate_file) and l.save(candidate_file),"two atomic replacements of throwaway profile")
	expect(not FileAccess.file_exists(candidate_file+".tmp"),"no stale tmp after replacement")
	expect(json_write(expected_file,l.state),"independent canonical snapshot after asserted actions")
	expect(json_write(expected_sha,{"old":untouched_hash,"new":FileAccess.get_sha256(candidate_file)}),"process handoff digests")
	metrics["v1_sha256"]=untouched_hash
	metrics["candidate_save_sha256"]=FileAccess.get_sha256(candidate_file)

func merge_milestones(l):
	var before:=JSON.stringify(l.state)
	expect(l.rename_business(0,"No store")!="Saved","unowned branch cannot rename")
	expect(before==JSON.stringify(l.state),"no rename mutation when unowned")
	for invalid in ["","+++++++++++++++++++++++++","A\nB","A\u0001B","A\u202eB"]:
		expect(l.rename_business(1,invalid)!="Saved","bounded valid branch-name input")
		expect(before==JSON.stringify(l.state),"invalid branch name atomic rejection")
	expect(l.rename_business(1,"++++++++++++++++++++++++")=="Saved","24-char accepted branch-name limit")
	expect(l.rename_business(1,"  Mercado d’Inés  ")=="Saved" and l.shop(1).name=="Mercado d’Inés","trimmed Unicode branch display name")
	expect(l.shop(2).name=="Bay Tailors" and l.state.brand=="Bay & Reed" and l.state.logo==3 and l.state.color==4,"branch name independent from brand/logo/color")
	expect(l.transact(11,"takeover")=="Saved" and l.shop(11).manager and l.shop(11).open,"Aurora café acquisition retains original business semantics")
	expect(l.report(11).capital==2650 and l.report(11).tenure=="Owned","acquisition price and title")
	expect(l.transact(11,"prep")=="Saved","acquired kitchen can prepare new servings")
	expect(l.transact(6,"decorate")=="Saved" and l.state.homes["6"]==2 and l.state.base==6,"existing bought property upgrade and base")
	expect(l.transact(10,"hq")=="Saved" and l.state.hq==2,"existing HQ expansion")
	l.state.monogram="BR2"
	expect(l.transact(3,"Yacht").contains("Marina") and l.state.rides==["Roadster","Launch","Yacht"],"purchased yacht keeps previously owned rides")
	expect(l.transact(2,"outfit")=="Saved" and l.state.wardrobe==["watch","outfit"] and l.state.look[7]==3,"existing wardrobe action compatibility")
	expect(l.state.job==0 and l.state.jobs==4,"active prior parcel preserved after business changes")
	expect(l.transact(0,"deliver").contains("+$165") and l.state.jobs==5,"old active parcel delivers at original destination")
	blocked(l,0,"deliver","resumed delivery cannot pay twice")
	for i in 8*48:l.tick(-1)
	var r:Dictionary=mark_check(l,11,"acquired café")
	expect(r.recent.size()==7,"bounded rolling seven-day operating history")
	if r.recent.size()>0:
		var original_sale:int=r.recent[0].sales
		r.recent[0].sales=-999
		expect(l.report(11).recent[0].sales==original_sale,"daily report is a detached copy")
		r=l.report(11)
	var day:=0
	for row in r.recent:
		expect(row.day>day and row.sales>=0 and row.cost>=0 and row.capital>=0 and row.units>=row.prepared_units,"chronological real trend data")
		day=row.day
	expect(l.state.day==25 and l.state.minute==1410,"deterministic calendar after eight 24h days")
	metrics["latest_day"]=l.state.day
	metrics["history_days"]=r.recent.size()
	metrics["resumed_prepared_units"]=r.prepared_units

func reload():
	var expected=JSON.parse_string(FileAccess.get_file_as_string(expected_file))
	var digests=JSON.parse_string(FileAccess.get_file_as_string(expected_sha))
	if not (expected is Dictionary) or not (digests is Dictionary):
		expect(false,"missing prior process evidence")
		return
	expect(FileAccess.get_sha256(base_path)==digests.old,"v1 frozen bytes across Godot processes")
	expect(FileAccess.get_sha256(candidate_file)==digests.new,"checkpoint exact on disk")
	var new=fresh()
	var restored:bool=new.restore(candidate_file)
	expect(restored,"actual fresh engine process load")
	if not restored:return
	expect(FileAccess.get_file_as_string(expected_file)==JSON.stringify(new.state),"exact full candidate progression across process save/reload")
	expect(new.state.hq==2 and new.state.homes["6"]==2 and new.state.look[6]==1 and new.state.job==-1 and new.state.jobs==5,"explicit user-critical values after reload")
	expect(new.shop(1).name=="Mercado d’Inés" and new.shop(11).manager and new.report(11).recent.size()==7,"branch/manager/history persisted")
	expect(new.state.get("monogram","")=="BR2" and new.state.brand=="Bay & Reed" and new.state.color==4,"custom monogram and original brand palette persist")
	var b:Dictionary=new.report(11)
	new.tick(-1)
	var r:Dictionary=mark_check(new,11,"reload manager cycle")
	expect(r.units>b.units and new.state.day==26 and new.state.minute==0,"manager automatically resumes after process restart and midnight")
	var snapshot:=JSON.stringify(new.state)
	var corrupt:=candidate_file.get_base_dir().path_join("broken.json")
	expect(json_write(corrupt,{"version":1,"stores":[]} ),"write malformed disposable fixture")
	expect(not new.restore(corrupt),"reject corrupted profile")
	expect(JSON.stringify(new.state)==snapshot,"failed restore never mutates current live state")
	var invalid_optional:Dictionary=expected.duplicate(true)
	invalid_optional.stores["11"].finance.costs.rent=-999
	var part:=candidate_file.get_base_dir().path_join("broken-option.json")
	expect(json_write(part,invalid_optional),"write malformed optional finance, valid core")
	var tolerant=fresh()
	expect(tolerant.restore(part),"malformed optional finance does not destroy old core save")
	var fixed:Dictionary=tolerant.report(11)
	expect(not fixed.is_empty() and fixed.costs.legacy==expected.stores["11"].cost and fixed.tenure=="Owned","discard corrupt sub-book, preserve original cash and ownership")
	expect(tolerant.state.cash==expected.cash and tolerant.shop(11).stock==expected.stores["11"].stock,"core progress survives optional corruption")
	metrics["checkpoint_sha256"]=FileAccess.get_sha256(candidate_file)
	metrics["reload_completed_units"]=r.units


func press(k:int,typed:int=0):
	var event:=InputEventKey.new()
	event.pressed=true
	event.keycode=k
	event.physical_keycode=k
	event.unicode=typed
	root.push_input(event,true)
	await process_frame

func choose(op:String)->bool:
	for i in game.actions.size():
		if game.actions[i][1]==op:
			game.cursor=i
			await press(KEY_ENTER)
			return true
	return false

func world():
	game=load("res://scenes/hotso.tscn").instantiate()
	root.add_child(game)
	game.QA=true
	game.set_physics_process(false)
	game.set_process(false)
	game.m.cash=8500
	game.m.job=-1
	game.m.permits=true
	game.m.hq=0
	game.m.name="Inez"
	for id in [0,1,2]:
		for a in ["rent","open","stock"]:
			expect(game.ledger.transact(id,a)=="Saved","world branch setup "+str(id)+" "+a)
	game.update_world()
	await physics_frame
	var cl:Transform3D=game.town.sites[0][2]
	game.body.position=cl*Vector3(0.,.04,1.45)
	await physics_frame
	var previous:Vector3=game.body.position
	await press(KEY_E)
	expect(game.mode=="site" and game.focus_id==0,"real key E from Lime entrance enters branch panel")
	expect(await choose("prep"),"Cafe panel exposes preparation via keyboard")
	expect(game.ledger.report(0).ready==5,"world panel charged/produced exactly five servings")
	expect(await choose("store") and game.editing=="store","world branch editor opened by key")
	for ch in "Lime Press":
		await press(KEY_NONE,ch.unicode_at(0))
	await press(KEY_ENTER)
	expect(game.ledger.shop(0).name=="Lime Press" and game.editing=="","world keyboard branch rename applied")
	var sign:Label3D=game.town.signs[0]
	expect("Lime Press" in sign.text or "LIME PRESS" in sign.text,"world signage gets actual branch name")
	await press(KEY_ESCAPE)
	expect(game.mode=="play","site can exit by keyboard")
	await press(KEY_B)
	expect(game.mode=="portfolio","business network hotkey")
	expect(await choose("monogram") and game.editing=="monogram","custom monogram editor on real network menu")
	for ch in "br2x":
		await press(KEY_NONE,ch.unicode_at(0))
	await press(KEY_ENTER)
	expect(game.m.get("monogram","")=="BR2","typed monogram uppercases and caps at three")
	expect(await choose("logo") and not game.m.has("monogram"),"preset logo clears custom override")
	expect(await choose("shop:0") and game.mode=="report","owned branch read-only report before HQ")
	expect(game.body.position.is_equal_approx(previous),"read-only report does not teleport or change movement state")
	expect(await choose("track:0") and game.guide==0 and game.mode=="play","track branch preserves world movement")
	await press(KEY_B)
	expect(await choose("nav:properties") and game.mode=="properties","Homes/Transport/HQ overview accessible")
	await press(KEY_ESCAPE)
	expect(game.mode=="portfolio","properties back to network")
	expect(await choose("nav:expansion") and game.mode=="expansion","eligible new branches discoverable")
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	expect(game.mode=="play","business screens return to the actual world")
	game.set_physics_process(true)
	game.yaw=PI
	game.test_dir=Vector2.UP
	var start:Vector3=game.body.position
	for frame in 35:await physics_frame
	game.test_dir=Vector2.ZERO
	game.set_physics_process(false)
	var delta:float=game.body.position.distance_to(start)
	expect(delta>.25,"real movement resumes after business panels")
	metrics["movement_after_business_m"]=delta
