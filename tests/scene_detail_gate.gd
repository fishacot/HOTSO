extends SceneTree
## Real Godot scene/physics, but no rendered output in a headless run.
## Use an isolated XDG_DATA_HOME equal to P4_QA_DATA.
const SOURCE_PINS={
	"src/main.gd":"93cf404bcc3cb4559b6a9ce076596ce2539c678e62a89e104162de60768d12e1",
	"src/ledger.gd":"dc795544b551fbbce014e5dcd3f1150a8a01a1385b9c903def8b4aa0ed5ed27a",
	"src/ride.gd":"a82bb237ef65d19fdce0d1981c0a3d593ef839547516010db101d34399c94fc8",
	"project.godot":"d13fedaf204a324f508b4ae398611225691e9045d326d5df661d43f0f1c00a7b",
	"resources/locations.json":"da059110444c81c6789b96431437f368e7da4380d3a0fb12b4953e89ec061e87",
	"assets/locals.glb":"1ae9b1460968e8be9fff90e9edb76ce34db0c0062d8d44a2887fe5b4f2e89ad5",
	"assets/architecture.glb":"9b8f9d8dbaf6fa8b9aabc481d96b299603b59eea3a47a87f5e4347c90d8a4b93",
}
const COLLIDERS="f5d14a88e32469adb9b73f125db0a52b74dfa7e7f255230a60932bfddb0bcc5b"
const SITE_GEOMETRY="7e49befc807561ef951675c8c4f7625a97ffabf1212307fe324b7be0f2ac01f3"
const BASELINE_PAINT_INSTANCES=28069
const REGION_CENTERS={
	"sol_frontage":Vector3(0,1,-6.4),
	"sol_service_rear":Vector3(0,1,-13.8),
	"azure_frontage":Vector3(150,1,-8.),
	"sol_residential":Vector3(-28.6,1.,17.),
	"azure_residential":Vector3(161,1.,22.),
	"marina":Vector3(-55,1,0),
	"bridge":Vector3(91,1,0),
	"plaza":Vector3(150,1,14.),
}
const WATCH_POINTS={
	"sol_frontage":Vector3(0,1.5,-4.1),
	"lime_interior":Vector3(-11.94,1.5,-11.),
	"mango_interior":Vector3(0.,1.5,-12.),
	"reef_interior":Vector3(11.94,1.5,-12.),
	"residence":Vector3(-28.,1.5,7.),
	"marina":Vector3(-49.,1.5,0.),
	"causeway":Vector3(93.,1.5,0.),
	"plaza":Vector3(151.,1.5,8.),
	"azure_frontage":Vector3(151.,1.5,-5.),
	"azure_hall":Vector3(150.,1.5,-18.),
	"pearl_interior":Vector3(132.,1.5,-13.),
}
var game
var checks:=0
var errors:Array[String]=[]
var metrics:={}
var candidate:=false

class TraceTown extends "res://src/town.gd":
	var emitted=[]
	func bake_parts(parent):
		for bucket in sets:
			for entry in sets[bucket]:
				var t:Transform3D=entry[0]
				emitted.append([bucket.y%DETAIL,t,entry[1]])
		super.bake_parts(parent)

func _initialize():
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok and not errors.has(label):errors.append(label)

func run():
	var allowed:=OS.get_environment("P4_QA_DATA").simplify_path()
	if allowed=="" or not allowed.is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(allowed+"/"):
		printerr("Refusing to boot from any existing user save directory.")
		quit(2)
		return
	candidate="--scene-candidate" in OS.get_cmdline_user_args()
	for path in SOURCE_PINS:
		check(FileAccess.get_sha256("res://"+path)==SOURCE_PINS[path],"protected byte comparison "+path)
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
	print("HOTSO_SCENE_METRICS ",JSON.stringify(metrics))
	print("HOTSO_SCENE_CHECKS ",checks," FAILURES ",JSON.stringify(errors))
	await game.shutdown(0 if errors.is_empty() else 1)

