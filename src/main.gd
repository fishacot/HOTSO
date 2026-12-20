extends Node3D
const LOCAL=preload("res://scenes/local.tscn")
const PORTFOLIO=preload("res://src/portfolio.gd")
var sun=preload("res://src/light.gd").new()
var ray=PhysicsShapeQueryParameters3D.new()
var town=preload("res://src/town.gd").new()
var audio=preload("res://src/audio.gd").new()
var ui=preload("res://src/hud.gd").new()
var cam=Camera3D.new()
var body=CharacterBody3D.new()
var model=LOCAL.instantiate()
var people=[]
var yaw=-1.17
var pitch=-.175
var zoom=3.34
var first=false
var seat=-1
var mode="play"
var look=[4,0,1,0,0,0,1]
var selected=0
var nearby=-1
var prompt=""
var note=""
var note_time=0.
var boot=17.
var footsteps=0.
var assessment=false
var inside=-1
var recover
var QA=false
var test_dir=Vector2.ZERO
var test_run=false
var elapsed=0.
var last_pos=Vector3.INF
var scene_check=0.
var camera_clearance=1.
var chase_clearance=1.
var shadow_mode=0
const SHADOWS=["Full","Nearby","Off"]
const DISPLAY_PREFS="user://hotso-display.cfg"
var wardrobe_angle=0.
var silhouette=MultiMeshInstance3D.new()
var globe=SphereShape3D.new()


var ledger=preload("res://src/ledger.gd").new()
var m
var rides=[]
var driving=-1
var traffic
var shuttle_distance=2.
var shuttle_driver=LOCAL.instantiate()
var holding=BoneAttachment3D.new()
var focus_id=-1
var business_return=false
var guide=4
var editing=""
var buffer=""
var actions=[]
var cursor=0
var last_tick=-1
var rain=CPUParticles3D.new()
var shower=AudioStreamPlayer.new()
var parcel=preload("res://src/kit.gd").new()
var timepiece=preload("res://src/kit.gd").new()
var visitors=[]
var watch=BoneAttachment3D.new()
var ready_time=0
var starting=Time.get_ticks_msec()
var shot_lock=false
var booting=true
var recent=0.
func _ready():
	QA="--test" in OS.get_cmdline_user_args() or "--review" in OS.get_cmdline_user_args()
	assessment="--review" in OS.get_cmdline_user_args()
	if !QA:ledger.restore()
	m=ledger.state
	look=m.look
	town.ledger=ledger
	get_tree().auto_accept_quit=false
	add_child(sun)
	if !QA:
		var settings=ConfigFile.new()
		if settings.load(DISPLAY_PREFS)==OK:
			var level=settings.get_value("video","shadows",0)
			if level is int and level>=0 and level<SHADOWS.size():set_shadows(level)
	add_child(town)
	sun.district=town
	sun.grade()
	add_child(audio)
	audio.prepare()
	add_child(body)
	body.add_child(model)
	var cs=CollisionShape3D.new()
	cs.shape=CapsuleShape3D.new()
	cs.shape.height=1.89
	cs.shape.radius=.295
	cs.position.y=.95
	body.add_child(cs)

	spawn()
	body.collision_mask=13
	body.floor_snap_length=.22
	body.collision_layer=2
	add_child(cam)
	cam.near=.045
	cam.fov=64.
	globe.radius=.17
	for i in 12:
		var walker=preload("res://src/walker.gd").new()
		add_child(walker)
		walker.setup(town,i,LOCAL.instantiate())
		walker.actor.dress([(i+1)%5,(i+1)%7,[0,1,2,3,1,4][i%6],i%5,(i+1)%6,i%5,i%2])
		walker.scale*=.9+(i%5)*.035
		walker.crowd=people
		people.append(walker)

	if !QA:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	model.dress(look)
	var plane=PlaneMesh.new()
	plane.size=Vector2(1.07,.738)
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=plane
	mm.instance_count=13
	for i in 13:mm.set_instance_custom_data(i,Color(0,0,0,.55))
	silhouette.multimesh=mm
	silhouette.material_override=town.contacts
	silhouette.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(silhouette)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.game=self

	equipment()
	weather_setup()
	for i in 4:
		var ride=preload("res://src/ride.gd").new()
		add_child(ride)
		ride.build(i)
		rides.append(ride)
	traffic=preload("res://src/ride.gd").new()
	add_child(traffic)
	traffic.build(0,true)
	traffic.transform=shuttle_pose(shuttle_distance)
	traffic.collision_layer=8
	traffic.add_child(shuttle_driver)
	shuttle_driver.dress([1,4,2,0,3,1,1])
	seat_driver(shuttle_driver,traffic)
	for v in rides:v.collision_mask=13
	for i in ledger.SHOPS:
		var actor=LOCAL.instantiate()
		add_child(actor)
		actor.dress([i%5,(i+1)%7,i%5,2,i%6,i%5,0])
		visitors.append(actor)
	update_world()
	guide=m.job if m.job>=0 else (4 if ledger.count()==0 else -1)
	camera_step()
	closest()
	ready_time=Time.get_ticks_msec()-starting
	booting=false
	if QA:
		var tester=preload("res://tests/play.gd").new()
		add_child(tester)
		tester.call_deferred("run",self)

