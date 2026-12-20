extends SceneTree
## CPU skeletal geometry and gameplay-contact regression, not a raster/Windows test.
## Set P4_QA_DATA to a new absolute directory and also use it as XDG_DATA_HOME.
const CLIPS = ["Idle", "Walk", "Run", "Turn", "Sit", "Reach"]
const SAMPLES := 48
var errors: Array[String] = []
var checks := 0
var game
var actor
var skeleton: Skeleton3D
var skin: Skin
var points := {"L":[],"R":[],"handR":[],"seat":[]}
var binding := []
var state := []
var candidate := false
var metrics := {}
var run_trace := []

func gate(ok: bool, why: String):
	checks += 1
	if not ok and not errors.has(why):
		errors.append(why)

func _initialize():
	call_deferred("run")

func run():
	var allowed := OS.get_environment("P4_QA_DATA").simplify_path()
	var user_dir := OS.get_user_data_dir().simplify_path()
	if allowed=="" or not allowed.is_absolute_path() or not user_dir.begins_with(allowed+"/"):
		printerr("Refusing to instantiate gameplay without an isolated QA profile: ",user_dir)
		quit(2)
		return
	candidate="--p4-candidate" in OS.get_cmdline_user_args()
	seed(8156)
	game=load("res://scenes/hotso.tscn").instantiate()
	root.add_child(game)
	# Boot normally in isolated storage, disable subsequent ledger writes.
	game.QA=true
	game.set_physics_process(false)
	game.set_process(false)
	actor=game.model
	skeleton=actor.rig
	var chain={"eyes":"head","head":"spine","spine":"hips"}
	for side in ["L","R"]:
		for pair in [["hand","elbow"],["elbow","arm"],["foot","shin"],["shin","thigh"]]:
			chain[pair[0]+side]=pair[1]+side
	for bone in chain:
		var i:=skeleton.find_bone(bone)
		var ancestor:=skeleton.find_bone(chain[bone])
		gate(i>=0 and ancestor>=0 and descends(i,ancestor), "chain "+bone+"->"+chain[bone])
	var body_mesh: MeshInstance3D=actor.get_node("Rig").find_child("Body",true,false)
	if body_mesh==null or body_mesh.skin==null:
		gate(false,"Primary skinned Body mesh missing")
		finish()
		return
	skin=body_mesh.skin
	for i in skin.get_bind_count():
		var b:=skeleton.find_bone(skin.get_bind_name(i))
		if b<0:b=skin.get_bind_bone(i)
		binding.append(b)
		gate(b>=0 and b<skeleton.get_bone_count(),"unresolved skin binding "+str(i))
	if not errors.is_empty():
		finish()
		return
	var max_weight_error:=0.
	var vertex_count:=0
	for surf in body_mesh.mesh.get_surface_count():
		var arr:=body_mesh.mesh.surface_get_arrays(surf)
		var verts:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
		var ids:PackedInt32Array=arr[Mesh.ARRAY_BONES]
		var weights:PackedFloat32Array=arr[Mesh.ARRAY_WEIGHTS]
		if weights.size()!=ids.size() or weights.size() not in [verts.size()*4,verts.size()*8]:
			gate(false,"skin lanes/vertex mismatch")
			continue
		var stride:=weights.size()/verts.size()
		for i in verts.size():
			var total:=0.
			var best:=-1.
			var bone:=""
			var influence:=[]
			for lane in stride:
				var idx:=i*stride+lane
				var w:=weights[idx]
				if w<=0.:continue
				var bind:=ids[idx]
				if bind<0 or bind>=binding.size():
					gate(false,"vertex joint out of bounds")
					continue
				if w>best:
					best=w
					bone=skeleton.get_bone_name(binding[bind])
				total+=w
				influence.append([bind,w])
			max_weight_error=maxf(max_weight_error,absf(1.-total))
			vertex_count+=1
			var group:=""
			var v:=verts[i]
			if bone in ["footL","footR"]: group=bone.right(1)
			elif bone=="handR":group="handR"
			# Actual vertices of the underside of the pants at the pelvis; exclude
			# unseated thighs and their bent knee geometry, which aren't a cushion probe.
			elif bone=="hips" and absf(v.x)<.148 and v.y<.835:group="seat"
			if group!="": points[group].append([v,influence])
	gate(vertex_count>0 and max_weight_error<.003,"finite normalized skin weights")
	for group in points:gate(not points[group].is_empty(),"no geometry for "+group)
	metrics["body_vertices"]=vertex_count
	metrics["max_weight_error"]=max_weight_error
	if not errors.is_empty():
		finish()
		return
	wardrobe()
	transitions()
	if not actor.anim.has_animation("Sit"):
		gate(false,"Sit missing")
		finish()
		return
	for clip in CLIPS: sample_clip(clip)
	contacts()
	finish()

