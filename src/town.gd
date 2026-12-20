extends "res://src/public_space.gd"
var signs={}
var emblems={}
var badges=[]
var brand_key=-1
var brand_initials=""
var brand_mark=ImageTexture.new()
var extras={}
var gate=StaticBody3D.new()
var sea=ShaderMaterial.new()
var hq_screen
var ledger
var activated=false
const BUSINESS_FRONTAGE=preload("res://src/business_frontage.gd")
var business_interior: Node3D

func _ready():
	seed(8129)
	init_kit()
	architecture_library()
	roads()
	building(0,"LIME CLUB","diner",-11.94,-7,0.,10.98,8.,4.1,"ffba73","d44536")
	building(1,"MANGO","market",0,-7,0.,12.,8.,6.96,"e78663","177e70",true)
	building(2,"REEF WORKS","studio",11.94,-7,0.,10.98,8.,4.37,"82cfc6","49548d")
	building(3,"MOTOR POOL","garage",30,-10,-PI/2,14.,10.,5.78,"d9ac72","bb402b")
	building(4,"PIER CARGO","freight",32,14,-PI/2,16.,10.,6.81,"88afb3","2c4658")
	building(5,"Family","house",-30,7,PI/2,10.,8.,3.34,"94c5a1","b35035")
	building(6,"Cove","house",9,9,PI,10.,8.,3.42,"f3b289","146a74")
	building(7,"Bayview","house",-30,21,PI/2,10.,8.,3.42,"f6d88b","51424b")
	building(8,"Casa Coral","house",-10,34,PI,12.,8.,3.36,"ea8663","515769")
	building(9,"NORTH SUPPLY","depot",3,-27,0.,17.,10.,6.62,"839b97","775354")
	building(10,"AZURE HALL","office",150,-10,0.,18.,13.,7.15,"ccdfdc","22547a",true)
	building(11,"PEARL","diner",132,-9,0.,13.,9.,4.32,"e9d8b3","9b3d59")
	building(12,"PORTICO","market",168,-9,0.,13.,9.,6.96,"89c3c8","2b5375",true)
	building(13,"KITE","studio",127,12,PI,13.,9.,4.92,"e8ceaa","9f4949")
	building(14,"Marlin","house",177,22,PI,13.,10.,3.48,"e7e4c2","14787a")
	building(15,"Sky Loft","house",151,24,PI,12.,10.,3.41,"a4c9cc","394e73")
	props()
	streetscape()
	coast()
	finance()
	causeway()
	interiors()
	business_interior=preload("res://src/business_interior.gd").new()
	add_child(business_interior)
	business_interior.bind_sites(sites,shader)
	promenade()
	districts()
	_arrival_light_pools()
	# KITE rear service wall: not a door or an interaction point.
	var previous_detail_origin=origin
	var previous_detail_base=base
	module(127.,21.)
	preload("res://src/scene_detail_kit.gd").wall_service_box(self,Vector3(1.77,1.442,.17))
	origin=previous_detail_origin
	base=previous_detail_base
	bake()
	nav()
	refresh()

# Replace the broad entrance bulb at three existing doors with a hooded
# practical and an aimed pool. Keep the number of evaluated lights stable.
func _arrival_light_pools():
	var previous=origin
	for setting in [[1,2.22,.72,4.4,2.28,"ffd096"],[4,2.62,.49,4.8,2.55,"ffc790"],[12,2.26,.76,4.3,2.13,"ffe0b4"]]:
		var id:int=setting[0]
		var entry:Transform3D=sites[id][2]
		var old_pos=entry*Vector3(0.,2.17,1.1)
		var old_index=-1
		for i in range(after_dark.size()):
			var original=after_dark[i][0]
			if original is OmniLight3D and original.position.distance_squared_to(old_pos)<.000001:
				old_index=i
				break
		if old_index<0:continue
		origin=entry
		var h:float=setting[1]
		var f:float=setting[2]
		# Bracket has a backplate flush to the fascia and a short shade. The
		# diffuser is visible underneath; only the cone lights the pavement.
		box(0.,h+.036,.194,.29,.26,.092,steel,false,11)
		box(0.,h+.091,(.23+f)*.5,.085,.082,f-.16,ink,false,11)
		box(0.,h+.034,f,.346,.145,.294,ink,false,11)
		box(0.,h-.058,f,.236,.025,.203,"e7c5a0",false,0)
		var old=after_dark[old_index][0]
		remove_child(old)
		old.free()
		var practical=SpotLight3D.new()
		practical.name="ArrivalLight_%d"%id
		practical.light_color=Color(setting[5])
		practical.light_energy=0.
		practical.spot_range=setting[3]
		practical.spot_attenuation=1.26
		practical.spot_angle=40.0
		practical.spot_angle_attenuation=.81
		practical.light_specular=.39
		practical.distance_fade_enabled=true
		practical.distance_fade_begin=19.
		practical.distance_fade_length=9.
		practical.visible=false
		add_child(practical)
		practical.look_at_from_position(entry*Vector3(0.,h-.083,f),entry*Vector3(0.,.23,f+1.12),Vector3.UP)
		after_dark[old_index]=[practical,setting[4]]
	origin=previous

