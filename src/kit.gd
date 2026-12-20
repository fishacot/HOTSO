extends Node3D
# Coordinates inside each module are metres, with the storefront facing +Z.
const ink="283241"
const chalk="ffedcc"
const cream="f2d5a2"
const steel="596475"
const wood="ab6740"
const gold="ffbd3e"
const red="d44931"
const leaf="77963e"
const teal="247976"
const dark="403033"
const blue="437d9e"
const pane="416376"
const stone="afaa98"
const green="448054"
var origin=Transform3D.IDENTITY
var sets={}
var shapes=[]
var windows={}
var solid=StaticBody3D.new()
var shader=ShaderMaterial.new()
var face=SystemFont.new()
var seats=[]
var sites=[]
var targets=[]
var doors=[]
var lights=[]
var glass=ShaderMaterial.new()
var after_dark=[]
var contacts=ShaderMaterial.new()
var door_skin=ShaderMaterial.new()
# Reserve a separate cell range for detail meshes, including the GLB library.
const DETAIL=64
var moving=false
var small=false
var evening=0.
var base=Transform3D.IDENTITY

func init_kit():
	add_child(solid)
	face.font_names=["Arial Black","Impact","Arial"]
	face.font_weight=900
	shader.shader=preload("res://assets/paint.gdshader")
	glass.shader=preload("res://assets/glass.gdshader")
	contacts.shader=preload("res://assets/contact.gdshader")
	door_skin.shader=shader.shader
	door_skin.set_shader_parameter("object_space",true)
	for mat in [shader,door_skin,glass]:
		mat.set_shader_parameter("masks",preload("res://assets/surface_masks.png"))
	shapes=[BoxMesh.new(),CylinderMesh.new(),SphereMesh.new(),CylinderMesh.new(),PlaneMesh.new()]
	for i in [1,3]:
		shapes[i].height=1
		shapes[i].radial_segments=12 if i==1 else 9
		shapes[i].rings=0
	shapes[4].size=Vector2.ONE
	shapes[3].top_radius=.07
	shapes[2].radial_segments=7
	shapes[2].rings=2

func module(x,z,yaw=0.0):
	origin=Transform3D(Basis(Vector3.UP,yaw),Vector3(x,0,z))
	base=origin

func put(shape,p,size,c,rot=Vector3.ZERO,k=0,block=false):
	var tr=origin*Transform3D(Basis.from_euler(rot),p)
	if block:
		collide(tr,size)
		if p.y<1.1 and size.y>.29 and size.x*size.z<15.:
			shade(p.x,p.z,size.x+.59,size.z+.59,.044,.32)
	var cell=Vector3i(floor(tr.origin.x/14),shape+(DETAIL if small or (size.length_squared()<.19 and k!=4) else 0),floor(tr.origin.z/14))
	if moving:cell=Vector3i(0,cell.y,0)
	if !sets.has(cell):sets[cell]=[]
	if k==0:
		if c==wood or c in ["b69570","844930","a05736","8d5637"]:k=5
		elif c==steel or c in ["526b74","bcb9a9"]:k=11
		elif c in [pane,"263d4f","2f4652","477992","26455c","417789","426178","56858b","245775"]:k=13
		elif c==stone:k=1
		elif size.y<.03 and size.z>.06 and p.y<.03 and c in [chalk,cream,"dba852","f0bc50","ffc444"]:k=15
	var tint=Color(c).srgb_to_linear()
	tint.a=k
	sets[cell].append([tr.scaled_local(size),tint])

func bake():
	# Group static and vehicle glazing by local cell, sharing the depth-free
	# glass shader. Door panes stay separate because their hinges move.
	bake_glass()
	bake_parts(self)

func bake_glass():
	for key in windows:
		var list=windows[key]
		var group=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=shapes[0]
		mm.instance_count=list.size()
		for j in list.size():mm.set_instance_transform(j,list[j])
		group.multimesh=mm
		group.material_override=glass
		group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.visibility_range_end=36.
		group.visibility_range_end_margin=3.
		add_child(group)
	windows.clear()

func bake_parts(parent):
	shader.set_shader_parameter("object_space",moving)
	for cell in sets:
		var list=sets[cell]
		var mesh_type=cell.y%DETAIL
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_custom_data=true
		mm.mesh=shapes[mesh_type]
		mm.instance_count=list.size()
		for i in list.size():
			mm.set_instance_transform(i,list[i][0])
			mm.set_instance_custom_data(i,list[i][1])
		var obj=MultiMeshInstance3D.new()
		obj.multimesh=mm
		if cell.y in [1,3]:obj.visibility_range_end=92.
		obj.material_override=contacts if mesh_type==4 else shader
		if cell.y<DETAIL and mesh_type!=4 and min(abs(cell.x),abs(cell.x-10))>4:
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mesh_type==4 or cell.y>=DETAIL:
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			obj.visibility_range_end=28. if mesh_type==4 else 32.
			obj.visibility_range_end_margin=3.
		elif mesh_type==2:
			obj.visibility_range_end=82.

		parent.add_child(obj)
	sets.clear()

