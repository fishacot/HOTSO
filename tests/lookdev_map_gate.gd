extends "res://tests/prompt5_scene_regression.gd"
## Independent structural coverage and real weather/physics. Not a viewport screenshot.
## Run with a dedicated XDG_DATA_HOME=P4_QA_DATA and -- --night-candidate for a final comparison.
const BUSINESS_PINS={
	"src/ledger.gd":"6bc3d367f63307083194e4866e78b7756c16061e4b9e1eca00039ba7cfc3cbce",
	"src/hud.gd":"2667f754d93c1b9e919f043cf9a6ee4ecb2a14c4bd147734bbf4695e3def5c19",
	"src/business_ui.gd":"67b0736c898babf8474a09f0bb1bc22572c63d04ed080ddf77b0cc91394fbb55",
}
const SHADER_CONTRACT={
	"paint":["evening","wet","masks"],
	"glass":["evening","masks"],
	"sky":["night","sunset","overcast"],
	"water":["dusk","power","wake","beam"],
	"cast":["swatch"],
	"barrier":["masks","enamel"],
}
const OUTDOOR={
	"sol_frontages":Vector3(0.,1.,-4.1),
	"sol_homes":Vector3(-27.,1.,17.),
	"sol_service":Vector3(28.,1.,12.),
	"sol_west_marine":Vector3(-54.,.2,0.),
	"sol_beach":Vector3(0.,1.,-41.4),
	"bridge_west":Vector3(50.,1.,0.),
	"bridge_span":Vector3(91.,1.,0.),
	"bridge_east":Vector3(113.,1.,0.),
	"azure_storefronts":Vector3(153.,1.,-5.),
	"azure_homes":Vector3(164.,1.,24.),
	"azure_plaza":Vector3(152.,1.,8.),
	"azure_hall_front":Vector3(150.,1.,-6.),
	"azure_north_coast":Vector3(152.,1.,42.5),
	"azure_ocean_edge":Vector3(194.,1.,16.),
	"cove_water":Vector3(-75.,-.7,20.),
}
const WEATHER_CASES=[
	["clear_day",720,0,-1],
	["golden",1080,0,-1],
	["night",1380,0,-1],
	["cloudy_day",720,1,-1],
	["rain_day",720,2,-1],
	["rain_night",1380,2,-1],
	["rain_indoors",1080,2,0],
]
const BASE_FRONTAGES=[193,395,245,169,200,400,215,390,156,139,174,153,305,173,140,139]
const BASE_ROOM=[370,787,455,618,730,269,287,267,191,778,507,402,500,469,222,244]
const BASE_OUTDOOR={
	"sol_frontages":1366,"sol_homes":1260,"sol_service":402,"sol_west_marine":217,"sol_beach":716,
	"bridge_west":238,"bridge_span":79,"bridge_east":261,"azure_storefronts":597,"azure_homes":452,
	"azure_plaza":306,"azure_hall_front":599,"azure_north_coast":225,"azure_ocean_edge":114,"cove_water":0,
}
const CANONICAL_LABELS=["WEST MARINA","AZURE","CUT   /   SEW","DIRECTOR"]
var final_candidate:=false