func set_shadows(level):
	shadow_mode=level
	sun.sun.shadow_enabled=level!=2
	sun.sun.directional_shadow_max_distance=26. if level==1 else 44.
	sun.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if level==1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS

func spawn():
	var t=town.sites[m.base][2]
	body.position=t*Vector3(0,.05,4.68)
	yaw=t.basis.get_euler().y+PI
	if m.base==5:yaw=-1.08
	body.rotation.y=PI+yaw
	body.velocity=Vector3.ZERO

func equipment():
	model.rig.add_child(watch)
	watch.bone_name="handL"
	watch.add_child(timepiece)
	timepiece.init_kit()
	timepiece.moving=true
	for j in 12:
		var a=TAU*j/12.
		timepiece.box(.056*cos(a),-.016,.056*sin(a),.013,.05,.031,"e8a235",false,11,Vector3(0,-a,0))
		timepiece.box(.061*cos(a),-.016,.061*sin(a),.009,.024,.033,"ffe598",false,11,Vector3(0,-a,0))
	for ring in [[-.061,.081,.019,"ffbc41"],[-.073,.066,.007,"14283a"]]:
		timepiece.cyl(ring[0],-.016,0,ring[1],ring[2],ring[3],Vector3(0,0,PI/2),11)
	timepiece.box(-.078,-.024,0,.003,.022,.005,"fff2c3")
	timepiece.box(-.078,-.016,.01,.003,.004,.025,"fff2c3")
	timepiece.bake()
	model.rig.add_child(holding)
	holding.bone_name="handR"
	holding.add_child(parcel)
	parcel.init_kit()
	parcel.moving=true
	parcel.position=Vector3(.044,.282,0.)
	# Keep the handle at the grip, with a little space between fingers and lid.
	parcel.box(0,0,0,.274,.246,.321,"c78b51",false,9)
	for s in [-1,1]:
		parcel.box(.001,.124*s,0,.054,.004,.324,"ffcc7b")
		parcel.box(.001,0,.161*s,.055,.248,.005,"ffcc7b")
		parcel.box(.138*s,0,0,.004,.041,.324,"9f5533")
		parcel.box(.139*s,-.051,0,.005,.082,.152,"fff2cf")
		parcel.box(.142*s,-.07,0,.002,.011,.123,"167f80")
		for j in 11:
			parcel.box(.142*s,-.036,-.05+.01*j,.003,.029,.003 if j%3 else .007,"382f29")
		parcel.beam(Vector3(-.044,-.203,.067*s),Vector3(0,-.122,.1*s),.016,"65392b")
	parcel.box(-.044,-.203,0,.025,.025,.15,"65392b")
	parcel.bake()

func weather_setup():
	add_child(rain)
	rain.amount=1470
	rain.emitting=false
	rain.lifetime=.83
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(10.,.2,10.)
	rain.direction=Vector3(.1,-1.,0.)
	rain.spread=3.
	rain.initial_velocity_min=11.
	rain.initial_velocity_max=15.
	var streak=QuadMesh.new()
	streak.size=Vector2(.021,.29)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://assets/rain_streak.gdshader")
	streak.material=mat
	rain.mesh=streak
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shower)
	var wav=AudioStreamWAV.new()
	wav.mix_rate=16000
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	data.resize(96000)
	var v=0.
	for j in 48000:
		v=v*.68+randf_range(-.23,.23)
		data.encode_s16(j*2,int(v*23000.))
	wav.data=data
	wav.loop_end=48000
	wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	shower.stream=wav
	shower.volume_db=-80
	shower.play()