func wardrobe():
	var outfits:=0
	var mat=actor.paint
	var all_parts=actor.get_node("Rig").find_children("*","MeshInstance3D",true,false)
	for f in 5:
		for h in 6:
			for j in 2:
				var look=[(f+h)%5,(f+h)%7,h%5,(f+h)%5,h,f,j,(f+h)%4]
				actor.dress(look)
				var shown_face:=0
				var shown_hair:=0
				var found_jacket:=false
				var matching_profile:=0
				var shoes_available:=false
				for part in all_parts:
					if part.name.begins_with("Face") and part.visible:
						shown_face+=1
						gate(part.name=="Face"+str(f),"incorrect face")
					if part.name.begins_with("Style") and part.visible:
						shown_hair+=1
						gate(part.name=="Style"+str(h),"incorrect hairstyle")
					if part.name.begins_with("Profile") and part.visible:
						matching_profile+=1
						gate(part.name=="Profile"+str(f),"face and skull mismatch")
					if part.name=="HighTops":
						shoes_available=true
						gate(part.visible==(look[7] in [1,3]),"incorrect shoe mesh")
					if part.name=="Jacket":
						found_jacket=true
						gate(part.visible==(j==1),"incorrect jacket")
				gate(shown_face==1 and shown_hair==1 and found_jacket,"exclusive clothing/hair/face")
				if candidate:gate(matching_profile==1 and shoes_available,"new jaw/footwear missing")
				outfits+=1
	actor.dress(game.look)
	gate(game.people.size()==12 and game.visitors.size()==6,"crowd capacity")
	gate(mat!=game.people[0].actor.paint,"NPC and player material aliased")
	metrics["wardrobe_combinations"]=outfits

func set_phase(clip: String, u: float):
	actor.anim.play(clip,0.)
	actor.anim.seek(actor.anim.get_animation(clip).length*u,true)
	actor.anim.advance(0.)
	skeleton.force_update_all_bone_transforms()
	state.clear()
	for i in binding.size():
		state.append(skeleton.get_bone_global_pose(binding[i])*skin.get_bind_pose(i))

func deform(point: Array) -> Vector3:
	var p:=Vector3.ZERO
	for iw in point[1]:
		p+=(state[iw[0]]*point[0])*iw[1]
	return p

func sample_clip(clip: String):
	if not actor.anim.has_animation(clip):
		gate(false,"missing "+clip)
		return
	var animation:Animation=actor.anim.get_animation(clip)
	gate(animation.length>.1 and animation.get_track_count()>0,clip+" duration/tracks")
	var floor_min:=INF
	var floor_max:=-INF
	var grip_worst:=0.
	var hip_drift:=0.
	var hand_path:=0.
	var last:=Vector3.ZERO
	
	for i in range(SAMPLES):
		set_phase(clip,float(i)/SAMPLES)
		var hips=skeleton.get_bone_global_pose(skeleton.find_bone("hips")).origin
		hip_drift=maxf(hip_drift,Vector2(hips.x,hips.z).length())
		var lowest:=INF
		var frame:=[i]
		for side in ["L","R"]:
			var foot:=INF
			for point in points[side]:foot=minf(foot,deform(point).y)
			frame.append(snappedf(foot*1000.,.1))
			lowest=minf(lowest,foot)
		if clip=="Run":run_trace.append(frame)
		floor_min=minf(floor_min,lowest)
		floor_max=maxf(floor_max,lowest)
		var wrist=skeleton.get_bone_global_pose(skeleton.find_bone("handR"))
		var hand_anchor=wrist*Vector3(0,.079,0)
		if i>0:hand_path+=hand_anchor.distance_to(last)
		last=hand_anchor
		# The physical parcel grip bar centre in this source is (.044,.282,0)
		# + (-.044,-.203,0), in hand attachment space; use the actual parcel placement.
		var handle=wrist*(game.parcel.position+Vector3(-.044,-.203,0))
		var nearest:=INF
		for point in points["handR"]:nearest=minf(nearest,handle.distance_to(deform(point)))
		grip_worst=maxf(grip_worst,nearest)
	gate(is_finite(floor_min) and is_finite(floor_max) and hip_drift<.22,clip+" finite/live hip")
	gate(grip_worst<=.045,clip+" detached from parcel bar")
	if clip!="Sit":gate(floor_min>=-.045,clip+" sole penetrates nominal ground >45mm")
	if clip in ["Idle","Reach"]:gate(floor_max<=.055,clip+" stationary feet float >55mm")
	if candidate and clip=="Run":gate(floor_min>=-.015,"candidate run sole >15mm below nominal ground")
	if candidate:gate(grip_worst<=.015,clip+" parcel grip >15mm from skin")
	if clip=="Reach":gate(hand_path>.25,"interaction hand lacks excursion")
	metrics[clip]={"nominal_sole_min_m":floor_min,"nominal_lowest_sole_peak_m":floor_max,"bar_to_nearest_hand_vertex_max_m":grip_worst,"right_hand_path_m":hand_path}

