extends Node

var g
var errors=[]
func check(ok,label):
	if !ok:errors.append(label)
func settle(n):
	for k in n:await get_tree().physics_frame
func snap(label):
	for k in 9:await RenderingServer.frame_post_draw
	var img=get_viewport().get_texture().get_image()
	check(img.save_png("res://qa/"+label+".png")==OK,label)
	print("CAPTURE ",label)
func view(label,a,b):
	g.shot_lock=true
	g.cam.position=a
	g.cam.look_at(b)
	await snap(label)
func run(game):
	g=game
	await settle(12)
	print("BOOT ",g.ready_time," ms / ",g.town.sites.size()," sites, ",g.town.signs.size()," signs")
	if "--framing" in OS.get_cmdline_user_args():
		g.ui.visible=false
		g.transition("pause")
		g.m.minute=915
		g.atmosphere()
		await landmark_views()
	elif "--architecture" in OS.get_cmdline_user_args():await architecture()
	elif "--contacts" in OS.get_cmdline_user_args():await contacts()
	elif "--crossing" in OS.get_cmdline_user_args():await crossing()
	elif g.assessment:await review()
	else:await route()
	print("HOTSO QA ",errors)
	g.shutdown(0 if errors.is_empty() else 1)

func landmark_views():
	await view("tower",Vector3(117,18,15),Vector3(150,24,-11))
	await view("arcade",Vector3(164.77,2.19,-2.945),Vector3(168,3.67,-9.))
	await view("park",Vector3(-12.45,1.956,11.47),Vector3(-5.4,1.962,13.42))

func architecture():
	g.ui.visible=false
	g.transition("pause")
	g.m.minute=915
	g.atmosphere()
	var args=OS.get_cmdline_user_args()
	var outer="--interior" not in args
	var inner="--exterior" not in args
	if outer:
		for id in [5,6,7,8,14,15,11,12,13,4,9]:
			var t=g.town.sites[id][2]
			var far=12. if id in [14,15,9] else 9.1
			var angle={4:-1.12,12:-3.,13:-1.,14:-1.2}.get(id,2.)
			await view("front"+str(id),t*Vector3(angle,2.23,far),t*Vector3(0,3.56 if id in [6,7,12,14,15] else 2.62,0))
		await landmark_views()
		await view("avenue",Vector3(17.5,2.11,1.63),Vector3(2.,2.81,-7.))
		await view("skyline",Vector3(99,8.,1.),Vector3(153,11.,-4))
		await view("driveway",Vector3(179.141,1.75,6.182),Vector3(172.451,1.8,13.932))
		await view("square",Vector3(149,2.34,4.49),Vector3(145,2.99,14.))
		await view("pier",Vector3(-38,2.,.13),Vector3(-48,2.,0))
		await view("quay",Vector3(-48,2,-1.42),Vector3(-55,1.,1.))
		await view("rear",Vector3(0,3.16,-24.55),Vector3(2.,3.6,-14.))
	if inner:
		for id in [5,6,7,8,14,15,11,12,13,3,10]:
			var t=g.town.sites[id][2]
			await view("room"+str(id),t*Vector3(.13,1.69,-.69),t*Vector3(-.48,1.32,-6.5))
		var t=g.town.sites[15][2]
		await view("suite",t*Vector3(1.855,1.67,-6.666),t*Vector3(3.63,1.31,-8.57))
		await view("bath",t*Vector3(-2.064,1.613,-8.49),t*Vector3(-4.765,1.26,-9.18))
		await view("lounge",t*Vector3(-.431,1.551,-1.516),t*Vector3(-4.445,1.29,-4.609))
		g.m.minute=1210
		g.atmosphere()
		await view("evening",Vector3(144,2.4,6.4),Vector3(151,4.,-9.))
		g.m.weather=2
		g.atmosphere()
		await view("damp",Vector3(159,2,2),Vector3(166,2.48,-9))

