extends SceneTree
var checks:=0
var failures:Array[String]=[]
func _initialize()->void:
	call_deferred("run")
func expect(condition:bool, label:String)->void:
	checks+=1
	if not condition:failures.append(label)
func run()->void:
	var guard:=OS.get_environment("P4_QA_DATA")
	if guard.is_empty() or not guard.is_absolute_path() or OS.get_environment("XDG_DATA_HOME")!=guard:
		printerr("Set P4_QA_DATA to your freshly isolated XDG_DATA_HOME.")
		quit(2)
		return
	var town=load("res://src/town.gd").new()
	town.ledger=load("res://src/ledger.gd").new()
	root.add_child(town)
	await process_frame
	await physics_frame
	var spots:Array=[]
	var checks_at_sites:Array=[]
	for id in [1,4,12]:
		var l:SpotLight3D=town.get_node_or_null("ArrivalLight_%s"%id)
		expect(l!=null,"existing entry %s replaced by practical"%id)
		if l==null:continue
		spots.append(l)
		var site:Transform3D=town.sites[id][2]
		var foot:=site.affine_inverse()*l.global_position
		expect(absf(foot.x)<.005 and foot.y>2.08 and foot.y<2.70 and foot.z>.33 and foot.z<.85,"fixture height/about old doorway %s"%id)
		var axis:=-l.global_transform.basis.z
		expect(axis.dot(Vector3.DOWN)>.82,"fixture aims down toward associated apron %s"%id)
		expect(l.spot_range>4. and l.spot_range<4.801 and l.spot_angle<45.,"narrow local light range %s"%id)
		expect(not l.shadow_enabled and l.distance_fade_enabled,"stable optional-shadow load %s"%id)
		expect(l.light_color.r>l.light_color.b+.20,"warm practical retains color contrast %s"%id)
		var aim=site * Vector3(0.,.23,foot.z+1.12)
		var ray:=PhysicsRayQueryParameters3D.create(l.global_position,aim)
		var hit=root.world_3d.direct_space_state.intersect_ray(ray)
		expect(hit.is_empty(),"no solid blocks pavement light beam for %s"%id)
		for other in [1,4,12]:
			if other==id:continue
			var other_origin:Vector3=town.sites[other][2].origin
			expect(other_origin.distance_to(l.global_position)>l.spot_range,"disjoint work area %s→%s"%[id,other])
		checks_at_sites.append([id,str(foot),l.spot_range,l.spot_angle,hit.is_empty()])
	expect(spots.size()==3,"exact number of replaced practical lights")
	expect(town.sites.size()==16,"all 16 stable sites")
	for phase in [0.0,.31,1.0,0.0]:
		town.lighting(phase)
		for l in spots:
			expect(l.visible==(phase>.008),"scheduled practical visibility")
			expect((l.light_energy<.001 if phase==0. else l.light_energy>0.),"scheduled practical energy")
	print("HOTSO_PRACTICAL_POSITIONS "+JSON.stringify(checks_at_sites))
	print("HOTSO_PRACTICAL_CHECKS ",checks," FAILURES ",JSON.stringify(failures))
	await process_frame
	town.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