func coast():
	module(0,0)
	var water=MeshInstance3D.new()
	water.mesh=PlaneMesh.new()
	water.mesh.size=Vector2(820,760)
	water.mesh.subdivide_width=173
	water.mesh.subdivide_depth=155
	water.position=Vector3(65,-.83,0)
	sea.shader=preload("res://assets/water.gdshader")
	water.material_override=sea
	water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	for center in [0,150]:
		module(center,0)
		box(0,-1.14,1,92,2.13,90,"bca484",false,1)
		for s in [-1,1]:
			box(0,-.042,1+s*42.9,92,.07,4.18,"dcb884",false,5)
			box(0,.47,1+s*44.78,92,.11,.13,chalk)
			box(0,.94,1+s*44.78,92,.11,.13,chalk)
			box(0,.22,1+s*44.78,92,.41,.32,stone,true)
			for j in 32:
				var x=-45+j*2.91
				cyl(x,.55,1+s*44.78,.11,1.1,teal)
				if j%4==0 and !overlaps_site(origin*Vector3(x,0,1+s*40.43)):palm(x,1+s*40.43,.82+randf()*.46)
			box(43.5*s,-.029,1,4.78,.078,85.4,"d9b992",false,5)
			for k in [-1,1]:
				box(45.72*s,.31,23.8*k,.47,.65,36.1,stone,true)
				box(45.72*s,.712,23.8*k,.53,.14,36.1,chalk)
				for j in 5:
					var palm_x=43.61*s if center==0 and s==1 and j<3 else 41.8*s
					if !overlaps_site(origin*Vector3(palm_x,0,k*(7+j*7.6))):palm(palm_x,k*(7+j*7.6),1.03+randf()*.41)
					cyl(45.72*s,1.,k*(7+j*7.6),.21,1.22,ink)
					ball(45.72*s,1.71,k*(7+j*7.6),.33,.4,.33,cream,4)
		for s in [-1,1]:
			for k in [-1,1]:
				# The seafront wall stops at the causeway and the west pier.
				collide(origin.translated_local(Vector3(s*45.9,1.6,25*k)),Vector3(.22,4.,38.))
			collide(origin.translated_local(Vector3(0,1.6,1+44.9*s)),Vector3(92,4.,.22))
	module(0,0)
	for j in 3:
		var x=-40+j*8
		box(x,-.026,0,8,.069,7.8,"575960",false,12)
		box(x,.012,0,4,.012,.128,cream)
	for s in [-1,1]:
		box(-44.8,1.53,s*3.16,.27,3.06,.27,teal,true)
		box(-51.93,-.271,s*3.01,12.1,.51,.29,wood)
		for i in 5:cyl(-46.2-i*2.83,-.53,3.02*s,.24,1.91,ink)
	box(-44.8,3.05,0,.47,.83,6.87,"125862")
	signboard(-44.54,3.05,0,"WEST MARINA",.418,chalk,PI/2)
	for s in [-1,1]:
		collide(Transform3D(Basis(),Vector3(-52.,1.5,3.*s)),Vector3(12.,4.,.14))
		collide(Transform3D(Basis(),Vector3(-45.97,1.5,4.49*s)),Vector3(.14,4.,3.1))
	for x in [-58.,195.8]:
		collide(Transform3D(Basis(),Vector3(x,1.5,0)),Vector3(.16,4.,6.06 if x<0 else 13.))
	box(-52,-.126,0,12.2,.24,6.,wood,true,5)
	for a in [[-34,-20,11,5],[-17,-31,9,4],[22,-31,11,6],[12,36,10,5],[26,35,9,3]]:
		tower(a[0],a[1],a[2],a[3],0.,false)
	module(0,0)
	for p in [[-36,-8],[-39,-13],[18.8,31],[26,28],[-19,34],[-27,32],[30,-26],[-8,-32]]:
		if !overlaps_site(Vector3(p[0],0,p[1])):palm(p[0],p[1],1.31)