func transitions():
	actor.anim.play("Idle",0.)
	actor.hold=0
	var toggles:=0
	var prev=""
	for speed in [2.,4.,3.56,3.64,3.56,3.64,3.56,3.64,3.56,3.64]:
		actor.motion(1./60,speed,0.)
		actor.anim.advance(1./60)
		if prev in ["Walk","Run"] and actor.anim.current_animation!=prev:toggles+=1
		prev=actor.anim.current_animation
	metrics["gait_switches_in_synthetic_threshold_jitter"]=toggles
	if candidate:gate(toggles<=1,"Walk/Run chatters around 3.6m/s")
	actor.act()
	actor.motion(.025,2.,0.)
	gate(actor.anim.current_animation=="Reach","Reach hold overridden by motor")
	actor.motion(2.,0.,0.,true)
	gate(actor.anim.current_animation=="Sit","seat transition")
	actor.motion(.4,0.,0.)
	gate(actor.anim.current_animation=="Idle","stand transition")

func contacts():
	# Trigger the real selectable first bench and fit to all four real vehicle nodes.
	game.body.position=game.town.seats[0]*Vector3(0,.05,.92)
	game.closest()
	game.interact()
	gate(game.seat==0,"bench gameplay selection")
	var seated=game.town.seats[0]
	set_phase("Sit",.3)
	# Re-emit only the same bench geometry. Read box bounds before GPU upload;
	# headless MultiMesh GPU buffers aren't reliable sources of per-instance data.
	var bench=load("res://src/streets.gd").new()
	bench.add_child(bench.solid)
	bench.bench(0,0,0.)
	var slabs:=[]
	for cell in bench.sets:
		for entry in bench.sets[cell]:
			var t:Transform3D=entry[0]
			var size=t.basis.get_scale()
			if cell.y%64==0 and size.x>1.9 and size.y<.11 and size.z>.15 and t.origin.y<.65:
				slabs.append(AABB(t.origin-size*.5,size))
	gate(slabs.size()==3,"three public bench seat slats")
	var seat_delta:=INF
	var seated_count:=0
	for point in points["seat"]:
		var q=bench.seats[0]*(seated.affine_inverse()*(skeleton.global_transform*deform(point)))
		for slab in slabs:
			if q.x>=slab.position.x and q.x<=slab.end.x and q.z>=slab.position.z and q.z<=slab.end.z:
				seat_delta=minf(seat_delta,q.y-slab.end.y)
				seated_count+=1
	bench.free()
	metrics["bench_pants_to_slats_m"]=seat_delta
	metrics["bench_projected_vertices"]=seated_count
	gate(seated_count>0 and absf(seat_delta)<=(.020 if candidate else .065),"pelvic seat contact tolerance at public bench")
	game.interact()
	gate(game.seat==-1,"bench exit")
	for v in game.rides:
		game.seat_driver(actor,v)
		set_phase("Sit",.3)
		var ymin:=INF
		for point in points["seat"]:
			# seat_driver() returns a body-relative fit; no pretend world-space raycast.
			ymin=minf(ymin,(actor.transform*(actor.to_local(skeleton.global_transform*deform(point)))).y)
		var delta:float=ymin-v.SEATS[v.type].y
		metrics["seat_anchor_"+str(v.type)+"_m"]=delta
		gate(absf(delta)<=.065,"seated pelvic mesh/ride datum "+str(v.type))
	game.leave_driver()

func finish():
	print("HOTSO_P4_RUN_TRACE_MM ",JSON.stringify(run_trace))
	print("HOTSO_P4_CHARACTER_METRICS ",JSON.stringify(metrics))
	print("HOTSO_P4_CHARACTER_CHECKS ",checks," FAILURES ",JSON.stringify(errors))
	await game.shutdown(0 if errors.is_empty() else 1)

func descends(index:int, ancestor:int)->bool:
	while index>=0:
		index=skeleton.get_bone_parent(index)
		if index==ancestor:return true
	return false