func atmosphere():
	var hour=(m.minute+m.clock*5.)/60.
	var dist=absf(hour-12.5)
	sun.phase=smoothstep(4.35,6.13,dist)+smoothstep(6.13,7.6,dist)
	sun.clouds=[0.,.68,1.][m.weather]
	sun.grade()
	sun.sun.rotation_degrees.y+=clampf((hour-12.)*7.,-55.,55.)
	town.sea.set_shader_parameter("dusk",sun.night)
	town.sea.set_shader_parameter("rain_amount",1. if m.weather==2 else 0.)
	town.shader.set_shader_parameter("wet",1. if m.weather==2 else 0.)
	audio.outdoor(sun.night)
	for v in rides+[traffic]:
		v.lighting(town.evening,v==traffic or v.type==driving)
		v.kit.shader.set_shader_parameter("wet",1. if m.weather==2 else 0.)
	var outdoor_rain:bool=m.weather==2 and inside<0
	rain.emitting=outdoor_rain
	rain.visible=outdoor_rain
	shower.volume_db=(-21 if inside<0 else -33) if m.weather==2 else -80

func update_world():
	town.refresh()
	parcel.visible=m.job>=0 and driving<0 and seat<0
	watch.visible="watch" in m.wardrobe
	model.dress(look)
	for v in rides:
		v.visible=ledger.RIDES[v.type] in m.rides
		v.collision_layer=4 if v.visible else 0
	atmosphere()

func save_game():
	if !QA and !ledger.save():toast("Could not write save")

func transition(next):
	mode=next
	for npc in people:npc.talking=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if mode=="play" and !QA and !assessment else Input.MOUSE_MODE_VISIBLE
	if mode=="closet":
		selected=0
		wardrobe_angle=yaw
		for test in [0.,.785,-.785,1.57,-1.57,2.35,-2.35,PI]:
			ray.shape=globe
			ray.collision_mask=1
			ray.transform=Transform3D(Basis(),body.position+Vector3.UP*1.07)
			ray.motion=Vector3.BACK.rotated(Vector3.UP,yaw+test)*2.21
			if get_world_3d().direct_space_state.cast_motion(ray)[0]>.97:
				wardrobe_angle=yaw+test
				break
		recover=body.rotation.y
		body.rotation.y=wardrobe_angle
	elif recover!=null:
		body.rotation.y=recover
		recover=null
		save_game()


	if next!="play":
		cursor=0
		editing=""
		note_time=0.
		options()
	else:save_game()
func shutdown(code=0):
	booting=true
	shower.stop()
	shower.stream=null
	save_game()
	audio.silence()
	if DisplayServer.get_name()=="headless":OS.delay_msec(320)
	await get_tree().create_timer(.38,true,false,true).timeout
	get_tree().quit(code)

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and mode=="play" and !assessment and !QA:
		transition("pause")

func _input(e):
	if !is_node_ready():return
	if e is InputEventMouseMotion and mode=="play" and (Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or e.button_mask&MOUSE_BUTTON_MASK_RIGHT):
		yaw-=e.relative.x*.0032
		pitch=clamp(pitch-e.relative.y*.003,-1.1,.86)
	if e is InputEventMouseButton and e.pressed and mode=="play":
		if e.button_index==MOUSE_BUTTON_LEFT:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		elif e.button_index==MOUSE_BUTTON_WHEEL_UP:zoom=max(1.65,zoom-.32)
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom=min(5.,zoom+.32)
	if !(e is InputEventKey and e.pressed and !e.echo):return
	var k=e.physical_keycode if e.physical_keycode else e.keycode
	if k==KEY_F11:
		var win=get_window()
		win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		return

	if editing!="":
		if k==KEY_ESCAPE:editing=""
		elif k==KEY_ENTER:
			var value=buffer.strip_edges()
			if value!="":
				if editing=="store":toast(ledger.rename_business(focus_id,value))
				elif editing!="monogram":m[editing]=value
			if editing=="monogram":
				var letters=town.clean_monogram(value)
				if letters.is_empty():m.erase("monogram")
				else:m.monogram=letters
			editing=""
			commit()
		elif k==KEY_BACKSPACE:buffer=buffer.left(maxi(0,buffer.length()-1))
		elif editing=="monogram" and e.unicode>=32:
			buffer=town.clean_monogram(buffer+String.chr(e.unicode))
		elif e.unicode>=32 and buffer.length()<(24 if editing=="store" else 13):buffer+=String.chr(e.unicode)
		return
	if ui.business_key(k,e.shift_pressed):return
	if mode=="closet" and k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D] and cursor<8:
		look[cursor]=posmod(look[cursor]+(1 if k in [KEY_RIGHT,KEY_D] else -1),[5,7,5,5,6,5,2,4][cursor])
		model.dress(look)
		options()
		return
	if mode!="play":
		if k==KEY_ESCAPE or (mode=="map" and k==KEY_M) or (mode=="closet" and k==KEY_C) or (mode=="portfolio" and k==KEY_B):menu_back()
		elif k in [KEY_W,KEY_UP]:cursor=posmod(cursor-1,actions.size())
		elif k in [KEY_S,KEY_DOWN]:cursor=(cursor+1)%actions.size()
		elif k in [KEY_ENTER,KEY_E,KEY_SPACE]:choose(cursor)
		return
	match k:
		KEY_ESCAPE:transition("pause")
		KEY_M:transition("map")
		KEY_B:transition("portfolio")
		KEY_C:
			if seat<0 and driving<0:transition("closet")
		KEY_V:first=!first
		KEY_H:boot=14.
		KEY_E:
			closest()
			interact()
			closest()
		KEY_SPACE:
			if driving<0 and seat==-1 and body.is_on_floor():body.velocity.y=4.75