func tower(x,z,w,floors,start,hero):
	module(x,z)
	var h=floors*3.18
	var style=4 if hero else (2 if x==151 else posmod(int(x/2)+floors,4))
	var cladding=["a86146","245a6a","426178","e1bd82","204b64"][style]
	var rim=[cream,"285369","c0d1ce","b67957","6cacc0"][style]
	box(0,start+h*.5,0,w,h,w,cladding,start==0.)
	for j in floors:
		var y=start+j*3.18
		var ledge=.169 if style in [1,4] else .642
		box(0,y+.12,0,w+ledge,.265,w+ledge,rim)
		for k in 4:
			origin=base*Transform3D(Basis(Vector3.UP,k*PI/2),Vector3.ZERO)
			for q in 4:
				var a=(q-1.5)*w*.235
				var stonework=style in [0,3]
				var lit=(j*3+q+k+int(x))%7<2
				var width=w*(.156 if stonework else .218)
				var pane_color=["314855","2a586f","315169","386671","23415c"][style]
				box(a,y+1.741,w*.5+.05,width,1.868 if stonework else 2.56,.13,pane_color if (q+j)%2 else "527485",false,8 if lit else 13)
				if stonework:
					box(a,y+.793,w*.5+.129,width+.219,.127,.314,chalk)
					box(a,y+2.774,w*.5+.129,width+.184,.175,.239,rim)
				else:box(a,y+2.727,w*.5+.133,width,.066,.061,steel)
			if style==2 and j%2==0:
				var side=1 if (j/2+k)%2 else -1
				var span=w*.537
				box(w*.21*side,y+.34,w*.5+.528,span,.188,1.22,chalk)
				box(w*.21*side,y+.839,w*.5+1.07,span,.803,.077,"528395",false,13)
				box(w*.21*side,y+1.286,w*.5+1.07,span,.091,.098,ink)
				for s in [-1,1]:
					box(w*.21*side+span*.49*s,y+.81,w*.5+.586,.109,.832,.983,rim)
			elif style==3 and j%3==1:
				for q in 2:
					var u=(q-.5)*w*.47
					box(u,y+.68,w*.5+.37,w*.424,.179,.768,cream)
					box(u,y+1.16,w*.5+.705,w*.429,.788,.094,teal)
		origin=base
	for k in 4:
		origin=base*Transform3D(Basis(Vector3.UP,k*PI/2),Vector3.ZERO)
		if style in [1,4]:
			for j in range(-2,3):
				box(j*w*.232,start+h*.5,w*.5+.176,.173,h+.66,.282,rim,false,11)
				if abs(j)==1:box(j*w*.232,start+h*.5,w*.5+.332,.053,h+.65,.041,"ffe6a8",false,7)
		if style==0:
			for j in 11:box((j-5)*w*.089,start+h-.213,w*.5+.088,.287,.548,.251,cream)
		if start==0. and k==(0 if z<0 else 2):
			box(0,1.53,w*.5+.239,3.284,3.047,.341,ink)
			for s in [-1,1]:
				box(.669*s,1.31,w*.5+.43,1.231,2.557,.076,"345568",false,13)
				box(.109*s,1.218,w*.5+.517,.051,.687,.082,gold)
				place(SCONCE,1.689*s,1.719,w*.5+.248)
			box(0,2.92,w*.5+.896,4.318,.213,1.994,rim)
			box(0,2.828,w*.5+1.898,4.125,.067,.073,gold,false,7)
			signboard(0,2.771,w*.5+.43,["RESIDENCES","EXCHANGE","SUITES","COURT"][style],.123)
	origin=base
	for s in [-1,1]:
		for k in [-1,1]:
			box(s*w*.48,start+h*.5,k*w*.48,.718,h+.75,.718,rim)
		if hero:
			box(s*w*.31,start+h*.51,w*.5+.24,.45,h*1.04,.51,"ffbf61",false,7)
	box(0,start+h+.33,0,w+.79,.66,w+.79,cream)
	box(0,start+h+1.,0,w*.62,1.67,w*.65,steel)
	if !hero:
		var roof=start+h+.68
		if style==1:
			for j in 3:
				box(0,roof+.83+j*1.441,0,w*(.803-j*.172),1.482,w*(.803-j*.172),cladding,false,13)
				box(0,roof+1.569+j*1.441,0,w*(.826-j*.172),.122,w*(.826-j*.172),gold,false,7)
			cyl(0,roof+5.693,0,.098,3.176,steel)
			ball(0,roof+7.328,0,.274,.31,.274,red,4)
		elif style==0:
			for s in [-1,1]:
				for k in [-1,1]:box(s*.787,roof+1.077,k*.787,.123,2.177,.123,steel)
			cyl(0,roof+3.081,0,2.79,2.27,"986249",Vector3.ZERO,5)
			for j in 3:cyl(0,roof+2.171+j*.873,0,2.854,.114,steel)
			put(3,Vector3(0,roof+4.72,0),Vector3(3.23,1.041,3.23),teal)
		else:
			for j in 4:
				box(-w*.231+j*w*.152,roof+1.396,0,.314,2.863,w*.679,rim)
			box(0,roof+2.836,0,w*.707,.24,w*.731,chalk)
	if hero:
		box(0,start+h+2.1,0,w*.75,2.13,w*.78,teal)
		for s in [-1,1]:
			for k in [-1,1]:
				for j in 3:
					var fin_x=s*(w*.48-j*.317)
					box(fin_x,start+h*.5,k*(w*.5+.424),.284,h+3.23-j*.73,.712,"1a4258")
					box(fin_x,start+h*.5,k*(w*.5+.799),.07,h+3.1-j*.73,.061,gold,false,7)
		for j in 3:box(0,start+h+3.343+j*.445,0,w*(.78-j*.174),.431,w*(.78-j*.174),cream if j%2 else teal)
		signboard(0,start+h+2.17,w*.39+.035,"A Z U R E",1.07)
		cyl(0,start+h+5.,0,.26,6.3,chalk)
		ball(0,start+h+8.23,0,.48,.53,.48,red,4)

