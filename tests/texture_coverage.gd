extends SceneTree
## Headless topology/material routing proof, not native pixel validation.
## P4_QA_DATA and XDG_DATA_HOME must point at the same newly isolated dir.
var game
var errors: Array[String]=[]
var checks:=0
var results:={}
var candidate:=false
const ROOT_SHA={
	"src/main.gd":"93cf404bcc3cb4559b6a9ce076596ce2539c678e62a89e104162de60768d12e1",
}
const BASE_SHADER_NAMES=["paint","glass","cast","water","sky","contact"]
const MATERIAL_IDS=17
const WORLD_ANCHORS:="7e49befc807561ef951675c8c4f7625a97ffabf1212307fe324b7be0f2ac01f3"
const WORLD_COLLIDERS:="f5d14a88e32469adb9b73f125db0a52b74dfa7e7f255230a60932bfddb0bcc5b"
const WORLD_GEOMETRY:="e1883ae60c6290c2ca50932b3461aa2e6d7353265e8f6691bf2cd4de22de5375"
const RIDE_GEOMETRY=[
	"17788c209cd5c8ba1f47d3645d783403abea4484f1a54a11f02abae4b6c64378",
	"f65ae79377f87a2660137ececb2149d5b193504b5d5ec14573184729c56f17e2",
	"432557aa9d441e0d893c8b2c0b24e27f8ba3e296f475946ac1ffe7f1c4ba69f3",
	"023d2140668d9c0ef923117415416daed48d91ed2c770143ffeb77dac3c2796b",
]

class TownTrace extends "res://src/town.gd":
	var material_counts={}
	var batch_rows=[]
	func bake_parts(parent):
		Trace.tally(sets,material_counts,batch_rows)
		super.bake_parts(parent)

class RideTrace extends "res://src/streets.gd":
	var material_counts={}
	var batch_rows=[]
	func bake_parts(parent):
		Trace.tally(sets,material_counts,batch_rows)
		super.bake_parts(parent)

class Trace:
	static func tally(sets:Dictionary, counts:Dictionary, rows:Array):
		for cell in sets:
			for entry in sets[cell]:
				var t:Transform3D=entry[0]
				var color:Color=entry[1]
				var k=roundi(color.a)
				counts[k]=counts.get(k,0)+1
				rows.append([cell,t.origin,t.basis.get_scale(),t.basis.x.normalized(),t.basis.z.normalized(),k])

func _initialize():
	call_deferred("run")

func expect(good:bool,message:String):
	checks+=1
	if not good and not errors.has(message):
		errors.append(message)

func run():
	var allowed:=OS.get_environment("P4_QA_DATA").simplify_path()
	if allowed=="" or not allowed.is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(allowed+"/"):
		printerr("Refusing to boot from a non-isolated local profile.")
		quit(2)
		return
	var sha:={}
	for script in ["main","ledger","local","walker","kit","ride","streets","world","facade","interiors","rooms","town","public_space","architecture","hud","light"]:
		var path:String="res://src/"+script+".gd"
		if FileAccess.file_exists(path):sha[script]=FileAccess.get_sha256(path)
	expect(sha["main"]==ROOT_SHA["src/main.gd"],"main gameplay/control source changed")
	results["source_sha256"]=sha
	results["project_sha256"]=FileAccess.get_sha256("res://project.godot")
	results["ledger_sha256"]=sha.ledger
	expect(results["project_sha256"]=="d13fedaf204a324f508b4ae398611225691e9045d326d5df661d43f0f1c00a7b","project flags/control config changed")
	expect(sha.ledger=="dc795544b551fbbce014e5dcd3f1150a8a01a1385b9c903def8b4aa0ed5ed27a","gameplay ledger changed")
	candidate="--texture-candidate" in OS.get_cmdline_user_args()
	for rel in ["assets/architecture.glb","assets/locals.glb"]:
		glb(rel)
	for name in BASE_SHADER_NAMES:
		shader(name)
	if candidate:shader("barrier")
	texture()
	game=load("res://scenes/hotso.tscn").instantiate()
	game.town.solid.free()
	game.town.gate.free()
	game.town.free()
	game.town=TownTrace.new()
	root.add_child(game)
	game.QA=true
	game.set_process(false)
	game.set_physics_process(false)
	expect(game.town.sites.size()==16,"16 gameplay locations")
	expect(game.town.models.size()==12,"12 architecture assets")
	expect(game.town.templates.size()==2,"loggia and sconce templates")
	world_materials()
	vehicles()
	appearances()
	semantic()
	finish()