func menu_back():
	if mode in ["report","properties","expansion"] or (mode=="site" and business_return):
		business_return=false
		transition("portfolio")
	else:
		transition("play")

func toast(msg):
	note=msg
	note_time=3.2

func contacts():
	for i in 13:
		var root=body if i==0 else people[i-1]
		var at=root.position
		var h=clamp(1.-at.y,.15,1.)
		at.y=-10. if i==0 and driving>=0 else (.057 if i==0 or i==11 else .039)
		silhouette.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,root.rotation.y).scaled(Vector3(h,1,h)),at))

func camera_step():
	var close=mode=="closet"
	var fp=first and !close
	var offset=.31 if seat>=0 else 0.
	var focus=body.position+Vector3.UP*((1.07 if close else (1.61 if fp else 1.39))-offset)
	cam.rotation=Vector3(-.04 if close else pitch,wardrobe_angle if close else yaw,0.)
	var arm=cam.basis.z*(2.19 if close else zoom)
	if !close and seat<0:arm+=cam.basis.x*.37
	if !fp:
		ray.shape=globe
		ray.collision_mask=13
		ray.transform=Transform3D(Basis(),focus)
		ray.motion=arm
		var ratio=get_world_3d().direct_space_state.cast_motion(ray)[0]
		camera_clearance=minf(ratio,camera_clearance+.045)
		arm*=camera_clearance
	cam.position=focus if fp else focus+arm
	model.visible=!fp and arm.length()>.79