func finance():
	module(150,0)
	collide(Transform3D(Basis(),Vector3(150,-.515,1)),Vector3(92,1.,90))
	box(0,-.056,1,91.9,.077,89.9,"aaba98",false,14)
	box(0,-.036,0,92,.063,8,"51575e",false,12)
	for j in 22:box(-44+j*4,.001,0,2.31,.012,.11,chalk)
	for s in [-1,1]:
		box(0,-.023,s*6,91,.061,4.04,"dad1bd",false,1)
		box(s*30,-.034,0,7,.046,71,"535b64",false,12)
	for p in [[150,-16.8,11.8,14,7.5],[151,29,10,9,6.09],[113,-23,11,10,0],[134,-31,14,8,0],[168,-31,12,11,0],[188,-20,9,7,0],[114,30,11,8,0],[132,32,10,6,0],[188,34,7.5,4,0]]:
		tower(p[0],p[1],p[2],p[3],p[4],p[0]==150)
	module(0,0)
	box(150,-.019,14,27,.069,16,"d1c4b4",false,1)
	for j in 5:
		box(150,.018,9+j*2.67,27,.01,.093,stone)
	for x in [109,115.7,123.76,139.42,160.46,175.42,185,191]:
		for s in [-1,1]:
			palm(x,s*6.54,1.04)
			lantern(x,3.8,s*6,8.,3.)
	for x in [138,162]:
		bench(x,14,PI)
		module(x,17)
		box(0,.29,0,4.51,.61,2.31,chalk,true)
		for i in 8:plant(-1.82+i*.52,.585,0,1.48)
	for j in 5:
		module(165+j*2.81,12)
		box(0,-.022,0,2.8,.075,6.5,steel,false,1)
		box(-1.33,.023,0,.121,.012,6.34,chalk)
		if j%2:car(165+j*2.81,12,PI,teal if j==1 else cream)