func run():
	var allowed:=OS.get_environment("P4_QA_DATA").simplify_path()
	if allowed.is_empty() or not allowed.is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(allowed+"/"):
		printerr("Use fresh private XDG_DATA_HOME=P4_QA_DATA; refused real profile.")
		quit(2)
		return
	final_candidate="--night-candidate" in OS.get_cmdline_user_args()
	# Do not run the older geometry-growth expectancy on the unchanged baseline.
	for path in SOURCE_PINS:
		if path in ["src/main.gd","src/ride.gd"]:continue
		check(FileAccess.get_sha256("res://"+path)==BUSINESS_PINS.get(path,SOURCE_PINS[path]),"unchanged source "+path)
	for path in BUSINESS_PINS:check(FileAccess.get_sha256("res://"+path)==BUSINESS_PINS[path],"business HUD/ledger source preserved "+path)
	var ride:=FileAccess.get_file_as_string("res://src/ride.gd").replace("\r\n","\n")
	var paint_begin:=ride.find("const SURFACE_SHADER")
	var paint_end:=ride.find("static var vehicle_surface")
	check(paint_begin>0 and ride.left(paint_begin).sha256_text()=="8b5dbbb2d4052c6a5fe0b3d10ec2b10b8c253e771f48dd17cb49d2719e6c708a","vehicle IDs, types, fit, seats, pads and material class IDs preserved")
	check(paint_end>paint_begin and ride.substr(paint_end).sha256_text()=="fea1e51413e90bd1f7ebde37e5d6f280d5d79b28c8d6cc07407ec1ae8415d1fc","vehicle gameplay/build/drive and collision source unchanged; visual shader exempt")
	var main:=FileAccess.get_file_as_string("res://src/main.gd").replace("\r\n","\n")
	for label in MOVEMENT_PINS:
		var p:Array=MOVEMENT_PINS[label]
		var start:=main.find(p[0])
		var end:=main.find(p[1],start+1)
		check(start>=0 and end>start and main.substr(start,end-start).sha256_text()==p[2],label)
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
	collisions()
	shaders()
	geometry()
	map_sites()
	label_contract()
	weather_contract()
	business_and_routes()
	print("HOTSO_LOOKDEV_METRICS ",JSON.stringify(metrics))
	print("HOTSO_LOOKDEV_CHECKS ",checks," FAILURES ",JSON.stringify(errors))
	await game.shutdown(0 if errors.is_empty() else 1)

func shaders():
	var all:={}
	for name in SHADER_CONTRACT:
		var source:=FileAccess.get_file_as_string("res://assets/"+name+".gdshader")
		var signature=[]
		for raw in source.split("\n"):
			var line:=raw.strip_edges()
			if line.begins_with("uniform "):
				signature.append(line.rstrip(";"))
		for uniform in SHADER_CONTRACT[name]:
			var matched:=false
			for l in signature:
				if (" "+uniform+" " in l or l.ends_with(" "+uniform) or " "+uniform+"[" in l or " "+uniform+"=" in l):matched=true
			check(matched,"shader preserves "+name+"."+uniform)
		if name in ["paint","glass","barrier"]:
			check("repeat_enable" in source and "mipmap" in source,"shader uses wrap+mips "+name)
		all[name]={"sha256":source.sha256_text(),"uniforms":signature}
	metrics["shader_contracts"]=all