func glb(rel:String):
	var container:=FileAccess.open("res://"+rel,FileAccess.READ)
	expect(container!=null,rel+" exists")
	if container==null:return
	var godot_id:=container.get_32()
	var revision:=container.get_32()
	var bytes:=container.get_32()
	var json_size:=container.get_32()
	var chunk_id:=container.get_32()
	expect(godot_id==0x46546c67 and revision==2 and chunk_id==0x4e4f534a and bytes==container.get_length(),rel+" real GLB2")
	var obj=JSON.parse_string(container.get_buffer(json_size).get_string_from_utf8())
	if not (obj is Dictionary):
		expect(false,rel+" parse")
		return
	var summary={}
	for key in ["meshes","materials","images","textures","samplers","nodes","animations","skins"]:
		summary[key]=obj.get(key,[]).size()
	summary["sha256"]=FileAccess.get_sha256("res://"+rel)
	if rel.ends_with("locals.glb"):expect(summary.animations==6 and summary.skins==1,"original six animations and one skin")
	if rel.ends_with("architecture.glb"):expect(summary.meshes==12,"12 GLB module meshes")
	for tex in obj.get("textures",[]):
		expect(tex.get("source",-1)>=0 and tex.source<summary.images,rel+" GLTF texture link")
	for mesh in obj.get("meshes",[]):
		for primitive in mesh.primitives:
			var attr:Dictionary=primitive.attributes
			expect(attr.has("POSITION") and attr.has("NORMAL"),rel+" primitive has positions/normals")
			if rel.ends_with("locals.glb"):
				expect(attr.has("TEXCOORD_0") and attr.has("TEXCOORD_1"),"cast original UV and palette UV2")
				expect(attr.has("JOINTS_0") and attr.has("WEIGHTS_0"),"cast skin bindings")
	results[rel]=summary

func shader(name:String):
	var f:="res://assets/"+name+".gdshader"
	var source:=FileAccess.get_file_as_string(f)
	expect(not source.is_empty(),"missing shader "+name)
	var sampler_lines=[]
	var uniforms=[]
	for row in source.split("\n"):
		var line:=row.strip_edges()
		if line.begins_with("uniform"):
			uniforms.append(line.split(";")[0])
			if "sampler2D " in line:sampler_lines.append(line)
	if name in ["paint","glass","barrier"]:
		var found:=false
		for row in sampler_lines:
			if "masks" in row and "repeat_enable" in row and "mipmap" in row and not "source_color" in row:found=true
		expect(found,name+" periodic/mipmapped linear mask sampler")
	if name=="cast":expect("swatch[13]" in source and "UV2" in source,"13-slot character palette routing")
	results[name]={"sha256":FileAccess.get_sha256(f),"uniforms":uniforms}