func collisions():
	var items:=[]
	for shape in game.town.find_children("*","CollisionShape3D",true,false):
		items.append([shape.global_transform,shape.shape.get_class(),shape.shape.get_debug_mesh().get_aabb()])
	var sites:=[]
	var doors:=[]
	for site in game.town.sites:
		sites.append([site[0],site[2],site[3],site[4]])
	for door in game.town.doors:
		doors.append([door[0].global_position,door[1]])
	var coll_hash:=digest(items)
	var site_hash:=digest(sites)
	check(coll_hash==COLLIDERS,"exact original world collider geometry")
	check(site_hash==SITE_GEOMETRY,"exact IDs, transforms and footprints for 16 sites")
	metrics["physics"]={"total_collision_shapes":items.size(),"collision_hash":coll_hash,"site_anchors":site_hash,"physical_doors":doors.size(),"door_hash":digest(doors),"seats":game.town.seats.size(),"seat_hash":digest(game.town.seats),"npc_route_hash":digest(Array(game.town.route))}
	var route_tests:=[]
	for i in [5,6,7,8,14,15]:
		var t=game.town.sites[i][2]
		route_tests.append(["home "+str(i),[t*Vector3(0,0,4.68),t*Vector3(0,0,1.1)]])
	for i in [8,14,15]:
		var site=game.town.sites[i]
		var t=site[2]
		var d=site[4]
		route_tests.append(["bathroom "+str(i),[t*Vector3(0,0,-.887),t*Vector3(0,0,1.512-d),t*Vector3(1.988-site[3]*.5,0,1.512-d),t*Vector3(1.988-site[3]*.5,0,2.08-d)]])
		route_tests.append(["bedroom "+str(i),[t*Vector3(0,0,-1.),t*Vector3(0,0,4.817-d),t*Vector3(1.91,0,4.817-d),t*Vector3(1.91,0,3.17-d)]])
	for i in game.town.seats.size():route_tests.append(["bench exit "+str(i),[game.town.seats[i]*Vector3(0,0,.92)]])
	route_tests.append(["marina",[Vector3(-41,0,0),Vector3(-57,0,0)]])
	route_tests.append(["plaza",[Vector3(151,0,22.812),Vector3(151,0,6.)]])
	check(metrics["physics"]["door_hash"]=="41f574b0476040092d597303837d38997855e2f1c34334636600b6e9d34eb09b","16 canonical hinged doorway positions and closed angles")
	check(metrics["physics"]["seat_hash"]=="9f4a7ce8a7981b87e272c9a7b805c2ff2d27f301049809a705f50b36f09751e2","8 original bench anchors")
	check(metrics["physics"]["npc_route_hash"]=="7d8c81247e0396c0ce13a3d20ad32b4403fa9be0488143f949c21abd6ce03067","original NPC street waypoints")
	for r in route_tests:walk_clear(r[0],r[1])
	metrics["physics"]["route_tests"]=route_tests.size()

func walk_clear(label:String,points:Array):
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=game.body.get_child(1).shape
	query.collision_mask=1
	var world=get_root().world_3d.direct_space_state
	for i in points.size():
		query.transform=Transform3D(Basis(),points[i]+Vector3.UP*.998)
		query.motion=Vector3.ZERO
		check(world.intersect_shape(query,1).is_empty(),"clear capsule at "+label+" "+str(i))
		if i+1<points.size():
			query.motion=points[i+1]-points[i]
			check(world.cast_motion(query)[0]>=.999,"clear capsule travel "+label+" "+str(i))

func geometry():
	var zone:={}
	for key in REGION_CENTERS:zone[key]=0
	var source_ids={}
	var oob:=0
	for part in game.town.emitted:
		var t:Transform3D=part[1]
		if not t.is_finite() or t.basis.determinant()==0.:oob+=1
		if part[0]==4:continue
		var id:=roundi(part[2].a)
		source_ids[id]=source_ids.get(id,0)+1
		for key in REGION_CENTERS:
			var p:Vector3=REGION_CENTERS[key]
			var radius:=18. if key!="bridge" else 41.
			if t.origin.distance_to(p)<radius:zone[key]+=1
	var mesh_counts:={}
	var multi_objects:=0
	for mesh in game.town.find_children("*","MultiMeshInstance3D",true,false):
		var key:String=mesh.material_override.shader.resource_path.get_file().get_basename() if mesh.material_override is ShaderMaterial else str(mesh.material_override)
		mesh_counts[key]=mesh_counts.get(key,0)+mesh.multimesh.instance_count
		multi_objects+=1
	var actual_labels=game.town.find_children("*","Label3D",true,false)
	var road_labels=[]
	for label in actual_labels:road_labels.append([label.text,label.global_position])
	metrics["visual_geometry"]={"emitted_recipe_instances":game.town.emitted.size(),"material_ids":source_ids,"zones":zone,"actual_render_instance_counts":mesh_counts,"multimesh_objects":multi_objects,"labels":actual_labels.size(),"label_hash":digest(road_labels),"non_finite_count":oob}
	check(oob==0,"finite nondegenerate decorative transforms")
	check(source_ids.size()>=17,"17 city surface classes retained")
	check(multi_objects<=1050,"bounded batched draw objects, not measured calls")
	var paint_count:int=mesh_counts.get("paint",0)
	if candidate:check(paint_count>BASELINE_PAINT_INSTANCES,"candidate visibly emits new geometry")
	check(paint_count<=int(BASELINE_PAINT_INSTANCES*1.16),"bounded scene instance growth <=16%")
	check(actual_labels.size()<280,"bounded Label3D count")

