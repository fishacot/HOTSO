extends "res://src/kit.gd"
const LOGGIA=preload("res://scenes/loggia.tscn")
const SCONCE=preload("res://scenes/sconce.tscn")
var models={}
var templates={}

func architecture_library():
	var catalog=preload("res://assets/architecture.glb").instantiate()
	for part in catalog.find_children("*","MeshInstance3D",true,false):
		models[str(part.name)]=shapes.size()
		shapes.append(part.mesh)
	catalog.free()
	assert(models.size()==12 and shapes.size()<DETAIL)
	for packed in [LOGGIA,SCONCE]:
		var template=packed.instantiate()
		templates[packed]=[]
		for piece in template.get_children():
			templates[packed].append([piece.position,piece.scale,piece.get_meta("finish"),piece.get_meta("material_id")])
		template.free()

func component(key,x,y,z,w,h,d,c,k=0,angle=0.):
	put(models[key],Vector3(x,y,z),Vector3(w,h,d),c,Vector3(0,angle,0),k)

func place(packed,x,y,z,width=1.):
	for item in templates[packed]:
		var p=Vector3(x,y,z)+item[0]*Vector3(width,1,1)
		put(0,p,item[1]*Vector3(width,1,1),item[2],Vector3.ZERO,item[3])

func terrace(x,y,z,width,trim,glass_rail=false):
	component("Bullnose",x,y-.096,z+.534,width+.22,.192,1.365,chalk,9)
	if glass_rail:
		glazing(Vector3(x,y+.52,z+1.09),Vector3(width,.85,.044),Vector3.ZERO)
		box(x,y+.995,z+1.083,width+.061,.074,.083,trim,false,11)
		for s in [-1,1]:
			box(x+s*width*.491,y+.502,z+1.082,.061,1.,.092,trim,false,11)
			box(x+s*width*.491,y+.99,z+.582,.061,.074,1.06,trim,false,11)
			glazing(Vector3(x+s*width*.491,y+.51,z+.596),Vector3(.028,.89,.988),Vector3.ZERO)
	else:place(LOGGIA,x,y,z,width/3.)
	for s in [-1,1]:
		box(x+s*width*.39,y-.262,z+.379,.16,.19,.79,trim)

func pot(x,y,z,size=1.,color="b76b49"):
	component("Urn",x,y,z,size,size,size,color,9)
	cyl(x,y+.587*size,z,.345*size,.028*size,dark)
	component("Rosette",x,y+.56*size,z,size,size,size,"589047",2,x+z)

func screen_window(x,y,z,w,h,trim,lit=false):
	box(x,y,z,w+.16,h+.21,.16,trim)
	box(x,y,z+.098,w,h,.084,ink)
	box(x,y,z+.153,w-.11,h-.111,.042,"365867",false,8 if lit else 13)
	box(x,y,z+.181,.062,h,.045,trim)
	box(x,y+h*.303,z+.181,w,.061,.045,trim)
	box(x,y-h*.5-.058,z+.081,w+.33,.125,.291,chalk)
	if !lit:
		small=true
		component("Louvers",x,y+h*.1,z+.181,w-.164,h*.37,.66,"b8c6c2",11)
		small=false