func causeway():
	module(0,0)
	box(37.98,-.042,0,16.1,.068,8,"52575e",false,12)
	box(75,-.42,0,58,.82,12.6,"59616a",true,12)
	for j in 18:
		box(32+j*4.,.008,0,2.29,.013,.117,"ffc444")
	for s in [-1,1]:
		box(75,.001,s*5.17,58,.12,2.14,stone)
		collide(Transform3D(Basis(),Vector3(75,1.85,s*6.18)),Vector3(58.1,4.,.1))
		box(75,.41,s*6.11,58,.85,.26,chalk,true)
		box(75,1.12,s*6.11,58,.129,.19,teal)
		for i in 30:cyl(46+i*2,.93,s*6.11,.109,.48,ink)
		for x in [59,91]:
			box(x,7.,s*5.91,.97,19.,1.01,"f4ead0",true)
			box(x,15.74,s*5.91,1.1,.56,1.12,"ff9950",false,4)
			if s==1:box(x,-1.27,0,3.45,2.,13.9,stone)
			for k in [-1,1]:
				for j in 4:beam(Vector3(x,15.-j*.72,5.91*s),Vector3(x+k*(4+j*2.94),.59,5.91*s),.088,chalk)
			if s==1:
				box(x,12.3,0,1.22,.83,12.1,"10737e")
				for k in [-1,1]:signboard(x+k*.624,12.31,0,"AZURE     /     SOL",.421,cream,k*PI/2)
		for j in 7:
			var x=47+j*9.
			cyl(x,1.87,s*6,.14,3.81,ink)
			box(x,3.79,s*5.7,.33,.17,.94,chalk,false,4)
			lantern(x,3.63,5.46*s,8,2.27)
	add_child(gate)
	gate.position=Vector3(45.,0,0)
	var material=ShaderMaterial.new()
	material.shader=preload("res://assets/barrier.gdshader")
	material.set_shader_parameter("masks",preload("res://assets/surface_masks.png"))
	panel(gate,Vector3(0,1.,0),Vector3(.29,.36,12.5),material)
	collide(Transform3D(Basis(),Vector3(0,1.8,0)),Vector3(.35,4.,12.5),gate)

# Shared vector artwork for the portfolio, shop windows and boardroom.
const SYMBOLS=[
	'<circle cx="50" cy="49" r="19"/><path fill="none" d="M50 15v8M50 75v8M16 49h8M76 49h8M26 25l6 6M68 67l6 6M26 73l6-6M68 31l6-6"/>',
	'<path fill="none" d="M17 47Q27 29 49 44T83 42M17 65Q27 47 49 62T83 60M30 25Q40 22 50 29T73 28"/>',
	'<path fill="none" d="M26 76Q50 68 74 76M42 72Q53 56 49 35"/><path stroke="none" d="M49 33Q25 6 14 47Q30 33 48 37Q15 36 25 62Q34 49 49 39Q64 41 71 60Q80 38 56 35Q73 29 85 43Q79 17 55 29Q59 19 69 14Q50 10 49 33"/>',
	'<path fill="none" d="M20 73V51a30 30 0 0160 0v22M34 73V51a16 16 0 0132 0v22M50 73V53"/>'
]

func badge(parent,at,diameter):
	var mark=Sprite3D.new()
	mark.transform=(origin if parent==self else parent.origin).translated_local(at)
	mark.pixel_size=diameter/256.
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mark.visibility_range_end=29.
	mark.double_sided=false
	parent.add_child(mark)
	badges.append(mark)
	return mark

# Draw the original four badge designs as before. Initials instead use an
# original 5x7 vector grid, so emblems never depend on platform or SVG fonts.
const BRAND_GLYPHS=[
	[14,17,17,31,17,17,17],[30,17,17,30,17,17,30],[14,17,16,16,16,17,14],
	[30,17,17,17,17,17,30],[31,16,16,30,16,16,31],[31,16,16,30,16,16,16],
	[14,17,16,23,17,17,14],[17,17,17,31,17,17,17],[14,4,4,4,4,4,14],
	[7,2,2,2,2,18,12],[17,18,20,24,20,18,17],[16,16,16,16,16,16,31],
	[17,27,21,21,17,17,17],[17,25,21,19,17,17,17],[14,17,17,17,17,17,14],
	[30,17,17,30,16,16,16],[14,17,17,17,21,18,13],[30,17,17,30,20,18,17],
	[15,16,16,14,1,1,30],[31,4,4,4,4,4,4],[17,17,17,17,17,17,14],
	[17,17,17,17,17,10,4],[17,17,17,21,21,27,17],[17,17,10,4,10,17,17],
	[17,17,10,4,4,4,4],[31,1,2,4,8,16,31],
	[14,17,19,21,25,17,14],[4,12,4,4,4,4,14],[14,17,1,2,4,8,31],
	[30,1,1,14,1,1,30],[2,6,10,18,31,2,2],[31,16,16,30,1,1,30],
	[14,16,16,30,17,17,14],[31,1,2,4,8,8,8],[14,17,17,14,17,17,14],
	[14,17,17,15,1,1,14]
]
const BRAND_ALPHABET="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
func clean_monogram(raw) -> String:
	if not raw is String:return ""
	var result=""
	for c in raw.left(24).to_upper():
		if c in BRAND_ALPHABET:result+=c
		if result.length()==3:break
	return result