func texture():
	var name:="res://assets/surface_masks.png"
	var original:=Image.new()
	expect(original.load_png_from_buffer(FileAccess.get_file_as_bytes(name))==OK,"original PNG decode")
	expect(not original.is_empty() and original.get_width()==original.get_height(),"nonempty square RGBA surface map")
	expect(original.detect_alpha()!=Image.ALPHA_NONE,"mask alpha data retained")
	var tex:=ResourceLoader.load(name) as Texture2D
	expect(tex!=null,"mask runtime texture import")
	results["surface_masks"]={"dimensions":original.get_size(),"format":original.get_format(),"sha256":FileAccess.get_sha256(name)}
	var imp:=ConfigFile.new()
	expect(imp.load(name+".import")==OK,"surface mask import config")
	expect(imp.get_value("params","mipmaps/generate",false),"mask mipmaps enabled")
	expect(not imp.get_value("params","process/fix_alpha_border",true),"mask alpha samples not overwritten at edges")
	var image:=tex.get_image()
	# Dummy RenderingServer may omit texture data; actual flags above remain verified.
	results["surface_masks"]["runtime_get_image_empty"]=(image==null or image.is_empty())
	if image!=null and not image.is_empty():
		expect(image.get_size()==original.get_size(),"imported dimensions")
		expect(image.get_mipmap_count()>0,"imported mask mipmaps present")

func material_name(mat:Material)->String:
	if mat is ShaderMaterial:
		var shader:Shader=mat.shader
		if not shader.resource_path.is_empty():return shader.resource_path.get_file().get_basename()
		if "finish_id" in shader.code:return "vehicle_surface"
		if "pane_uv" in shader.code:return "vehicle_glazing"
		return "inline_shader"
	if mat is StandardMaterial3D:return "StandardMaterial3D"
	if mat==null:return "missing"
	return mat.get_class()

func material_counts(root_node:Node):
	var output={}
	for mesh in root_node.find_children("*","MultiMeshInstance3D",true,false):
		var key:=material_name(mesh.material_override)
		output[key]=output.get(key,0)+mesh.multimesh.instance_count
	for mesh in root_node.find_children("*","MeshInstance3D",true,false):
		var m:Material=mesh.material_override
		if m==null and mesh.mesh!=null and mesh.mesh.get_surface_count()>0:m=mesh.mesh.surface_get_material(0)
		var key:=material_name(m)
		output[key]=output.get(key,0)+1
	return output

func world_materials():
	var t=game.town
	var c:Dictionary=t.material_counts
	for i in MATERIAL_IDS:
		expect(c.get(i,0)>0,"missing referenced world material id "+str(i))
	results["world_material_ids"]=c
	results["world_batch_geometry_fingerprint"]=texture_geometry(t.batch_rows)
	results["world_runtime_batches"]=material_counts(t)
	results["world_cast_variant_meshes"]=game.model.find_children("*","MeshInstance3D",true,false).size()
	for m in [t.shader,t.door_skin,t.glass]:
		var assigned=m.get_shader_parameter("masks")
		# Constructed materials maintain parameter IDs on real and dummy servers.
		# If hardware lacks uniform introspection, asset binding is confirmed by code.
		if assigned!=null:expect(assigned.resource_path.ends_with("/surface_masks.png"),"main/door/glass texture slot")
		expect(m.shader.resource_path.get_extension()=="gdshader","world shader loaded")
	var origin_hash:=[]
	for site in t.sites:origin_hash.append([site[0],site[2],site[3],site[4]])
	results["site_anchors_fingerprint"]=hash_rows(origin_hash)
	var controls:=[]
	for shape in t.find_children("*","CollisionShape3D",true,false):
		controls.append([shape.global_transform,shape.shape.get_class(),shape.shape.get_debug_mesh().get_aabb()])
	results["world_collision_fingerprint"]=hash_rows(controls)
	results["world_collision_shapes"]=controls.size()
	expect(results["world_collision_fingerprint"]==WORLD_COLLIDERS,"collision geometry changed")
	expect(results["site_anchors_fingerprint"]==WORLD_ANCHORS,"location anchor geometry changed")
	expect(results["world_batch_geometry_fingerprint"]==WORLD_GEOMETRY,"world batch geometry changed")

