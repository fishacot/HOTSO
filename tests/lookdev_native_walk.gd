extends SceneTree
const GAME="res://scenes/hotso.tscn"
var g: Node3D
var snapshots: Array[Dictionary] = []
func _initialize() -> void:
	play.call_deferred()
func play() -> void:
	var out:=OS.get_environment("HOTSO_CAPTURE_DIR")
	var iso:=OS.get_environment("XDG_DATA_HOME")
	if DisplayServer.get_name()=="headless" or not out.is_absolute_path() or not iso.is_absolute_path() or not OS.get_user_data_dir().begins_with(iso+"/"):
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	g=load(GAME).instantiate()
	root.add_child(g)
	g.QA=true
	g.ui.visible=false
	g.first=true
	g.m.minute=1100
	g.m.weather=0
	g.m.clock=0.
	g.body.position=Vector3(17.5,.042,1.7)
	g.body.velocity=Vector3.ZERO
	g.yaw=PI*.5
	g.pitch=-.105
	g.boot=0.
	g.cam.current=true
	g.update_world()
	await process_frame
	if not await still(out,"sol-walk-a"):
		await g.shutdown(2)
		return
	var start: Vector3 = g.body.position
	for j in range(2):
		RenderingServer.render_loop_enabled=false
		g.test_dir=Vector2.UP
		for tick in 50: await physics_frame
		g.test_dir=Vector2.ZERO
		RenderingServer.render_loop_enabled=true
		if not await still(out,["sol-walk-b","sol-walk-c"][j]):
			await g.shutdown(2)
			return
	var distance: float = g.body.position.distance_to(start)
	print("HOTSO_NATIVE_WALK ",RenderingServer.get_current_rendering_method()," distance ",distance," ",JSON.stringify(snapshots))
	await g.shutdown(0 if distance>3.1 and snapshots.size()==3 else 1)
func still(out: String,label: String) -> bool:
	g.set_physics_process(false)
	g.camera_step()
	for warm in 4: await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	var ok=picture!=null and not picture.is_empty() and picture.save_png(out.path_join(label+".png"))==OK
	var at: Vector3 = g.body.position
	var eye: Vector3 = g.cam.global_position
	snapshots.append({"label":label,"at":[at.x,at.y,at.z],"eye":[eye.x,eye.y,eye.z]})
	g.set_physics_process(true)
	return ok