func _physics_process(dt):
	if !is_node_ready() or booting:return
	ui.queue_redraw()
	note_time-=dt
	if mode=="closet":
		model.motion(dt,0.,0.)
		if !shot_lock:camera_step()
	if mode!="play":return
	var p=body.position
	town.update_doors(p,dt)
	for npc in people:npc.walk(dt,p)
	contacts()
	boot-=dt
	elapsed+=dt
	ledger.advance(dt,inside)
	if m.minute!=last_tick:
		if last_tick!=-1:save_game()
		last_tick=m.minute
		town.refresh()
	recent-=dt
	if recent<0:
		atmosphere()
		recent=.19
	rain.global_position=p+Vector3.UP*8.
	street_life(dt)
	var move=Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	if QA or assessment:move=test_dir
	if driving>=0:
		var vehicle=rides[driving]
		vehicle.drive(dt,move,m.permits)
		body.position=vehicle.position
		body.rotation.y=vehicle.rotation.y
		model.motion(dt,0.,0.,true)
		if driving>=2:
			town.sea.set_shader_parameter("wake",Vector4(vehicle.position.x,vehicle.position.z,vehicle.basis.z.x,vehicle.basis.z.z))
			town.sea.set_shader_parameter("power",clampf(vehicle.speed*.12,0.,1.))
			town.sea.set_shader_parameter("beam",1.58 if driving==3 else 1.)
		if !shot_lock:
			yaw=lerp_angle(yaw,vehicle.rotation.y+PI,dt*4.)
			chase(vehicle,dt)
		closest()
		return
	var speed=5.55 if (Input.is_physical_key_pressed(KEY_SHIFT) or test_run) else 2.52
	var dir=Vector3(move.x,0,move.y).normalized().rotated(Vector3.UP,yaw)
	var turn=0.
	if seat<0 and (move.length_squared()>0. or body.velocity.length_squared()>.0001 or !body.is_on_floor()):
		body.velocity.x=move_toward(body.velocity.x,dir.x*speed,dt*26)
		body.velocity.z=move_toward(body.velocity.z,dir.z*speed,dt*26)
		body.velocity.y-=dt*15.
		body.move_and_slide()
		if move.length()>.01:
			var aim=atan2(dir.x,dir.z)
			turn=absf(angle_difference(body.rotation.y,aim))
			body.rotation.y=lerp_angle(body.rotation.y,aim,1-exp(-dt*14))
		footsteps+=p.distance_to(body.position)
		if footsteps>.91 and body.is_on_floor():
			audio.step.pitch_scale=randf_range(.8,1.24)
			audio.step.play()
			footsteps=0
	else:body.velocity=Vector3.ZERO
	model.motion(dt,Vector2(body.velocity.x,body.velocity.z).length(),turn,seat>=0)
	scene_check+=dt
	if body.position.distance_squared_to(last_pos)>.0016 or scene_check>.093 or seat>=0 or note_time>2.8:
		closest()
		last_pos=body.position
		scene_check=0.
	if body.position.y< -2.:spawn()
	if !shot_lock:camera_step()

func chase(v,dt):
	# Retract the camera when reversing against a building or rounding a corner.
	var at=v.position+Vector3.UP*(2.48 if v.type==3 else 1.68)
	var arm=-v.basis.z*(9. if v.type==3 else 6.3)+Vector3.UP*2.1
	ray.shape=globe
	ray.collision_mask=13
	ray.exclude=[v.get_rid()]
	ray.transform=Transform3D(Basis(),at)
	ray.motion=arm
	var ratio=get_world_3d().direct_space_state.cast_motion(ray)[0]
	ray.exclude=[]
	chase_clearance=minf(ratio,chase_clearance+dt*2.4)
	cam.position=at+arm*chase_clearance+Vector3.UP*(1.-chase_clearance)*1.4
	cam.look_at(v.position+Vector3.UP*1.1+v.basis.z*1.4)

func seat_driver(driver,v):
	driver.visible=true
	driver.scale=Vector3.ONE*v.FIT[v.type]
	driver.position=v.SEATS[v.type]-Vector3.UP*.48*driver.scale.y
	driver.hold=0.
	driver.anim.speed_scale=1.
	driver.anim.play("Sit",0.)
	driver.anim.advance(0.)

func leave_driver():
	if driving<0:return
	var vehicle=rides[driving]
	vehicle.speed=0.
	vehicle.braking=false
	vehicle.lighting(town.evening,false)
	town.sea.set_shader_parameter("power",0.)
	driving=-1
	body.collision_layer=2
	model.transform=Transform3D.IDENTITY
	model.visible=true
	parcel.visible=m.job>=0
	model.anim.play("Idle",0.)
	model.anim.advance(0.)

# Two straight lanes and semicircular ends, parameterized by distance.
func shuttle_pose(d):
	var r=1.83
	var half_lap=38.+PI*r
	var s=fposmod(d,half_lap*2.)
	var reverse=s>=half_lap
	if reverse:s-=half_lap
	var arc=maxf(0.,(s-38.)/r)
	var point=Vector3(minf(s,38.)-19.+r*sin(arc),0,r*cos(arc))
	if reverse:point=-point
	return Transform3D(Basis(Vector3.UP,PI/2+arc+(PI if reverse else 0.)),point)

func in_lane(p,margin):
	var local=traffic.transform.affine_inverse()*p
	return absf(local.x)<1.11+margin and local.z>-.35 and local.z<3.25+margin