func initials_art(initials: String) -> String:
	var step=4 if initials.length()==3 else 6
	var x0=int((100-(initials.length()*6-1)*step)*.5)
	var y0=int((100-7*step)*.5)
	var path=""
	for i in initials.length():
		var glyph: Array=BRAND_GLYPHS[BRAND_ALPHABET.find(initials[i])]
		for y in 7:
			for x in 5:
				if glyph[y] & (1<<(4-x)):
					path+="M%d,%dh%dv%dh-%dz"%[x0+(i*6+x)*step,y0+y*step,step,step,step]
	return '<path stroke="none" d="%s"/>'%path

func brand_image(logo: int, color: int, custom: String) -> Image:
	var initials=clean_monogram(custom)
	var artwork=SYMBOLS[logo] if initials.is_empty() else initials_art(initials)
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 100 100"><circle cx="50" cy="50" r="47" fill="#%s" stroke="#ffe8af" stroke-width="4"/><g stroke="#ffefc8" stroke-width="6" stroke-linecap="round" fill="#ffefc8">%s</g></svg>'%[ledger.COLORS[color],artwork]
	var image=Image.new()
	if image.load_svg_from_string(svg)!=OK:return null
	image.generate_mipmaps()
	return image

func identity(m):
	var key=m.logo*ledger.COLORS.size()+m.color
	var initials=clean_monogram(m.get("monogram",""))
	if brand_key==key and brand_initials==initials:return
	var image=brand_image(m.logo,m.color,initials)
	if not image:return
	brand_mark.set_image(image)
	for mark in badges:mark.texture=brand_mark
	brand_key=key
	brand_initials=initials