func collide(tr,size,parent=solid):
	var cs=CollisionShape3D.new()
	cs.shape=BoxShape3D.new()
	cs.shape.size=size
	cs.transform=tr
	parent.add_child(cs)

func box(x,y,z,w,h,d,c,b=false,k=0,rot=Vector3.ZERO):
	put(0,Vector3(x,y,z),Vector3(w,h,d),c,rot,k,b)

func cyl(x,y,z,w,h,c,rot=Vector3.ZERO,k=0):
	put(1,Vector3(x,y,z),Vector3(w,h,w),c,rot,k)

func ball(x,y,z,w,h,d,c,k=0,rot=Vector3.ZERO):
	put(2,Vector3(x,y,z),Vector3(w,h,d),c,rot,k)

func beam(a,b,w,c):
	var delta=b-a
	var axis=Vector3.UP.cross(delta.normalized())
	var r=Basis(axis.normalized(),Vector3.UP.angle_to(delta)).get_euler() if axis.length()>.001 else Vector3.ZERO
	put(0,(a+b)*.5,Vector3(w,delta.length()+.012,w),c,r)

func panel(parent,p,size,material):
	var o=MeshInstance3D.new()
	o.mesh=BoxMesh.new()
	o.mesh.size=size
	o.position=p
	o.material_override=material
	parent.add_child(o)
	return o

func signboard(x,y,z,msg,height,color=chalk,yaw=0.0):
	var l=Label3D.new()
	l.font=face
	l.text=msg
	l.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.visibility_range_end=23. if height<.29 else 73.
	l.font_size=104
	l.pixel_size=height/78.
	l.outline_size=0
	l.modulate=Color(color)
	l.double_sided=false
	l.transform=origin*Transform3D(Basis(Vector3.UP,yaw),Vector3(x,y,z))
	l.alpha_cut=Label3D.ALPHA_CUT_DISCARD
	l.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(l)
	return l

func bulb(x,y,z,w=4.5,power=2.0):
	var lamp=OmniLight3D.new()
	lamp.light_color=Color("ffc281")
	lamp.position=origin*Vector3(x,y,z)
	lamp.light_energy=power*1.14
	lamp.omni_attenuation=1.29
	lamp.omni_range=w
	lamp.distance_fade_enabled=true
	lamp.distance_fade_begin=19.
	lamp.distance_fade_length=8.
	add_child(lamp)
	lights.append(lamp)

func shade(x,z,w,d,y=.042,strength=.34):
	var tr=origin.translated_local(Vector3(x,y,z))
	var cell=Vector3i(floor(tr.origin.x/14),4,floor(tr.origin.z/14))
	if !sets.has(cell):sets[cell]=[]
	sets[cell].append([tr.scaled_local(Vector3(w,1.,d)),Color(.033,.023,.038,strength)])

func lantern(x,y,z,reach,power,soft="ffbd79"):
	var l=OmniLight3D.new()
	l.position=origin*Vector3(x,y,z)
	l.light_color=Color(soft)
	l.light_energy=0.
	l.omni_range=reach
	l.omni_attenuation=1.06
	l.distance_fade_enabled=true
	l.distance_fade_begin=25.
	l.distance_fade_length=9.
	add_child(l)
	after_dark.append([l,power])

func lighting(v):
	evening=v
	for surface in [shader,glass,door_skin]:
		surface.set_shader_parameter("evening",v)
	for pair in after_dark:
		pair[0].light_energy=v*pair[1]
		pair[0].visible=v>.008

