extends SceneTree
const SRC = "res://scenes/hotso.tscn"
var game
var out: String
var iteration := 0
var errors: Array[String] = []
var selected: PackedStringArray
var motion_frames := 0

func _initialize() -> void:
	report.call_deferred()

func report() -> void:
	out = OS.get_environment("HOTSO_CAPTURE_DIR")
	var location := OS.get_environment("XDG_DATA_HOME")
	if out.is_empty() or not out.is_absolute_path() or not location.is_absolute_path() or not OS.get_user_data_dir().begins_with(location+"/") or DisplayServer.get_name()=="headless":
		printerr("Rendered capture requires a real window and an isolated XDG_DATA_HOME (Linux review harness).")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out)
	selected = OS.get_environment("HOTSO_CAPTURES").split(",",false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load(SRC).instantiate()
	root.add_child(game)
	game.QA = true
	game.transition("pause")
	game.shot_lock = true
	game.ui.visible = false
	game.m.cash = 80000
	game.m.permits = true
	game.m.rides = game.ledger.RIDES.duplicate()
	for id in game.ledger.SHOPS:
		for action in ["buy","stock","hire","manager","upgrade","open"]:
			game.ledger.transact(id,action)
		if id in [0,11]: game.ledger.transact(id,"prep")
		if id in [2,13]: game.ledger.transact(id,"make")
	game.ledger.transact(10,"hq")
	game.update_world()
	game.traffic.transform=game.shuttle_pose(31.)
	game.model.blink_clock=5.
	game.model.rig.set_bone_pose_scale(game.model.eyes,Vector3.ONE)
	await process_frame
	print("HOTSO_NATIVE_DISPLAY ",DisplayServer.get_name()," ",
		RenderingServer.get_current_rendering_method()," ",RenderingServer.get_current_rendering_driver_name(),
		" | ",RenderingServer.get_video_adapter_name()," | ",root.size)
	await view("01_sol_day",Vector3(18,2.27,1.9),Vector3(-1,2.5,-7),780,0)
	await view("02_sol_rain",Vector3(18,2.27,1.9),Vector3(-1,2.5,-7),780,2)
	await view("03_sol_dusk",Vector3(-15,2.,3.),Vector3(2,2.6,-7),1110,0)
	await view("04_sol_night",Vector3(18,2.27,1.9),Vector3(-1,2.5,-7),1320,0)
	await site("05_mango_night",1,Vector3(.93,1.73,5.45),Vector3(0.,2.14,.0),1320,0)
	await site("06_lime_interior",0,Vector3(1.12,1.64,-.74),Vector3(-1.34,1.41,-4.9),1320,0,true)
	await site("07_reef_interior",2,Vector3(.34,1.67,-.74),Vector3(-2.,1.18,-4.74),960,0,true)
	await site("08_sol_home_overcast",8,Vector3(2.1,2.26,12.),Vector3(0.,3.11,.0),860,1)
	await view("09_industrial_day",Vector3(24.44,2.34,4.30),Vector3(33.2,3.19,13.73),790,0)
	await view("10_crossing_day",Vector3(46.5,3.7,3.3),Vector3(143.,7.0,-3.),770,0)
	await view("11_crossing_rain",Vector3(46.5,3.7,3.3),Vector3(143.,7.0,-3.),770,2)
	await view("12_azure_day",Vector3(146,2.1,8.),Vector3(150,5.,-10.),780,0)
	await view("13_azure_night",Vector3(146,2.1,8.),Vector3(150,5.,-10.),1320,0)
	await site("14_portico_night",12,Vector3(.58,1.76,5.7),Vector3(0.,2.19,0),1320,0)
	await site("15_pearl_interior",11,Vector3(.1,1.67,-.72),Vector3(-1.17,1.36,-5),1320,2,true)
	await site("16_kite_interior",13,Vector3(.66,1.69,-.82),Vector3(-1.66,1.24,-5.9),790,0,true)
	await site("17_azure_home_sunset",15,Vector3(2.1,2.28,12.),Vector3(0.,3.11,.0),1125,0)
	await view("18_motor_day",Vector3(23.,1.47,-3.1),Vector3(26.6,.76,-8.1),790,0)
	await view("19_marina_day",Vector3(-46.,2.8,1.),Vector3(-54.,.4,4.2),780,0)
	await view("20_marina_rain",Vector3(-46.,2.8,1.),Vector3(-54.,.4,4.2),1080,2)
	await view("21_marina_night",Vector3(-46.,2.8,1.),Vector3(-54.,.4,4.2),1340,0)
	await view("22_plaza_dusk",Vector3(149.,2.34,4.49),Vector3(145.,2.99,14.),1090,0)
	await site("23_hq_interior",10,Vector3(-.8,1.74,-1.),Vector3(-1.3,1.48,-8.5),1220,0,true)
	game.body.position=Vector3(3.,.03,1.8)
	game.body.rotation.y=.18
	var focus: Vector3 = game.body.position+Vector3.UP*1.45
	await view("24_char_day",focus+Vector3(1.12,.13,2.17),focus,790,0,-1,true)
	await view("25_char_night",focus+Vector3(1.12,.13,2.17),focus,1320,0,-1,true)
	await site("26_cove_kitchen",6,Vector3(2.10,1.65,-1.30),Vector3(4.29,1.04,-3.16),1040,1,true)
	await site("27_loft_kitchen",15,Vector3(.07,1.62,-6.90),Vector3(-.57,1.12,-9.22),1320,0,true)
	await site("28_garage_inside",3,Vector3(.30,1.62,-1.26),Vector3(4.72,1.16,-5.40),790,0,true)
	game.model.dress([2,5,1,4,1,2,1,2])
	game.model.anim.play("Idle")
	game.model.anim.seek(.43,true)
	game.model.anim.pause()
	await view("29_char_dark",focus+Vector3(2.38,.32,5.60),focus,1320,0,-1,true)
	await site("30_mango_glass",1,Vector3(-.59,1.71,4.33),Vector3(-.98,1.90,.05),813,0)
	await site("31_portico_glass",12,Vector3(1.99,1.75,5.1),Vector3(1.49,2.17,.0),1020,2)
	await site("32_azure_glass",10,Vector3(2.,1.76,6.5),Vector3(1.5,2.1,.0),1320,0)
	await site("33_mango_interior",1,Vector3(.45,1.67,-1.18),Vector3(-1.23,1.37,-5.8),812,0,true)
	await site("34_portico_interior",12,Vector3(.95,1.67,-1.25),Vector3(-1.06,1.36,-6.2),1330,0,true)
	await site("35_north_supply_interior",9,Vector3(0.0,1.68,-1.28),Vector3(1.8,1.35,-5.9),814,1,true)
	await site("36_pier_cargo_interior",4,Vector3(.34,1.63,-.79),Vector3(-.73,1.38,-6.85),835,0,true)
	await site("37_family_interior",5,Vector3(.95,1.68,-1.1),Vector3(-1.,1.4,-5.1),810,0,true)
	await site("38_bayview_interior",7,Vector3(.82,1.65,-.91),Vector3(1.72,1.27,-4.86),1075,1,true)
	await site("39_casa_coral_interior",8,Vector3(1.2,1.68,-.92),Vector3(.13,1.28,-5.1),1297,0,true)
	await site("40_marlin_interior",14,Vector3(.17,1.64,-1.03),Vector3(-.71,1.36,-6.5),1250,0,true)
	await view("41_crossing_night",Vector3(46.5,3.7,3.3),Vector3(143.,7.0,-3.),1320,0)
	await view("42_plaza_night",Vector3(149.,2.34,4.49),Vector3(145.,2.99,14.),1320,0)
	print("HOTSO_NATIVE_CAPTURES ",iteration," FAILURES ",JSON.stringify(errors))
	await game.shutdown(0 if errors.is_empty() else 1)

func site(name: String,id: int,eye: Vector3,aim: Vector3,minute: int,weather: int,indoor: bool=false) -> void:
	var t: Transform3D = game.town.sites[id][2]
	await view(name,t*eye,t*aim,minute,weather,id if indoor else -1)

func view(name: String,eye: Vector3,aim: Vector3,minute: int,weather: int,inside: int=-1,cast_view: bool=false) -> void:
	if not selected.is_empty() and name not in selected:return
	game.model.visible=cast_view
	game.m.minute=minute
	game.m.clock=0.
	game.m.weather=weather
	game.inside=inside
	game.cam.global_position=eye
	game.cam.look_at(aim)
	game.rain.global_position=eye+Vector3.UP*8.
	game.atmosphere()
	game.rain.visible=weather==2 and inside<0
	for frame in (7 if weather == 2 and inside < 0 else 4):
		await RenderingServer.frame_post_draw
	var viewport = root.get_texture().get_image()
	if not viewport or viewport.is_empty() or viewport.save_png(out.path_join(name+".png"))!=OK:
		errors.append(name)
	else:
		iteration+=1
		print("HOTSO_CAPTURE ",name," ",viewport.get_width(),"x",viewport.get_height())