func lighting():
	var sun=game.sun.sun
	var env=game.sun.environment
	var lamps:Array=game.town.find_children("*","Light3D",true,false)
	var snapshots={}
	var phased=["clear_day","cloudy_day","golden","night"]
	for i in phased.size():
		game.sun.phase=[0.,0.,1.,2.][i]
		game.sun.clouds=[0.,.85,.12,0.][i]
		game.sun.grade()
		var local_total:=0
		var local_shadows:=0
		var fade_safe:=0
		var at={}
		for key in WATCH_POINTS:at[key]=0
		for lamp in lamps:
			if not lamp.visible or lamp.light_energy<=.005:continue
			local_total+=1
			if lamp.shadow_enabled:local_shadows+=1
			if lamp.distance_fade_enabled:fade_safe+=1
			var reach:float=lamp.omni_range if lamp is OmniLight3D else (lamp.spot_range if lamp is SpotLight3D else 0.)
			for key in WATCH_POINTS:
				var probe:Vector3=WATCH_POINTS[key]
				if lamp.global_position.distance_to(probe)<=reach:at[key]+=1
		snapshots[phased[i]]={"sun":sun.light_energy,"sun_rotation":sun.rotation_degrees,"fog":env.fog_density,"ambient":env.ambient_light_energy,"exposure":env.tonemap_exposure,"total_lit":local_total,"local_shadows":local_shadows,"faded":fade_safe,"potentially_lit_at_probes":at,"fog_energy":env.fog_light_energy}
		check(is_finite(sun.light_energy) and sun.light_energy>0. and sun.light_energy<3.6,"finite controlled sun "+phased[i])
		check(env.tonemap_exposure>.55 and env.tonemap_exposure<1.55,"tonemap working range "+phased[i])
		check(local_shadows<=6,"at most six local shadow casters "+phased[i])
		check(at.values().max()<=10,"worst sampled local light overlap <=32 "+phased[i])
		check(fade_safe>=local_total-4,"nearly all local lights distance-limited "+phased[i])
	check(snapshots.night.sun<snapshots.clear_day.sun*.7,"credible full night sun reduction")
	check(snapshots.cloudy_day.sun<snapshots.clear_day.sun,"overcast sun reduction")
	check(snapshots.night.total_lit>snapshots.clear_day.total_lit,"actual switchable night lighting")
	metrics["lighting_phases"]=snapshots
	metrics["local_light_nodes"]=lamps.size()
	metrics["directional_shadow_max_distance"]=sun.directional_shadow_max_distance
	check(lamps.size()<=145,"local light node budget <=145")
	if candidate:spot_cones()

func spot_cones():
	var stats={}
	for site in [1,4,12]:
		var lamp=game.town.find_child("ArrivalLight_"+str(site),true,false)
		check(lamp is SpotLight3D,"named entrance pool "+str(site))
		if not (lamp is SpotLight3D):continue
		var position:Vector3=lamp.global_position
		var entry:Transform3D=game.town.sites[site][2]
		var frontage:Vector3=entry*Vector3(0,.20,1.85)
		var aim:Vector3=-lamp.global_transform.basis.z
		var dot:=aim.normalized().dot((frontage-position).normalized())
		var former_omni=false
		var old_pos:Vector3=entry*Vector3(0.,2.17,1.1)
		for item in game.town.after_dark:
			if item[0] is OmniLight3D and item[0].global_position.distance_to(old_pos)<.001:former_omni=true
		check(not former_omni,"old broad fixture replaced "+str(site))
		check(dot>.95 and aim.y<-.80 and lamp.spot_range>=4. and lamp.spot_range<=5.,"focused entrance cone "+str(site))
		check(not lamp.shadow_enabled and lamp.distance_fade_enabled and lamp.light_energy>1.,"night energy without costly shadow "+str(site))
		stats[site]={"aim_dot":dot,"range":lamp.spot_range,"energy_night":lamp.light_energy,"fade":lamp.distance_fade_begin}
	metrics["arrival_spots"]=stats

func digest(object:Array)->String:
	return str(object).sha256_text()