func map_sites():
	var by_site={}
	var worlds={}
	var land_recipe=0
	var total_mesh=game.town.emitted.size()
	for recipe in game.town.emitted:
		if recipe[0]!=4:land_recipe+=1
	for id in game.town.sites.size():
		var s=game.town.sites[id]
		var inv:Transform3D=s[2].affine_inverse()
		var count_inside:=0
		var count_at_face:=0
		for row in game.town.emitted:
			if row[0]==4:continue
			var q:Vector3=inv*row[1].origin
			if absf(q.x)<s[3]*.5-.1 and q.z<-.26 and q.z> -s[4]+.26 and q.y>=0. and q.y<2.95:count_inside+=1
			if absf(q.x)<=s[3]*.5+.75 and q.z>=-.26 and q.z<=4.2 and q.y>=0. and q.y<5.5:count_at_face+=1
		check(count_inside>=3 and count_at_face>=4,"actual room/entry geometry "+str(id))
		by_site[str(id)]={"name":s[0],"room_count":count_inside,"frontage_count":count_at_face}
	for name in OUTDOOR:
		var at:Vector3=OUTDOOR[name]
		var metal:=0
		var count:=0
		for row in game.town.emitted:
			var p:Vector3=row[1].origin
			if row[0]==4 or absf(p.x-at.x)>9. or absf(p.z-at.z)>9.:continue
			count+=1
			if roundi(row[2].a)==11:metal+=1
		var water_only:bool=name=="cove_water"
		check(count>=5 or water_only,"actual outdoor geometry "+name)
		worlds[name]=[count,metal]
	var lake:Material=game.town.sea
	var water_nodes=0
	for m in game.town.find_children("*","MeshInstance3D",true,false):
		if m.material_override==lake:
			water_nodes+=1
			check(m.mesh is PlaneMesh and m.mesh.size.x>=820. and m.mesh.size.y>=760.,"sea covers marina and both islands")
	check(water_nodes==1,"one authoritative water field")
	metrics["zones"]={"site_interiors_frontage":by_site,"outdoor_around_probe":worlds,"land_recipe":land_recipe,"submissions":total_mesh,"water_planes":water_nodes}
	if final_candidate:
		var counts={}
		for id in BASE_ROOM.size():
			var sample:Dictionary=by_site[str(id)]
			check(sample.room_count>=int(BASE_ROOM[id]*.70),"no unexplained removal of 30%+ from interior "+str(id))
			check(sample.frontage_count>=int(BASE_FRONTAGES[id]*.70),"no unexplained removal of 30%+ from street "+str(id))
			counts[str(id)]=[sample.room_count-BASE_ROOM[id],sample.frontage_count-BASE_FRONTAGES[id]]
		var outdoor_delta={}
		for name in OUTDOOR:
			var value:int=worlds[name][0]
			check(value>=int(BASE_OUTDOOR[name]*.70),"no unexplained removal of 30%+ from outdoor "+name)
			outdoor_delta[name]=value-BASE_OUTDOOR[name]
		metrics["geometry_count_delta_vs_prior"]={"site_rooms_and_frontages":counts,"outdoor":outdoor_delta}
	var backend=DisplayServer.get_name()
	metrics["viewport_backend"]={"display_server":backend,"method":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"adapter":RenderingServer.get_video_adapter_name(),"claim":"structural gate only, no screenshot generated" }

func label_contract():
	var labels:Array=game.town.find_children("*","Label3D",true,false)
	var info:=[]
	for l in labels:info.append([l.text,l.global_position,l.pixel_size,l.double_sided])
	for token in CANONICAL_LABELS:
		var seen:=false
		for l in labels:
			if token in l.text:seen=true
		check(seen,"existing world label "+token)
	for id in game.ledger.SHOPS:
		var l:Label3D=game.town.signs[id]
		var site:Transform3D=game.town.sites[id][2]
		var where:=site.affine_inverse()*l.global_position
		check(is_instance_valid(l) and l.text.length()>1 and where.z>.38 and where.y>3. and l.pixel_size>0.,"real storefront readable sign "+str(id))
	metrics["labels"]={"count":labels.size(),"closed_digest":digest(info)}
	check(labels.size()>=173,"did not remove original primary world labels")

