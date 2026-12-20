extends RefCounted
## Small original static fixtures for existing street and service footprints.
## Units are metres. The caller owns each installation's transform and grade.
## These only submit geometry to the shared kit. No solids, lights or labels.

const FOLDED = "5e706c"     # coated galvanized housing, not a shiny grey block
const FACE = "768783"
const LIP = "98a29a"
const EDGE = "354644"
const PIPE = "68716e"

static func piece(kit, at:Vector3, offset:Vector3, size:Vector3, tint:String, material:int=11):
	var p=at+offset
	kit.box(p.x,p.y,p.z,size.x,size.y,size.z,tint,false,material)

static func round_part(kit, at:Vector3, offset:Vector3, diameter:float, length:float, tint:String, rotation:=Vector3.ZERO):
	var p=at+offset
	kit.cyl(p.x,p.y,p.z,diameter,length,tint,rotation,11)

## Install against a solid wall with its exterior face at at.z, outward +Z.
## at.y is centre of housing; 1.28–1.65 m works on wall without openings.
## Clearance: ±0.251 m across, -0.858 to +0.273 m vertically, 0.179 m outward.
static func wall_service_box(kit, at:Vector3):
	var was_small:bool=kit.small
	kit.small=true
	# Two rails still read from the side. The feet meet the receiving wall.
	for x in [-.167,.167]:
		piece(kit,at,Vector3(x,-.02,.017),Vector3(.058,.555,.042),EDGE)
		for y in [-.270,.236]:
			round_part(kit,at,Vector3(x,y,.041),.022,.012,LIP,Vector3(PI/2,0,0))
	# Coated case, dark return, close-set door and rain hood. The folded hood
	# protects the actual front seam rather than drawing a stripe on a box.
	piece(kit,at,Vector3(0,-.020,.086),Vector3(.438,.501,.128),FOLDED)
	piece(kit,at,Vector3(0,-.018,.147),Vector3(.422,.475,.018),EDGE)
	piece(kit,at,Vector3(0,-.017,.155),Vector3(.396,.451,.018),FACE)
	piece(kit,at,Vector3(0,.256,.094),Vector3(.502,.034,.170),LIP)
	piece(kit,at,Vector3(0,.237,.170),Vector3(.497,.031,.018),FOLDED)
	for y in [-.162,.128]:
		round_part(kit,at,Vector3(-.192,y,.157),.026,.062,EDGE)
	round_part(kit,at,Vector3(.142,-.051,.166),.025,.013,LIP,Vector3(PI/2,0,0))
	piece(kit,at,Vector3(.142,-.051,.174),Vector3(.010,.003,.002),EDGE)
	# Compression gland, conduit, saddle bands and the terminated return
	# into the wall. Lower end isn't a pipe floating above the footway.
	round_part(kit,at,Vector3(.108,-.283,.083),.062,.050,EDGE)
	round_part(kit,at,Vector3(.108,-.574,.083),.037,.553,PIPE)
	for y in [-.408,-.703]:
		piece(kit,at,Vector3(.108,y,.026),Vector3(.078,.033,.058),FOLDED)
		round_part(kit,at,Vector3(.108,y,.083),.052,.029,LIP)
	round_part(kit,at,Vector3(.108,-.836,.046),.044,.094,PIPE,Vector3(PI/2,0,0))
	kit.small=was_small