func vehicles():
	var rows:=[]
	for t in range(4):
		var v=load("res://src/ride.gd").new()
		v.kit.solid.free()
		v.kit.free()
		v.kit=RideTrace.new()
		root.add_child(v)
		v.build(t)
		var cats:Dictionary=v.kit.material_counts
		expect(cats.size()>=4 and (cats.has(16) or cats.has(24)),"vehicle body receives real paint types "+str(t))
		var mc:Dictionary=material_counts(v)
		expect(mc.get("paint",0)+mc.get("vehicle_surface",0)>20,"vehicle routing "+str(t))
		if candidate:
			expect(mc.get("vehicle_surface",0)>20 and not mc.has("paint"),"dedicated vehicle surface bound "+str(t))
			if t!=1:expect(mc.get("vehicle_glazing",0)>0,"dedicated vehicle glazing bound "+str(t))
		expect(texture_geometry(v.kit.batch_rows)==RIDE_GEOMETRY[t],"vehicle geometry changed "+str(t))
		if mc.has("vehicle_surface"):
			expect("repeat_enable" in v.kit.shader.shader.code and "mipmap" in v.kit.shader.shader.code,"vehicle surface wrap+mips")
		if mc.has("vehicle_glazing"):
			expect("repeat_enable" in v.kit.glass.shader.code and "mipmap" in v.kit.glass.shader.code,"vehicle glazing wrap+mips")
		rows.append({"kind":t,"material_ids":cats,"runtime_batches":mc,"control_datum":[v.SEATS[t],v.FIT[t],v.start,v.facing],"geometry_fingerprint":texture_geometry(v.kit.batch_rows)})
		v.free()
	results["vehicles"]=rows

func appearances():
	var slots={}
	for mesh in game.model.find_children("*","MeshInstance3D",true,false):
		expect(material_name(mesh.material_override)=="cast","wardrobe routed "+str(mesh.name))
		var parts:PackedInt32Array=[]
		for surf in mesh.mesh.get_surface_count():
			var arr=mesh.mesh.surface_get_arrays(surf)
			for coordinate:Vector2 in arr[Mesh.ARRAY_TEX_UV2]:
				var i:=floori(coordinate.x*16.)
				expect(i>=0 and i<=12,"cast palette slot out of range")
				if not parts.has(i):parts.append(i)
		parts.sort()
		slots[str(mesh.name)]=parts
	results["character_uv2_slots"]=slots
	expect(slots.size()==20,"20 original cast mesh groups")
	expect(game.people.size()==12 and game.visitors.size()==6,"original crowd groups")

func semantic():
	var t=game.town
	var logo=mip_info(t.brand_mark)
	results["semantic"]={"packaged_icon":ProjectSettings.get_setting("application/config/icon"),"label3d":t.find_children("*","Label3D",true,false).size(),"badges":t.badges.size(),"brand_mark":logo,"bridge_barrier":material_counts(t.gate),"rain_particles":"StandardMaterial3D"}
	expect(logo.width==256 and logo.height==256,"generated vector badge")
	if candidate:
		var gate_material:Dictionary=results["semantic"]["bridge_barrier"]
		expect(gate_material.size()==1 and gate_material.get("barrier",0)==1,"changed visual material bound to original physical bridge barrier")
		expect(not results["world_runtime_batches"].has("StandardMaterial3D"),"unexpected flat mesh bypasses common materials")
	expect(t.badges.size()>0,"world brand sprites")
	var source:=FileAccess.get_file_as_string("res://src/town.gd")
	expect("image.generate_mipmaps()" in source,"vector artwork mipmap generation")
	expect(str(ProjectSettings.get_setting("application/config/icon")).ends_with("sun.svg"),"semantic app icon stable")

func mip_info(tex:Texture2D):
	return {"width":tex.get_width(),"height":tex.get_height()}

func texture_geometry(rows:Array):
	var values:=[]
	for row in rows:values.append(row.slice(0,5))
	return hash_rows(values)

func hash_rows(rows:Array):
	return str(rows).sha256_text()

func finish():
	print("HOTSO_TEXTURE_BASELINE ",JSON.stringify(results))
	print("HOTSO_TEXTURE_CHECKS ",checks," FAILURES ",JSON.stringify(errors))
	await game.shutdown(0 if errors.is_empty() else 1)