func weather_contract():
	var tests={}
	for c in WEATHER_CASES:
		var name:String=c[0]
		game.m.minute=c[1]
		game.m.clock=0.
		game.m.weather=c[2]
		game.inside=c[3]
		game.atmosphere()
		var env=game.sun.environment
		var sky=env.sky.sky_material
		var wet=game.town.shader.get_shader_parameter("wet")
		check(game.rain.emitting==(c[2]==2 and c[3]<0),"rain correctly gated "+name)
		check(wet==(1. if c[2]==2 else 0.),"world wet shader connected "+name)
		check(sky.get_shader_parameter("overcast")==game.sun.clouds,"sky cloud control "+name)
		check(is_equal_approx(float(game.town.sea.get_shader_parameter("dusk")),game.sun.night),"water matches clock "+name)
		# In Godot depth fog density acts as alpha, unlike the original
		# exponential extinction density, so test the correct units.
		var depth_mode=env.fog_mode==Environment.FOG_MODE_DEPTH
		var bounded_fog:bool=(env.fog_density>=0. and env.fog_density<=.35 and env.fog_depth_begin>=9. and env.fog_depth_end>=145. and env.fog_depth_end>env.fog_depth_begin and env.fog_depth_curve>=.7) if depth_mode else (env.fog_density>=0. and env.fog_density<=.009)
		check(bounded_fog and env.tonemap_exposure>=.75 and env.tonemap_exposure<=1.5,"bounded fog and exposure "+name)
		var fog_samples:={}
		for meters in [8,44,150,200]:
			fog_samples[str(meters)]=alpha_at(env,meters)
		if depth_mode:
			check(fog_samples["8"]<=.01 and fog_samples["44"]<=.04,"depth-fog leaves local routes legible "+name)
			check(fog_samples["150"]<=.30 and fog_samples["200"]<=.36,"depth-fog limits distant skyline alpha "+name)
			check(fog_samples["150"]>fog_samples["44"] and fog_samples["200"]>=fog_samples["150"],"actual depth-fog progression "+name)
		var active:=0
		var shadows:=0
		for light in game.town.find_children("*","Light3D",true,false):
			if light.visible and light.light_energy>.005:
				active+=1
				if light.shadow_enabled:shadows+=1
		tests[name]={"keylight":game.sun.sun.light_energy,"sky_night":game.sun.night,"ambient":env.ambient_light_energy,"fog":env.fog_density,"fog_mode":"depth" if depth_mode else "exponential","fog_depth_begin":env.fog_depth_begin,"fog_depth_end":env.fog_depth_end,"fog_alpha_eye_height":fog_samples,"exposure":env.tonemap_exposure,"point_spot_count":active,"local_shadows":shadows,"rain_visible":game.rain.emitting,"wet":wet}
	check(tests.night.keylight<tests.clear_day.keylight*.7 and tests.night.sky_night>.90,"distinct day/night lighting values")
	check(tests.cloudy_day.keylight<tests.clear_day.keylight and tests.rain_day.keylight<=tests.cloudy_day.keylight,"proper weather shadows and contrast response")
	check(tests.night.point_spot_count>tests.clear_day.point_spot_count,"night fixtures actually light")
	metrics["seven_weather_conditions"]=tests

func alpha_at(env:Environment, meters:float)->float:
	# Official Godot 4.5.1 Forward+ fog_process(), fragment at camera height.
	# https://github.com/godotengine/godot/blob/4.5.1-stable/servers/rendering/renderer_rd/shaders/forward_clustered/scene_forward_clustered.glsl#L995-L1014
	if not env.fog_enabled:return 0.
	var alpha:float
	if env.fog_mode==Environment.FOG_MODE_DEPTH:
		alpha=pow(smoothstep(env.fog_depth_begin,env.fog_depth_end,meters),env.fog_depth_curve)*env.fog_density
	else:
		alpha=1.-exp(minf(0.,-meters*env.fog_density))
	if absf(env.fog_height_density)>=.0001:
		alpha=maxf(alpha,1.-exp(minf(0.,(1.7-env.fog_height)*env.fog_height_density)))
	return alpha

func business_and_routes():
	game.m.cash=100000
	game.m.minute=720
	game.m.weather=0
	game.m.permits=true
	for id in game.ledger.SHOPS:
		for action in ["buy","stock","hire","manager","upgrade","upgrade","open"]:
			check(game.ledger.transact(id,action)=="Saved","prepare runtime storefront "+str(id)+"/"+action)
	game.town.refresh()
	var facades=game.town.get_node_or_null("BusinessFrontages")
	check(facades!=null and facades.get_child_count()==6,"all six working branches in actual scene")
	for i in [0,1,2,11,12,13]:
		var loc:Transform3D=game.town.sites[i][2]
		walk_clear("branch approach "+str(i),[loc*Vector3(0,0,2.04),loc*Vector3(0,0,1.16)])
		check(game.town.signs[i].text.contains(game.ledger.shop(i).name.to_upper()),"dynamic owned sign "+str(i))
	# Gate normally has an independent collision-layer behavior. Restore
	# original unowned state before preserving the physical mesh fingerprint.
	game.m.permits=false
	game.town.refresh()
	collisions()