func interiors():
	for i in ledger.SHOPS:
		origin=sites[i][2]
		signs[i]=sites[i][5]
		if i in [2,13]:
			for k in 2:
				var x=2.27+k*1.65
				for s in [-1,1]:
					cyl(x,.81,-4.83+s*1.25,.073,1.61,ink)
					box(x,.09,-4.83+s*1.25,.82,.12,.21,steel)
				box(x,1.63,-4.83,.077,.08,2.64,ink)
				collide(origin.translated_local(Vector3(x,.8,-4.83)),Vector3(.87,1.6,2.67))
				for j in 8:
					var z=-5.87+j*.296
					var c=[teal,red,gold,blue,chalk][(j+k)%5]
					box(x,1.06,z,.6,.73,.156,c,false,10)
					for s in [-1,1]:
						box(x+.349*s,1.29,z,.256,.33,.17,c,false,10,Vector3(0,0,s*.44))
						beam(Vector3(x,1.55,z),Vector3(x+s*.31,1.42,z),.034,wood)
					cyl(x,1.569,z,.031,.169,steel)
			box(-2.53,1.24,-4.48,.76,.104,.29,cream)
			box(-2.27,1.069,-4.48,.23,.42,.34,cream)
			cyl(-2.83,1.083,-4.48,.029,.22,ink)
			signboard(0,2.19,-sites[i][4]+.32,"CUT   /   SEW",.36)
	# Meeting table with a glass partition, reception and portfolio display.
	origin=sites[10][2]
	counter(-3.,-2.61,3.69,teal)
	box(1.8,.78,-8.5,3.66,.168,2.22,wood,true,5)
	for s in [-1,1]:
		box(1.8+s*1.34,.39,-8.5,.19,.76,1.74,ink)
		for j in 3:
			var x=.55+j*1.25
			box(x,.49,-8.5+s*1.51,.75,.14,.69,teal,true)
			box(x,.86,-8.5+s*1.81,.74,.86,.14,teal)
			cyl(x,.28,-8.5+s*1.51,.12,.51,steel)
			cyl(x,.086,-8.5+s*1.51,.56,.095,ink)
	box(-3.94,1.55,-9.74,.144,3.11,5.83,"406579",true)
	box(-6.96,1.55,-6.82,3.81,3.11,.165,"406579",true)
	desk(-6.39,-10.25)
	signboard(-6.91,2.32,-6.71,"DIRECTOR",.31)
	box(1.89,1.93,-12.65,5.93,2.04,.22,ink)
	hq_screen=signboard(1.89,1.67,-12.51,"AZURE   /   NETWORK",.31)
	badge(self,Vector3(1.89,2.33,-12.51),.787)
	for i in ledger.SHOPS+[6,7,8,10,14,15]:
		var decor=[]
		for j in 3:
			var prop=preload("res://src/kit.gd").new()
			add_child(prop)
			prop.init_kit()
			prop.origin=sites[i][2]
			var x=-sites[i][3]*.5+.6
			if i in ledger.SHOPS:
				if j==0:
					prop.box(1.72,1.914,.39,1.29,.356,.07,ink)
					prop.box(.0,.061,.657,1.38,.014,.683,teal,false,10)
					for u in [-.576,.576]:prop.box(u,.072,.659,.049,.012,.641,gold)
					prop.box(-1.67,1.914,.348,1.271,.513,.079,ink)
					badge(prop,Vector3(-2.032,1.914,.401),.452)
					emblems[i]=prop.signboard(-1.454,1.914,.402,"SUN",.17,gold)
					prop.signboard(1.72,1.914,.434,"OPEN",.23,"7ffed1")
				else:
					var a=x if j==1 else -x
					prop.box(a,.4,1.36,.86,.8,.84,"23776f")
					for h in [.16,.676,.79]:prop.box(a,h,1.36,.896,.049,.883,gold)
					prop.box(a,.423,1.798,.739,.374,.049,ink)
					prop.signboard(a,.435,1.83,"II" if j==1 else "III",.227,gold)
					prop.box(a,2.861,.768,.352,.097,.81,ink)
					prop.box(a,2.784,1.093,.285,.077,.177,gold,false,4)
					for k in 7:prop.ball(a+.27*sin(k),1.06,1.36+.22*cos(k),.39,.83,.43,leaf,2,Vector3(sin(k),k,.34))
			else:
				if j==0:
					prop.box(0,.071,-2.1,2.1,.019,2.8,teal)
					for s in [-1,1]:prop.box(.87*s,.082,-2.1,.07,.01,2.68,gold)
				elif j==1 and i in [8,14,15]:
					for s in [-1,1]:
						prop.box(1.864*s,2.837,-2.181,.77,.057,1.532,gold)
						prop.box(1.864*s,2.799,-2.181,.666,.038,1.438,cream,false,4)
						for k in [-1,1]:prop.cyl(1.864*s,3.001,-2.181+.558*k,.042,.318,ink)
				elif j==1:
					prop.box(0,2.23,-sites[i][4]+.36,2.06,1.04,.11,gold)
					prop.box(0,2.23,-sites[i][4]+.43,1.91,.92,.09,blue)
					prop.ball(.36,2.34,-sites[i][4]+.5,.53,.53,.08,"ffae55")
				else:
					prop.cyl(3.07,1.28,-3.8,.26,2.56,gold)
					prop.ball(3.07,2.46,-3.8,.97,.88,.97,cream,4)
			prop.bake()
			decor.append(prop)
		extras[i]=decor

func refresh():
	var m=ledger.state
	identity(m)
	gate.visible=!m.permits
	gate.collision_layer=0 if m.permits else 1
	for i in extras:
		var b=ledger.shop(i)
		var n=m.hq if i==10 else m.homes.get(str(i),0)
		if !b.is_empty():
			n=b.level+1 if b.open else 0
			var l=signs[i]
			l.text=(m.brand+"  /  "+b.name).to_upper()
			var span=minf(sites[i][3]-.42,1.57+sites[i][0].length()*.66)
			l.pixel_size=minf(.0075,(span-.24)/maxf(1.,l.font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,104).x))
			l.modulate=Color(ledger.COLORS[m.color]).lightened(.72)
			emblems[i].text=ledger.LOGOS[m.logo] if brand_initials.is_empty() else brand_initials
			emblems[i].modulate=Color(ledger.COLORS[m.color]).lightened(.61)
			l.outline_size=13
			l.outline_modulate=Color(ledger.COLORS[m.color])
		for j in 3:extras[i][j].visible=j<n
	hq_screen.text=m.brand.to_upper()+"   /   "+str(ledger.count())+" OPEN   /   "+str(m.rep)+" REP"
	hq_screen.pixel_size=minf(.004,5.48/maxf(1.,face.get_string_size(hq_screen.text,HORIZONTAL_ALIGNMENT_LEFT,-1,104).x))
	BUSINESS_FRONTAGE.sync(self)
	business_interior.refresh(m.stores)