func shuttle(dt):
	var blocked=in_lane(body.position,.39 if driving<0 else 1.21)
	for npc in people:
		if in_lane(npc.position,.37):blocked=true
	for v in rides:
		if v.visible and v.type<2:
			for end in [-1,0,1]:
				if in_lane(v.position+v.basis.z*end*v.hull.shape.size.z*.415,v.hull.shape.size.x*.53):blocked=true
	traffic.braking=blocked
	traffic.speed=move_toward(traffic.speed,0. if blocked else 3.6,dt*(10. if blocked else 3.))
	var step=traffic.speed*dt
	var next=shuttle_pose(shuttle_distance+step)
	# Check the full swept corner on tight turns, including parked vehicles.
	var probe=next.affine_inverse()*body.position
	if (absf(probe.x)<1.32 and absf(probe.z)<2.56) or traffic.test_move(next,Vector3.ZERO,null,.012,true):
		traffic.speed=0.
		traffic.braking=true
	else:
		shuttle_distance+=step
		traffic.transform=next
		traffic.roll(step,1. if absf(next.origin.x)>19. else 0.,dt)
	var visible_here=body.position.distance_squared_to(traffic.position)<31.*31.
	if shuttle_driver.visible!=visible_here:
		shuttle_driver.visible=visible_here
		shuttle_driver.anim.active=visible_here
	if visible_here:shuttle_driver.blink(dt)

func street_life(dt):
	shuttle(dt)
	for j in visitors.size():
		var v=visitors[j]
		var i=ledger.SHOPS[j]
		var b=ledger.shop(i)
		var site=town.sites[i][2]
		var phase=fmod(elapsed+j*3.,16.)
		var trading=body.position.distance_squared_to(site.origin)<1500. and (i>=11 or (!b.is_empty() and b.open))
		if v.visible!=trading:v.visible=trading
		if v.anim.active!=trading:v.anim.active=trading
		if !v.visible:continue
		var z=clampf(absf(phase-8.)*1.19-4.,-2.2,4.9)
		v.position=site*Vector3(0,0,z)
		v.rotation.y=site.basis.get_euler().y+(PI if phase<8. else 0.)
		v.motion(dt,1.2 if z> -2.19 else 0.,0.)
		if absf(z)<2.15:
			var door=town.doors[i]
			door[3]=1.
			door[0].rotation.y=rotate_toward(door[0].rotation.y,door[1]+1.63,dt*9.)

func closest():
	inside=-1
	nearby=-1
	prompt=""
	var p=body.position
	if driving>=0:
		prompt="Return to marina" if driving>=2 else "Park and exit"
		return
	if seat>=0:
		prompt="Stand up"
		return
	for i in town.sites.size():
		var site=town.sites[i]
		var a=site[2].affine_inverse()*p
		if abs(a.x)<site[3]*.5 and a.z<0 and a.z> -site[4]:
			inside=i
			nearby=i
		elif abs(a.x)<1.76 and a.z>=0 and a.z<2.4:nearby=i
	for v in rides:
		if !v.visible or inside>=0:continue
		var q=v.transform.affine_inverse()*p
		if (v.type<2 and absf(q.x)<2.4 and absf(q.z)<2.7) or (v.type>=2 and p.distance_to(v.position)<4.6):
			nearby=100+v.type
			prompt="Drive "+ledger.RIDES[v.type]
			return
	if nearby>=0:
		prompt="Deliver parcel   +$165" if nearby==m.job else ledger.catalog[nearby][0]
		if nearby==4 and m.job<0:prompt="Collect a parcel   /   $165 per delivery"
		return
	for i in town.seats.size():
		if i!=2 and town.seats[i].origin.distance_to(p)<1.63:
			nearby=50+i
			prompt="Sit down"
			return
	for i in people.size():
		if people[i].position.distance_to(p)<1.8:
			nearby=30+i
			prompt="Ask "+people[i].title+" for a tip"
			return
	if !m.permits and p.x>39 and absf(p.z)<6:prompt="Bridge   /   Open 2 shops and reach 20 reputation"