func entry(x,c,residence):
	var hinge=AnimatableBody3D.new()
	hinge.sync_to_physics=false
	hinge.transform=origin.translated_local(Vector3(x-.72,0,.08))
	add_child(hinge)
	var pieces=[
		[.72,.38,0.,1.43,.76,.105,c],[.72,2.16,0.,1.43,.2,.105,c],
		[.09,1.41,0.,.18,1.32,.105,c],[1.34,1.41,0.,.18,1.32,.105,c],
		[.72,.09,0.,1.35,.134,.119,steel],[.72,.769,0.,1.41,.066,.138,ink],
		[.72,2.053,0.,1.41,.057,.136,ink]]
	for s in [-1.,1.]:
		pieces.append([1.323,1.078,.064*s,.103,.323,.022,ink])
		pieces.append([1.256,1.149,.128*s,.214,.042,.049,gold])
		pieces.append([1.325,1.149,.091*s,.058,.058,.109,gold])
		pieces.append([.72,.443,.062*s,1.172,.388,.024,ink])
		pieces.append([.72,.443,.078*s,1.11,.337,.022,c])
		if residence:
			pieces.append([.72,1.414,.041*s,.052,1.289,.043,chalk])
			pieces.append([.72,1.414,.041*s,1.13,.053,.043,chalk])
	for y in [.28,1.1,1.97]:pieces.append([.042,y,0.,.065,.123,.159,steel])
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=shapes[0]
	mm.instance_count=pieces.size()
	for i in pieces.size():
		var a=pieces[i]
		mm.set_instance_transform(i,Transform3D(Basis().scaled(Vector3(a[3],a[4],a[5])),Vector3(a[0],a[1],a[2])))
		var tint=Color(a[6]).srgb_to_linear()
		tint.a=0.
		mm.set_instance_custom_data(i,tint)
	var obj=MultiMeshInstance3D.new()
	obj.multimesh=mm
	obj.material_override=door_skin
	hinge.add_child(obj)
	var window=panel(hinge,Vector3(.72,1.41,0),Vector3(1.1,1.26,.022),glass)
	window.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	collide(Transform3D(Basis(),Vector3(.72,1.12,0)),Vector3(1.43,2.24,.105),hinge)
	doors.append([hinge,hinge.rotation.y,origin*Vector3(x,0,0),0.])
	for s in [-1,1]:
		box(x+s*.8,1.16,0,.13,2.32,.38,chalk)
		box(x+s*.87,1.16,.168,.085,2.32,.09,ink)
	box(x,2.31,0,1.75,.13,.38,chalk)
	box(x,2.395,.143,1.95,.09,.245,ink)
	box(x,.027,.61,1.61,.042,.81,dark)
	box(x,.05,.61,1.49,.009,.73,"845838",false,5)
	lantern(x,2.17,1.1,3.91,1.89)
	
func update_doors(p,dt):
	for door in doors:
		var dist=p.distance_squared_to(door[2])
		if dist>6.51 and door[3]==0. and absf(angle_difference(door[0].rotation.y,door[1]))<.0001:continue
		if dist<3.61:door[3]=1.
		elif dist>6.51:door[3]=0.
		var goal=door[1]+door[3]*1.63
		var angle=door[0].rotation.y
		if absf(angle_difference(angle,goal))>.0001:
			door[0].rotation.y=rotate_toward(angle,goal,dt*6)

# Closed hard-surface sections with chamfered corners. Each row describes
# height, half beam, aft and forward limits, and the corner setback.
func shell(rows,c,scale_factor=1.,material=16,bow=false):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	for r in rows:
		var y=r[0]
		var w=r[1]
		var a=r[2]
		var b=r[3]
		var t=r[4]
		var loop=[Vector3(-w+t,y,a),Vector3(w-t,y,a),Vector3(w,y,a+t),
			Vector3(w,y,b-(1.62 if bow else t)),Vector3(w*(.69 if bow else 1.-t/w),y,b-(.63 if bow else 0.)),
			Vector3(w*.18,y,b),Vector3(-w*.18,y,b),Vector3(-w*(.69 if bow else 1.-t/w),y,b-(.63 if bow else 0.)),
			Vector3(-w,y,b-(1.62 if bow else t)),Vector3(-w,y,a+t)]
		for j in loop.size():
			var k=(j+1)%loop.size()
			if prev.is_empty():
				for v in [Vector3(0,y,0),loop[k],loop[j]]:st.add_vertex(v)
			else:
				for v in [prev[j],prev[k],loop[k],prev[j],loop[k],loop[j]]:st.add_vertex(v)
			if r==rows.back():
				for v in [Vector3(0,y,0),loop[j],loop[k]]:st.add_vertex(v)
		prev=loop
	st.generate_normals()
	shapes.append(st.commit())
	put(shapes.size()-1,Vector3.ZERO,Vector3.ONE*scale_factor,c,Vector3.ZERO,material)

func glazing(p,size,angle):
	var t=origin*Transform3D(Basis.from_euler(angle),p)
	var key=Vector2i.ZERO if moving else Vector2i(floor(t.origin.x/10.),floor(t.origin.z/10.))
	if !windows.has(key):windows[key]=[]
	windows[key].append(t.scaled_local(size))