func promenade():
	module(0,0)
	for s in [-1,1]:
		for j in 5:
			var x=-46.2-j*2.83
			var z=2.856*s
			cyl(x,.289,z,.29,.69,wood)
			cyl(x,.65,z,.324,.081,steel)
			for k in 4:cyl(x,.39+k*.044,z,.303,.036,cream)
			if j in [0,2,4]:
				cyl(x,.894,z,.082,.496,ink)
				cyl(x,1.131,z,.19,.257,cream,Vector3.ZERO,4)
				cyl(x,1.284,z,.225,.072,ink)
			if j<4 and j!=2:
				for y in [.417,.638]:
					for k in [-1,1]:beam(Vector3(x-1.415,y-.13,z),Vector3(x-1.415+1.415*k,y,z),.041,cream)
		var u=-49.031 if s==1 else -54.69
		box(u,.556,s*2.84,.85,1.115,.252,teal,true)
		box(u,1.141,s*2.84,.912,.097,.32,cream)
		for j in 16:
			var t=j*TAU/16.
			box(u+.318*sin(t),.656+.318*cos(t),s*2.649,.139,.141,.136,chalk if j%4==0 else "ec5528",false,0,Vector3(0,0,-t))
		signboard(u,.158,s*2.702,"LIFE RING",.082,cream,PI if s==1 else 0.)
		for j in 3:
			var x=-47.62-j*2.83
			for dx in [-.116,.116]:cyl(x+dx,.096,2.53*s,.086,.174,steel)
			box(x,.183,s*2.53,.529,.069,.097,ink)
		for j in 6:
			box(148+j*1.66,.015,s*3.044,1.018,.015,.117,cream,false,15)
		for x in [115.,142.,158.,181.]:
			module(x,s*5.11,PI if s==1 else 0.)
			cyl(0,1.972,0,.134,3.94,ink)
			cyl(0,.238,0,.352,.477,steel)
			box(0,3.949,.498,.156,.144,1.087,ink)
			box(0,3.881,.994,.407,.105,.718,cream,false,4)
			box(.473,2.579,0,.742,1.682,.081,teal if x<150 else blue,false,10)
			for k in [-1,1]:box(.412,2.579+k*.857,0,.92,.049,.051,ink)
			disc(.474,2.833,.056,.44,.034,gold,7)
			for j in 3:box(.476,2.405-.106*j,.062,.53-.074*j,.054,.041,chalk)
			signboard(.475,1.986,.069,"AZURE",.123)
			if x in [142.,158.]:
				street_pool(Vector3(0.,3.778,.796),Vector3(0.,-1.,.56),7.6,3.48,"ffe0ab",43.)
			else:
				lantern(0,3.778,.796,7.,2.46)
			collide(origin.translated_local(Vector3(0,1.6,0)),Vector3(.22,3.2,.22))
		module(0,0)
	for x in [136.64,163.13]:
		module(x,-6.124)
		cyl(0,.734,0,.14,1.468,ink)
		box(0,.763,0,1.517,.105,1.31,wood,true,5)
		cyl(0,1.853,0,.06,1.49,steel)
		put(3,Vector3(0,2.56,0),Vector3(2.891,.682,2.891),red if x<150 else teal,Vector3.ZERO,10)
		cyl(0,2.202,0,2.897,.123,chalk)
		for s in [-1,1]:
			box(.977*s,.458,0,.547,.116,.619,teal,true)
			box(1.248*s,.754,0,.087,.64,.588,teal)
			cyl(.977*s,.21,0,.108,.421,ink)
			cyl(.433*s,.946,0,.17,.255,cream)
			cyl(.433*s,1.076,0,.14,.014,dark)
			for j in 2:box(.976*s,.452,-.233+j*.466,.46,.075,.07,wood)
		plant(0,.811,.268,.43)
	for x in [165,170.62,176.24]:
		module(x,8.872)
		cyl(0,.587,0,.084,1.18,steel)
		box(0,1.26,0,.31,.476,.217,ink,true)
		box(0,1.312,-.115,.234,.14,.023,teal,false,4)
		box(0,1.148,-.115,.164,.026,.029,cream)
		cyl(0,1.519,0,.313,.05,gold)
	module(0,0)