func contacts():
	g.transition("pause")
	g.ui.visible=false
	g.m.rides=g.ledger.RIDES.duplicate()
	g.m.wardrobe.append("watch")
	g.m.job=1
	g.update_world()
	g.body.position=Vector3(2,0,-2)
	g.body.rotation.y=0.
	g.model.blink_clock=5.
	g.model.rig.set_bone_pose_scale(g.model.eyes,Vector3.ONE)
	var anim=g.model.anim
	for clip in ["Idle","Walk","Run","Turn","Sit","Reach"]:
		g.parcel.visible=clip not in ["Reach","Sit"]
		if clip=="Sit":
			g.body.transform=g.town.seats[0]
		else:
			g.body.transform=Transform3D(Basis(),Vector3(2,0,-2))
		g.contacts()
		anim.play(clip,0.)
		anim.seek(anim.get_animation(clip).length*(.5 if clip=="Reach" else .16),true)
		anim.pause()
		var focus=g.body.position+Vector3.UP*.98
		var side=-.94 if clip=="Idle" else 1.46
		await view("fit_"+clip,focus+g.body.basis*Vector3(side,.28,1.6),focus)
	for j in 4:
		var v=g.rides[j]
		if j>=2:v.position=Vector3(-74,-.81,6.)
		else:
			v.position=Vector3(9,0,.56)
			v.rotation.y=0.
		g.nearby=100+j
		g.interact()
		g.contacts()
		if j==0:
			g.shot_lock=false
			g.ui.visible=true
			g.transition("play")
			g.shuttle_distance=2.
			g.traffic.transform=g.shuttle_pose(2.)
			g.test_dir=Vector2.UP
			await settle(47)
			await snap("driving")
			g.test_dir=Vector2.ZERO
			g.transition("pause")
			g.ui.visible=false
			v.position=Vector3(9,0,.56)
			g.body.position=v.position
		var focus=v.position+Vector3.UP*[1.06,1.03,1.37,1.85][j]
		var delta=[Vector3(-2.24,.47,2.04),Vector3(2.06,.26,1.32),Vector3(3.,1.1,2.3),Vector3(3.7,.33,2.21)][j]
		await view("driver"+str(j),focus+v.basis*delta,focus)
		if j==0:
			g.m.minute=1290
			g.m.weather=1
			g.atmosphere()
			await view("headlamps",v.position+Vector3(-3,2.83,-5),v.position+Vector3(0,.85,3.1))
			g.m.minute=720
			g.m.weather=0
			g.atmosphere()
		if j==2:
			g.town.sea.set_shader_parameter("wake",Vector4(v.position.x,v.position.z,v.basis.z.x,v.basis.z.z))
			g.town.sea.set_shader_parameter("power",1.)
			await view("wake",v.position+v.basis*Vector3(-4,4,-8),focus)
		g.leave_driver()
		v.reset_pad()
	print("Checked six poses and four driver seats, lamps and wake")