func interact():
	if driving>=0:
		var car=rides[driving]
		if driving>=2:
			car.reset_pad()
			body.position=Vector3(-52,.06,0)
		else:
			var found=false
			for side in [Vector3(1.67,0,0),Vector3(-1.67,0,0),Vector3(0,0,-2.95),Vector3(0,0,2.95)]:
				var pos=car.transform*side
				ray.shape=body.get_child(1).shape
				ray.transform=Transform3D(Basis(),pos+Vector3.UP*1.04)
				ray.motion=Vector3.ZERO
				ray.collision_mask=13
				if get_world_3d().direct_space_state.intersect_shape(ray,1).is_empty():
					body.position=pos+Vector3.UP*.06
					found=true
					break
			if !found:
				toast("Move to a wider parking spot")
				return
		leave_driver()
		camera_clearance=.31
		if m.job<0:model.act()
		return
	if seat>=0:
		body.position=town.seats[seat]*Vector3(0,.04,.92)
		seat=-1
		parcel.visible=m.job>=0
		return
	if nearby<0:return
	if nearby>=100:
		driving=nearby-100
		body.velocity=Vector3.ZERO
		body.collision_layer=0
		var v=rides[driving]
		body.position=v.position
		body.rotation.y=v.rotation.y
		parcel.visible=false
		chase_clearance=1.
		seat_driver(model,v)
		v.lighting(town.evening,true)
		return
	if nearby>=50:
		seat=nearby-50
		parcel.visible=false
		body.position=town.seats[seat].origin
		body.rotation.y=town.seats[seat].basis.get_euler().y
		return
	if nearby>=30:
		people[nearby-30].actor.act()
		toast(["Pier Cargo pays $165 per parcel.","Hire a manager for automatic orders and sales.","Two open shops and 20 reputation unlock Azure.","Buy a boat at Motor Pool. Board at West Marina."][(nearby-30)%4])
		return
	focus_id=nearby
	if m.job<0 and nearby!=4:model.act()
	if nearby==m.job or (nearby==4 and m.job<0):
		var result=ledger.transact(nearby,"deliver" if nearby==m.job else "pickup")
		guide=m.job if m.job>=0 else 1
		commit()
		toast(result)
	else:
		business_return=false
		transition("site")

func commit():
	audio.click.play()
	update_world()
	save_game()
	options()

func offer(label,id):
	actions.append([label,id])

func options():
	actions=[]
	if mode=="play":return
	if mode=="pause":
		offer("Back to the bay","back")
		offer("Sun shadows     ‹   "+SHADOWS[shadow_mode]+"   ›","shadows")
		offer("Save and return home","spawn")
		offer("Save and quit","quit")
	elif mode=="closet":
		for j in 8:offer(["Skin","Top","Hair color","Trousers","Hairstyle","Face","Jacket","Sneakers"][j]+"     ‹   "+str(look[j]+1)+"   ›","look")
		offer("Name     "+m.name,"name")
	elif mode=="map":
		for i in town.sites.size():offer(ledger.catalog[i][0],i)
		offer("West Marina",16)
	elif mode=="portfolio":
		offer("Brand      "+m.brand,"brand")
		var initials=town.clean_monogram(m.get("monogram",""))
		offer("Preset logo     "+ledger.LOGOS[m.logo],"logo")
		offer("Color      "+str(m.color+1)+" / 5","color")
		offer("Custom logo initials     "+("Set 1–3 letters or digits" if initials.is_empty() else initials),"monogram")
		for i in ledger.SHOPS:
			var b=ledger.shop(i)
			if !b.is_empty():
				offer("%s  /  %s"%[b.name,"Trading" if b.open else "Closed"],"shop:%d"%i)
		offer("Find your next branch","nav:expansion")
		offer("Homes, vehicles & headquarters","nav:properties")
		offer("City map","map")
	elif mode=="properties":
		for row in PORTFOLIO.rows(self):offer(row.label,row.id)
	elif mode=="expansion":
		for i in ledger.SHOPS:
			var d=ledger.catalog[i]
			if !ledger.shop(i).is_empty():continue
			var accessible=i<10 or m.permits
			var price="Lease $%d / buy $%d"%[d[2],d[3]] if accessible else "Azure crossing locked"
			offer("%s  /  %s"%[d[0],price],"track:%d"%i if accessible else "crossing_locked")
	elif mode=="report":
		offer("Track this branch","track:%d"%focus_id)
	elif mode=="site":
		var i=focus_id
		var d=ledger.catalog[i]
		var b=ledger.shop(i)
		if i in ledger.SHOPS:
			if b.is_empty():
				offer("Lease    $%d   + $2 / interval"%d[2],"rent")
				offer("Buy premises    $%d"%d[3],"buy")
				if i>=11:offer("Buy trading business    $%d"%(d[3]+450),"takeover")
			else:
				offer("Close temporarily" if b.open else "Open for trading","close" if b.open else "open")
				offer("Buy 10 %s    $%d"%[{"Retail":"items","Cafe":"ingredients","Apparel":"fabric"}[d[1]],d[4]*10],"stock")
				if d[1]=="Apparel":offer("Sew fabric into clothes","make")
				if d[1]=="Cafe":offer("Prep up to 5 servings    $2 each","prep")
				if b.staff<3:offer("Hire    $25   + $2 / interval","hire")
				if b.staff:
					offer("Remove manager" if b.manager else "Appoint manager    + $3 / interval","manager")
					offer("Dismiss one employee","fire")
				if b.level<2:offer("Add %s    $%d"%[d[7+b.level],180*(1+b.level)],"upgrade")
				if b.tenure=="Lease":offer("Buy freehold    $%d"%d[3],"buy")
				offer("Rename location","store")
			if d[1]=="Apparel":
				if "watch" not in m.wardrobe:offer("Gold watch    $240","watch")
				if "outfit" not in m.wardrobe:offer("Club jacket & gold soles    $90","outfit")
		elif i==3:
			for j in 4:
				var ride=ledger.RIDES[j]
				offer(ride+("     Recall" if ride in m.rides else "    $"+str(ledger.COST[j])),ride)
		elif i==4:offer("Track drop-off",m.job if m.job>=0 else 4)
		elif i==10:
			if m.hq<3:offer("Buy headquarters    $4200" if m.hq==0 else "Refit headquarters    $850","hq")
			if m.hq:offer("Manage network","portfolio")
			offer("Network map","map")
		elif i==9:offer("Locate Pier Cargo",4)
		elif i!=5 and str(i) not in m.homes:offer("Buy and move in    $%d"%d[3],"home")
		else:
			offer("Set as home","move")
			if i!=5 and m.homes[str(i)]<2:offer("Furnish home    $150","decorate")
			offer("Rest until morning","rest")
	var return_to_network=mode in ["report","properties","expansion"] or (mode=="site" and business_return)
	offer("Back to network" if return_to_network else "Close","back")
	cursor=clampi(cursor,0,actions.size()-1)

func choose(j):
	if j<0 or j>=actions.size():return
	cursor=j
	var op=actions[j][1]
	if op is int:
		if mode=="portfolio" and m.hq>0:
			focus_id=op
			transition("site")
		else:
			guide=op
			transition("play")
		return
	if op.begins_with("track:"):
		var target=int(op.get_slice(":",1))
		if target>=0 and target<=town.sites.size():
			guide=target
			transition("play")
		return
	if op.begins_with("shop:") and mode=="portfolio":
		var id=int(op.get_slice(":",1))
		if id in ledger.SHOPS and !ledger.shop(id).is_empty():
			focus_id=id
			business_return=m.hq>0
			transition("site" if business_return else "report")
		return
	match op:
		"quit":shutdown()
		"back":menu_back()
		"nav:properties":transition("properties")
		"nav:expansion":transition("expansion")
		"crossing_locked":toast("Open 2 businesses and reach 20 reputation")
		"shadows":
			set_shadows((shadow_mode+1)%SHADOWS.size())
			if !QA:
				var settings=ConfigFile.new()
				settings.set_value("video","shadows",shadow_mode)
				if settings.save(DISPLAY_PREFS)!=OK:toast("Display setting applies for this session")
			options()
		"spawn":
			seat=-1
			leave_driver()
			parcel.visible=m.job>=0
			body.collision_layer=2
			spawn()
			transition("play")
		"map","portfolio":transition(op)
		"name","brand","store","monogram":
			editing=op
			buffer=town.clean_monogram(m.get("monogram","")) if op=="monogram" else ""
		"logo","color":
			if op=="logo":m.erase("monogram")
			m[op]=(m[op]+1)%(4 if op=="logo" else 5)
			commit()
		"look":
			look[j]=(look[j]+1)%[5,7,5,5,6,5,2,4][j]
			commit()
		"rest":
			var ticks=48-int(m.minute/30)+16
			if m.minute<480:ticks-=48
			for k in ticks:ledger.tick(-1)
			m.clock=0.
			transition("play")
			commit()
		_:
			if op in m.rides:
				rides[ledger.RIDES.find(op)].reset_pad()
				toast("Returned to its original berth or parking bay")
			else:
				var before=m.permits
				var result=ledger.transact(focus_id,op)
				if !before and m.permits:result="Azure crossing unlocked"
				toast(result)
				if op=="open" and ledger.shop(focus_id).open:guide=-1
			commit()