func crossing():
	g.m.permits=true
	g.m.rides=["Roadster"]
	g.update_world()
	var v=g.rides[0]
	v.position=Vector3(28,0,1.83)
	v.rotation.y=PI/2
	g.nearby=100
	g.interact()
	await settle(24)
	g.test_dir=Vector2.UP
	var times=[]
	var prev=Time.get_ticks_usec()
	var peak_draw=0
	var slow_at=0.
	var peak=0.
	while v.position.x<170. and times.size()<2200 and g.elapsed<23.:
		await RenderingServer.frame_post_draw
		var t=Time.get_ticks_usec()
		var ms=(t-prev)*.001
		if ms>peak:
			peak=ms
			slow_at=v.position.x
		times.append(ms)
		prev=t
		peak_draw=maxi(peak_draw,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	times.sort()
	g.test_dir=Vector2.ZERO
	check(v.position.x>=170.,"continuous crossing")
	print("DRIVE ",RenderingServer.get_video_adapter_name()," ",get_viewport().size," x=28 to ",v.position.x," frames ",times.size()," ms p50 ",times[times.size()/2]," p95 ",times[int(times.size()*.95)]," peak ",peak," at x=",slow_at," max draws ",peak_draw)

func review():
	g.shuttle_distance=31.
	g.traffic.transform=g.shuttle_pose(31.)
	await snap("start")
	g.transition("map")
	await snap("map")
	g.transition("play")
	g.body.position=Vector3(5,.04,1.1)
	g.body.rotation.y=PI+.49
	g.yaw=.49
	g.boot=0.
	await settle(12)
	await snap("street")
	g.transition("closet")
	await settle(20)
	await snap("look")
	g.ui.visible=false
	g.model.blink_clock=2.
	g.model.rig.set_bone_pose_scale(g.model.eyes,Vector3.ONE)
	var focus=g.body.position+Vector3.UP*1.55
	await view("portrait",focus+g.body.basis.z*1.031+g.body.basis.x*.35,focus)
	g.ui.visible=true
	g.shot_lock=false
	g.transition("play")
	g.ui.visible=false
	await view("reef",Vector3(8,1.94,1.4),Vector3(12.,2.55,-7.))
	await view("market",Vector3(0,1.64,-7.66),Vector3(-.31,1.416,-12.91))
	await view("cargo",Vector3(33,1.78,14.16),Vector3(38,1.46,13.58))
	g.shuttle_distance=6.
	g.traffic.transform=g.shuttle_pose(6.)
	await view("shops",Vector3(18,2.1,1.9),Vector3(-1,2.5,-7))
	await view("cloth",Vector3(11,1.85,-7.66),Vector3(14,1.22,-11.5))
	await view("atelier",Vector3(12.28,1.68,-8.27),Vector3(9.184,1.11,-11.52))
	g.people[10].actor.blink_clock=2.5
	g.people[10].actor.rig.set_bone_pose_scale(g.people[10].actor.eyes,Vector3.ONE)
	await view("cafe",Vector3( -8.2,1.64,-7.59),Vector3(-13,1.34,-11))
	g.m.rides=g.ledger.RIDES.duplicate()
	g.update_world()
	await view("home",Vector3(-20,2.18,11.8),Vector3(-31,2.1,7))
	await view("living",Vector3(-30.8,1.65,7.05),Vector3(-36,1.46,6))
	await view("motor",Vector3(23.,1.47,-3.1),Vector3(26.6,.76,-8.1))
	await view("auto",Vector3(24.98,1.4,-16.2),Vector3(26.68,.77,-11))
	await view("coast",Vector3(-62,6.,-25.),Vector3(-29,2.,6))
	await view("marina",Vector3(-46,2.8,1),Vector3(-54,.4,4.2))
	await view("launch",Vector3(-57.5,1.69,-2.34),Vector3(-52,-.12,-5.15))
	await view("bridge",Vector3(43,3.6,3.3),Vector3(138,6.,-3))
	g.body.position=Vector3(150,.04,-6)
	await view("azure",Vector3(119,4,3),Vector3(153,9,-10))
	await view("hall",Vector3(146,2.1,8),Vector3(150,5,-10))
	await view("loft",Vector3(151,1.66,24.76),Vector3(153,1.52,32))
	await view("pearl",Vector3(132,1.68,-9.84),Vector3(130,1.36,-14))
	await view("office",Vector3(149,1.73,-11),Vector3(151,1.4,-18))
	g.body.position=Vector3(1,.05,0)
	g.m.cash=4000
	for op in ["rent","stock","open","hire","manager","upgrade"]:g.ledger.transact(1,op)
	g.update_world()
	g.m.minute=421
	g.atmosphere()
	await view("morning",Vector3(-23,2.3,2),Vector3(11,2.33,-8))
	g.m.minute=1110
	g.m.clock=0.
	g.m.weather=0
	g.atmosphere()
	g.body.position=Vector3(5,.05,2)
	g.m.logo=2
	g.m.color=4
	g.town.refresh()
	await view("owner",Vector3(-1.31,1.84,1.3),Vector3(0,2.583,-7))
	await view("plaque",Vector3(-2.14,1.864,-4.88),Vector3(-1.363,1.831,-6.813))
	g.ui.visible=true
	g.transition("portfolio")
	await snap("portfolio")
	g.transition("play")
	g.ui.visible=false
	await view("dusk",Vector3(-15,2.,3),Vector3(2,2.6,-7))
	g.m.minute=1320
	g.m.weather=0
	g.atmosphere()
	g.body.position=Vector3(1,.05,0)
	await view("night",Vector3(147,2.44,5.),Vector3(150,6.55,-10.))
	g.m.weather=2
	g.atmosphere()
	await settle(40)
	g.shuttle_distance=31.
	g.traffic.transform=g.shuttle_pose(31.)
	await view("rain",Vector3(6,1.9,2.5),Vector3(-3,1.9,-7))
	g.ui.visible=true
	g.focus_id=1
	g.transition("site")
	await snap("business")
	g.transition("play")
	g.m.minute=660
	g.m.weather=0
	g.atmosphere()
	g.shot_lock=false
	g.body.position=Vector3(-12,.04,2)
	g.yaw=-.65
	await settle(25)
	var times=[]
	var prev=Time.get_ticks_usec()
	for j in 150:
		await RenderingServer.frame_post_draw
		var t=Time.get_ticks_usec()
		times.append((t-prev)/1000.)
		prev=t
	times.sort()
	print("STATS peak ms ",times.back()," physics ms ",Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.," navigation ms ",Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS)*1000.," static MiB ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.," video MiB ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	print("PROFILE ",RenderingServer.get_video_adapter_name()," ",get_viewport().size," 150 frames ms p50 ",times[75]," p95 ",times[142]," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT))

	# Repeat the same short camera pan with shadows disabled to isolate their cost.
	g.shot_lock=true
	var basis0=g.cam.basis
	for level in [0,1,2]:
		g.set_shadows(level)
		for j in 16:await RenderingServer.frame_post_draw
		times.clear()
		prev=Time.get_ticks_usec()
		for j in 120:
			g.cam.basis=Basis(Vector3.UP,.69*sin(TAU*j/120.))*basis0
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			times.append((now-prev)*.001)
			prev=now
		times.sort()
		print("PAN shadow ",g.SHADOWS[level]," median ",times[60]," p95 ",times[114]," peak ",times.back()," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	g.set_shadows(0)

func proportions():
	var rig=g.model.rig
	var anim=g.model.anim
	for bone in ["hips","head","eyes","handL","handR","footL","footR"]:
		check(rig.find_bone(bone)>=0,"missing "+bone)
	for clip in ["Idle","Walk","Run","Turn","Sit","Reach"]:
		check(anim.has_animation(clip),"missing "+clip)
		if !anim.has_animation(clip):continue
		var duration=anim.get_animation(clip).length
		check(duration>.1,clip+" duration")
		anim.play(clip,0.)
		var floor_y=INF
		var peak_y=-INF
		for j in 30:
			anim.seek(duration*j/30.,true)
			var feet=[]
			for side in ["L","R"]:
				var foot=rig.get_bone_global_pose(rig.find_bone("foot"+side)).origin
				feet.append(foot.y)
			var hip=rig.get_bone_global_pose(rig.find_bone("hips")).origin
			check(hip.is_finite() and Vector2(hip.x,hip.z).length()<.22,clip+" root motion")
			floor_y=minf(floor_y,feet.min())
			peak_y=maxf(peak_y,feet.min())
			if j==0 and clip in ["Sit","Idle"]:
				var wrist=rig.get_bone_global_pose(rig.find_bone("handR"))
				print(clip," wrist ",wrist," grip ",wrist*Vector3(0,.081,0))
		print(clip," lower ankle height range: ",floor_y," to ",peak_y)
		check(floor_y>.035 and floor_y<(.26 if clip=="Sit" else .18) and peak_y<.32,clip+" ankle height")
	anim.play("Idle",0.)
	anim.advance(0.)
	for j in 6:
		var outfit=[j%5,j,j%5,j%5,j,j%5,j%2,j%4]
		g.model.dress(outfit)
		var hair=[]
		var face=[]
		for part in g.model.get_node("Rig").find_children("*","MeshInstance3D",true,false):
			if part.name.begins_with("Style") and part.visible:hair.append(str(part.name))
			if part.name.begins_with("Face") and part.visible:face.append(str(part.name))
			if part.name=="Jacket":check(part.visible==(j%2==1),"jacket")
		print("Outfit ",j," ",hair," ",face)
		check(hair==["Style"+str(j)] and face==["Face"+str(j%5)],"outfit "+str(j))
	g.model.dress(g.look)

func clear_path(points,label):
	var query=PhysicsShapeQueryParameters3D.new()
	query.shape=g.body.get_child(1).shape
	query.collision_mask=1
	var world=g.get_world_3d().direct_space_state
	for j in points.size():
		query.transform=Transform3D(Basis(),points[j]+Vector3.UP*.998)
		query.motion=Vector3.ZERO
		if !world.intersect_shape(query,1).is_empty():
			check(false,label+" blocked at "+str(points[j]))
		if j+1==points.size():continue
		query.motion=points[j+1]-points[j]
		var fraction=world.cast_motion(query)[0]
		if fraction<.999:check(false,label+" blocked near "+str(points[j]+query.motion*fraction))

func architecture_checks():
	check(g.town.models.size()==12 and g.town.shapes.size()<g.town.DETAIL,"architecture library")
	for p in g.town.palm_bases:
		for site in g.town.sites:
			var local=site[2].affine_inverse()*p
			check(absf(local.x)>site[3]*.5+.2 or local.z>.32 or local.z< -site[4]-.2,"palm in "+site[0]+" at "+str(p))
	for i in g.ledger.SHOPS:
		var sign_pos=g.town.sites[i][2].affine_inverse()*g.town.signs[i].global_position
		check(sign_pos.z>.38 and sign_pos.y>3.,"storefront identity "+str(i))
	for i in [5,6,7,8,14,15]:
		var t=g.town.sites[i][2]
		clear_path([t*Vector3(0,0,4.68),t*Vector3(0,0,1.1)],"home spawn "+str(i))
	for i in [8,14,15]:
		var site=g.town.sites[i]
		var t=site[2]
		var d=site[4]
		var path=[t*Vector3(0,0,-.887),t*Vector3(0,0,1.512-d)]
		path.append(t*Vector3(1.988-site[3]*.5,0,1.512-d))
		path.append(t*Vector3(1.988-site[3]*.5,0,2.08-d))
		clear_path(path,"kitchen to bathroom "+str(i))
		clear_path([t*Vector3(0,0,-1.),t*Vector3(0,0,4.817-d),t*Vector3(1.91,0,4.817-d),t*Vector3(1.91,0,3.17-d)],"bedroom "+str(i))
	for tr in g.town.seats:clear_path([tr*Vector3(0,0,.92)],"bench exit")
	clear_path([Vector3(-41,0,0),Vector3(-57,0,0)],"marina")
	clear_path([Vector3(151,0,22.812),Vector3(151,0,6.)],"plaza")
	print("12 Blender modules, ",g.town.palm_bases.size()," palm bases, six shop signs, six home approaches, suite paths, bench exits, pier and plaza")

func route():
	proportions()
	architecture_checks()
	if "--poses" in OS.get_cmdline_user_args():return
	for j in g.ledger.SHOPS.size():
		var badge=g.town.badges[j+1]
		var site=g.town.sites[g.ledger.SHOPS[j]][2]
		check(badge.global_position.distance_to(site*Vector3(-2.032,1.914,.401))<.001,"badge placement "+str(j))
	g.transition("portfolio")
	for n in 4:
		g.choose(1)
		check(g.town.brand_key==((n+1)%4)*5 and g.town.brand_mark.get_width()==256,"logo "+str(n))
	g.transition("pause")
	for level in [1,2,0]:
		g.choose(1)
		check(g.shadow_mode==level and g.sun.sun.shadow_enabled==(level!=2),"shadow setting")
	g.transition("play")
	g.traffic.transform=g.shuttle_pose(19.)
	g.shuttle_distance=19.
	g.traffic.speed=3.6
	g.body.position=Vector3(3.51,.04,1.83)
	await settle(60)
	check(g.traffic.speed==0. and g.traffic.position.x<.94,"shuttle yields")
	g.body.position=Vector3(1,.04,-4.35)
	await settle(90)
	check(g.traffic.position.x>3.1,"shuttle restarts")
	var start=g.people[0].position
	var query=PhysicsRayQueryParameters3D.create(Vector3(151,1.4,25.),Vector3(151,1.4,30.),1)
	check(g.get_world_3d().direct_space_state.intersect_ray(query).is_empty(),"Sky Loft central aisle")
	g.test_run=false
	for i in g.town.sites.size():
		var tr=g.town.sites[i][2]
		g.body.position=tr*Vector3(0,.05,2.63)
		g.body.velocity=Vector3.ZERO
		g.yaw=tr.basis.get_euler().y
		g.test_dir=Vector2.UP
		await settle(111)
		g.closest()
		check(g.inside==i,"entry "+str(i))
		g.test_dir=Vector2.DOWN
		await settle(110)
		g.closest()
		check(g.inside==-1,"exit "+str(i))
	g.test_dir=Vector2.ZERO
	check(g.people[0].position.distance_to(start)>1.,"pedestrian")
	g.body.position=Vector3(30.8,.06,14)
	g.closest()
	g.interact()
	check(g.m.job==1 and g.parcel.visible,"parcel")
	g.body.position=g.town.seats[0]*Vector3(0,.05,.95)
	g.closest()
	g.interact()
	await settle(36)
	check(g.seat==0 and g.model.anim.current_animation=="Sit","bench")
	g.interact()
	check(g.seat<0 and g.parcel.visible,"stand up with parcel")
	g.body.position=Vector3(0,.05,-5.45)
	g.closest()
	g.interact()
	check(g.m.cash==200 and !g.parcel.visible,"delivery")
	g.interact()
	g.choose(0)
	g.choose(1)
	g.choose(0)
	check(g.ledger.shop(1).open and g.m.cash==60,"menu")
	g.transition("play")
	g.body.position=Vector3(42,.04,0)
	g.yaw=-PI/2
	g.test_dir=Vector2.UP
	g.test_run=true
	await settle(75)
	check(g.body.position.x<45,"gate")
	g.test_dir=Vector2.ZERO
	g.m.cash=30000
	g.ledger.transact(0,"buy")
	g.ledger.transact(0,"open")
	g.m.rep=30
	g.ledger.unlock()
	for r in g.ledger.RIDES:g.ledger.transact(3,r)
	g.update_world()
	g.test_dir=Vector2.UP
	await settle(720)
	check(g.body.position.x>106,"crossing")
	g.test_dir=Vector2.ZERO
	for j in 4:
		var v=g.rides[j]
		g.body.position=v.position+Vector3(1.49,.05,0) if j<2 else Vector3(-52,.05,-2 if j==2 else 2)
		g.closest()
		g.interact()
		check(g.driving==j,"board "+str(j))
		check(g.model.visible and g.model.anim.current_animation=="Sit","driver "+str(j))
		var wheel=v.wheel_angle
		g.test_dir=Vector2.UP
		await settle(105 if j>=2 else 54)
		if j<2:check(!is_equal_approx(wheel,v.wheel_angle),"wheel roll "+str(j))
		else:check(g.town.sea.get_shader_parameter("power")>.5,"wake "+str(j))
		if j>=2:check(v.position.x< -62.,"clear pier "+str(j))
		check(v.position.distance_to(v.start)>1.,"drive "+str(j))
		var yaw0=v.rotation.y
		g.test_dir=Vector2(.67,-1.)
		await settle(10)
		check(absf(angle_difference(v.rotation.y,yaw0))>.025,"steer "+str(j))
		g.test_dir=Vector2.ZERO
		# Face a closed wall on land or the edge of the west navigation area.
		v.position=Vector3(-10.,.01,-2.72) if j<2 else Vector3(-104.,-.81,20.)
		v.rotation.y=PI if j<2 else -PI/2
		v.speed=0.
		g.test_dir=Vector2.UP
		await settle(81)
		check(v.position.z> -7. and v.speed<.01 if j<2 else v.position.x> -105. and v.speed<.01,"stop "+str(j))
		g.test_dir=Vector2.ZERO
		g.interact()
		check(g.driving<0,"exit vehicle "+str(j))
		check(g.model.transform==Transform3D.IDENTITY and g.body.collision_layer==2,"exit restores player "+str(j))
		check(g.town.sea.get_shader_parameter("power")==0.,"wake cleared")
		v.reset_pad()
	g.transition("closet")
	g.choose(0)
	g.transition("play")
	check(g.look[0]==0,"wardrobe")
	g.transition("map")
	g.choose(10)
	check(g.guide==10 and g.mode=="play","map")
	print("Shuttle yield and restart, shadows, seating, parcel, wardrobe variants, wheel travel, driver visibility and wake")
	print("16 entry/exit pairs, deliveries, lease, stock, opening, gate, crossing, 4 vehicle types with steering, walls and sea limits, wardrobe, map")

