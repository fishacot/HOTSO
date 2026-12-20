extends "res://src/architecture.gd"

const goods=["edac3a","7b9d57","b04f38","e6dac0","367f8c","c6786a"]
# Columns are fill/working pair for each floor plan (left chroma, power, right chroma, power).
# The textile benches are on the left; their second pendant is deliberately quieter.
const ROOM_PRACTICALS := {
	1:["f3e6d3",2.07,"fff2df",2.43], # Mango shelves / checkout.
	2:["fff0dc",2.44,"efdac2",1.85], # Reef Works cutting bench / clothing.
	3:["e8e7df",1.79,"f4eee1",2.50], # Motor Pool storage / service counter.
	4:["f0e7d5",1.88,"fff3df",2.41], # Pier Cargo cartons / sorting counter.
	5:["ffdeb6",1.85,"ffdfba",2.04], # Family cottage seating / galley.
	6:["ffe4ca",1.86,"ffe9d0",2.22], # Cove lounge / tabletop.
	7:["ffdcb7",1.83,"ffe8ce",2.13], # Bayview breakfast / galley.
	9:["e9e8e0",1.75,"f5eedc",2.31], # North Supply bulk / dispatch.
	10:["f3e5d1",1.73,"f6ede0",2.10], # Azure Hall exhibit / lobby.
	12:["f5e7d8",1.96,"ffebd5",2.37], # Portico shelving / ceramic displays.
	13:["fff1df",2.42,"f0dcc7",1.83] # Kite workshop / fitting booth.
}
# Primary floor fields only, not whole-room tint. Footprints and joints are unaltered.
const INTERIOR_FLOORS := {
	0:"c0b5a2",1:"ac977d",2:"af9e86",3:"a6a495",4:"a4a496",5:"9b775e",
	6:"a6886b",7:"ad8e6b",9:"9da093",10:"b0a99a",11:"c8c1ad",12:"ad977e",13:"a89982"
}
func plant(x,y,z,s=1.0):
	cyl(x,y+.19*s,z,.46*s,.38*s,"c36445")
	cyl(x,y+.36*s,z,.52*s,.11*s,"ea8660")
	cyl(x,y+.417*s,z,.43*s,.018*s,dark)
	for i in 8:
		var a=i*PI/4
		ball(x+.16*s*sin(a),y+.62*s,z+.16*s*cos(a),.18*s,(.5+.28*randf())*s,.16*s,[leaf,green,"a9b947"][i%3],2,Vector3(.76,a,0))

func counter(x,z,w,c):
	box(x,.47,z,w,.94,.89,c,true,5)
	box(x,.96,z,w+.15,.1,1.,chalk)
	box(x,.16,z,w+.01,.11,.92,dark)
	box(x,.8,z,w+.01,.045,.92,cream)
	for i in 3:
		box(x+w*.28,.42+i*.11,z+.452,.65,.035,.015,cream)
	box(x-w*.26,1.08,z,.53,.14,.42,steel)
	box(x-w*.26,1.235,z-.07,.38,.24,.19,ink,false,0,Vector3(-.19,0,0))
	box(x-w*.26,1.24,z+.037,.31,.135,.01,teal,false,4,Vector3(-.19,0,0))
	plant(x+w*.38,1.02,z,.5)

func shelf(x,z,w,books=false):
	box(x,1.08,z,w,2.16,.445,wood if books else steel,true)
	for s in [-1,1]:box(x+s*(w*.5-.025),1.08,z+.279,.072,2.16,.432,dark if books else ink)
	for i in 5:
		var h=.16+.416*i
		box(x,h,z+.22,w+.08,.06,.54,cream)
		small=true
		for j in int(w/.24):
			if randf()<.09:continue
			var px=x-w/2+.15+j*.24
			var ht=randf_range(.19,.35)
			var c=goods.pick_random() if books else goods[(i+int(j/3.))%6]
			if books or i%2==0:
				box(px,h+.03+ht*.5,z+.32,.202,ht,.25,c)
				box(px,h+.14,z+.449,.142,.043,.012,cream)
			else:
				cyl(px,h+.03+ht*.5,z+.32,.167,ht,c)
				cyl(px,h+.14,z+.32,.17,.066,cream)
		small=false

# Site IDs come from the immutable location catalog. The motif comes from
# the existing print layout; only paper and pigment change with the collection.
# paper; red/sea/abstract ground; sun, secondary, light, shadow, accent, ink.
const ROOM_PRINT_PALETTES := {
	2:["ddd6bd","93685e","5b7889","597b82","ae925a","62878a","cdd3bd","496971","aa7a5b","485e64"], # Reef: screen-print inks
	5:["e4d6b7","a98b6b","63828b","757f68","c6ad74","7b8b72","cfbf9f","546255","a48265","6a604d"], # Family: aged seaside scrapbook
	6:["ddd1b7","946f62","689198","687d75","c2a174","85998c","ddd1b3","547479","ad826c","565b50"], # Cove: hung tintype tones
	7:["e6dac6","829397","5f7b8a","849297","bd9e73","9cacaa","e0d5ba","5a717e","ae8775","65757a"], # Bayview: weathered blue lithographs
	10:["dedad0","747e81","536878","64777d","ad9c75","779093","d3d3c4","4f6166","ac8b70","485761"], # Azure Hall: civic prints
	11:["e2ddcd","a48175","5b7e85","738c8b","bea479","668c87","d8d4c2","526e6c","ae8778","575f59"], # Pearl: coastal watercolor inks
	13:["e2d8c4","a77671","786c7c","7e7a88","b59b69","8c9492","d8cbb7","62596e","a57870","5d5b64"] # Kite: textile color study
}

const BAYVIEW_BED_PRINT := ["dcd3c1","928778","667873","829297","b29b8c","85938c","d4cab2","576f61","a88986","575f5a"]

func framed(x,y,z,c,site_id: int = -1,room_tag: String = ""):
	var p: Array = BAYVIEW_BED_PRINT if site_id==7 and room_tag=="bed" else ROOM_PRINT_PALETTES.get(site_id,[])
	var authored := not p.is_empty()
	box(x,y,z,1.51,1.09,.07,dark)
	box(x,y,z+.04,1.4,1,.045,p[0] if authored else chalk)
	var ground = p[3 if c==teal else (2 if c==blue else 1)] if authored else c
	box(x,y,z+.07,1.24,.84,.013,ground)
	if c==teal:
		var bars: Array = [p[6],p[5],p[4],p[9],p[8]] if authored else [cream,blue,gold,ink,red]
		for j in 5:box(x-.473+j*.235,y-.109+.085*sin(j),z+.089,.154,.472+.17*sin(j),.018,bars[j])
		cyl(x-.258,y+.215,z+.113,.24,.028,p[4] if authored else gold,Vector3(PI/2,0,0))
		return
	if c==blue:
		cyl(x-.17,y+.071,z+.087,.482,.028,p[4] if authored else "ffb957",Vector3(PI/2,0,0))
		for j in 4:box(x,y-.28+.067*j,z+.106,1.13,.033,.025,(p[6] if j%2 else p[7]) if authored else (cream if j%2 else teal))
		for j in 5:box(x+.268-.048*j,y-.047+.062*j,z+.132,.291-.054*j,.064,.027,p[6] if authored else chalk)
		box(x+.102,y+.052,z+.141,.02,.43,.023,p[9] if authored else dark)
		return
	cyl(x+.23,y+.1,z+.09,.41,.028,p[4] if authored else gold,Vector3(PI/2,0,0))
	for s in [-1,1]:
		box(x+.24*s,y-.2,z+.116,.71,.163,.02,p[5 if s<0 else 7] if authored else teal,false,0,Vector3(0,0,.22*s))

func desk(x,z):
	box(x,.77,z,2.7,.1,1.15,wood,true)
	box(x-.91,.38,z,.62,.76,.96,cream,true)
	for i in 3:box(x-.91,.15+i*.21,z+.49,.28,.045,.04,ink)
	for s in [-1,1]:box(x+1.18,.38,z+s*.39,.085,.76,.08,ink)
	box(x,.96,z-.2,.12,.36,.17,ink)
	box(x,1.28,z-.24,1.03,.62,.09,ink)
	box(x,1.28,z-.19,.94,.53,.012,pane,false,4)
	for i in 8:box(x-.35+i*.1,1.21,z-.18,.051,.08+randf()*.27,.02,green if i<6 else gold,false,4)
	box(x,.845,z+.24,.72,.05,.24,ink)
	cyl(x+.91,.961,z,.17,.28,teal)
	cyl(x+.91,1.105,z,.136,.015,dark)
	box(x,.48,z+1,.6,.145,.6,ink,true)
	cyl(x,.24,z+1,.11,.48,steel)
	for k in 5:
		var v=Vector3(cos(k*TAU/5),0,sin(k*TAU/5))
		beam(Vector3(x,.133,z+1),Vector3(x,.055,z+1)+v*.327,.06,ink)
		cyl(x+v.x*.327,.055,z+1+v.z*.327,.091,.099,ink)
	box(x,1,z+1.26,.59,.78,.11,ink)

func couch(x,z,c):
	box(x,.275,z,2.66,.49,.98,c,true)
	box(x,.735,z-.42,2.63,.69,.23,c)
	box(x,.166,z+.49,2.553,.042,.045,wood)
	for i in 3:
		box(x-.717+i*.717,.886,z-.304,.685,.559,.179,c,false,10,Vector3(-.097,0,0))
	for s in [-1,1]:
		box(x+s*1.21,.54,z,.27,.49,1.,c)
		box(x+s*.534,.544,z,.99,.163,.78,c,false,10)
		box(x+s*.82,.788,z-.08,.42,.43,.17,gold if s==1 else cream,false,0,Vector3(-.22,0,s*.28))

func room(kind,w,d,c,id):
	var back=-d+.27
	var left=-w/2+1.27
	var right=-left
	var home=kind=="house"
	finish_room(kind,w,d,c,id)
	dress_room(kind,w,d,c,id)
	var workshop=kind in ["garage","freight","depot"]
	var floor_color: String = INTERIOR_FLOORS.get(id,"cabdae" if kind=="wash" else "b99572")
	box(0,.009,-d*.5,w-.21,.024,d-.19,floor_color,false,1 if workshop or kind=="office" else (9 if kind in ["diner","wash"] else 5))
	if kind in ["diner","wash"]:
		# Fired tile has value variation, not black-and-white chequerboard glare.
		var tile_color := ("9f9e90" if id==11 else "92998b") if kind=="diner" else "71929e"
		for x in roundi(w):
			for z in int(d):
				if (x+z)%2==0:box(x-w*.5+.5,.028,-.5-z,.994,.011,.994,tile_color)
	var pair: Array = ROOM_PRACTICALS.get(id,["ffc281",2.51,"ffc281",2.51])
	for i in [-1,1]:
		var z=-d*.48
		var pick := 0 if i<0 else 2
		var diffuser: String = pair[pick]
		if kind=="diner":
			cafe_pendant(w,d,i,id)
		elif kind in ["market","wash","office"] or workshop:
			box(i*w*.244,2.989,z,2.05,.134,.334,steel)
			for j in [-1,1]:
				box(i*w*.244,2.904,z+.085*j,1.865,.081,.09,diffuser,false,4)
		else:
			cyl(i*w*.244,2.896,z,.037,.735,ink)
			put(3,Vector3(i*w*.244,2.574,z),Vector3(.664,.314,.664),c)
			cyl(i*w*.244,2.418,z,.673,.029,cream)
			ball(i*w*.244,2.412,z,.355,.177,.355,diffuser,4)
		if kind!="diner":
			bulb(i*w*.244,2.2,z,5.65,pair[pick+1])
			lights[-1].light_color=Color(diffuser)
		box(i*(w/2-.16),.174,-d*.5,.07,.31,d-.34,dark)
	box(0,.174,back,w-.3,.31,.11,dark)
	if home:
		framed(left+1,1.69,back,blue,id)
		couch(left+1,back+1,teal if id%2 else red)
		box(left+1,.038,back+2.61,3.63,.02,2.53,"a74c38")
		for s in [-1,1]:box(left+1+s*1.51,.054,back+2.61,.06,.01,2.43,cream)
		box(left+1,.36,back+2.61,1.71,.12,.88,wood,true)
		for a in [-.65,.65]:box(left+1+a,.19,back+2.61,.1,.38,.72,dark)
		box(left+.62,.46,back+2.68,.53,.062,.33,blue,false,0,Vector3(0,.22,0))
		plant(left+1.52,.43,back+2.5,.42)
		box(right-.35,.26,back+1.57,2.19,.48,2.78,wood,true)
		box(right-.35,.55,back+1.57,2.13,.22,2.76,chalk)
		box(right-.35,.69,back+1.98,2.18,.17,1.96,c,false,10)
		for s in [-1,1]:ball(right-.35+s*.53,.735,back+.62,.96,.27,.54,chalk)
		shelf(.34,back+.33,1.14,true)
		plant(left,0,-1)
		box(right,.483,-1.2,1.8,.95,.76,wood,true)
		box(right,.985,-1.2,1.95,.074,.89,chalk)
		cyl(right+.34,1.315,-1.21,.044,.66,ink)
		put(3,Vector3(right+.34,1.595,-1.21),Vector3(.56,.41,.56),cream,Vector3.ZERO,4)
		bulb(right+.34,1.45,-1.21,2.4,.93 if id==6 else 1.59)
		lights[-1].light_color=Color("ffe1ba")
	elif workshop:
		workshop_props(kind,w,d)
		for i in 3:
			shelf(left+1+i*3.015,back+.26,2.746)
		for i in 3:
			for j in 3-i:
				var x=left+i*1.12
				var z=-3.45
				box(x,.56+j*1.07,z,1.05,1.06,1.21,"b38251",true)
				box(x,.56+j*1.07,z,.16,1.066,1.23,cream)
				box(x+.29,.68+j*1.07,z+.624,.26,.161,.017,chalk)
		for i in 4:cyl(right,.144+.262*i,-2.06,1.08,.248,ink)
		counter(right-1,-d*.54,3.42,"a48777" if kind=="garage" else "5b6863")
		for i in 4:
			cyl(right-1.12+i*.32,1.26,-d*.54,.2,.47,steel)
		if kind=="garage":
			box(-.49,.22,-4,1.15,.42,.83,red,true)
			cyl(-.49,.7,-4,.59,.66,steel)
			for i in 6:cyl(-.49,.52+i*.094,-4,.7,.042,ink)
			box(-.49,1.055,-4,.844,.062,.547,steel)
	elif kind=="wash":
		for i in 5:
			var x=left+i*(w-2.54)/4
			for j in 2:
				var y=.7+j*1.32
				box(x,y,back+.71,1.58,1.31,1.28,"c8d3cc",true)
				for a in [[1.,steel],[.83,ink],[.68,pane]]:
					cyl(x,y-.091,back+1.37+(1.-a[0])*.21,a[0],.09,a[1],Vector3(PI/2,0,0))
				box(x,y+.48,back+1.39,1.39,.21,.08,teal)
				box(x+.36,y+.48,back+1.44,.42,.115,.011,cream,false,4)
		counter(left+1,-2.31,2.9,teal)
		plant(right,-.01,-1.21)
		couch(right-1,-2.6,blue)
	elif kind=="diner":
		counter(1.53,-d*.58,w*.59,"4c6560" if id==11 else "916657")
		for i in 4:
			cyl(.092+i*1.26,.42,-d*.58+1.02,.11,.81,steel)
			if id==11:
				cyl(.092+i*1.26,.846,-d*.58+1.02,.54,.15,"94635e",Vector3.ZERO,10)
			else:
				cyl(.092+i*1.26,.846,-d*.58+1.02,.54,.15,red)
		for j in (1 if id==11 else 2):
			var z=-2.26-j*3.47
			for s in [-1,1]:
				box(left+.55,.31,z+s,2.16,.58,.72,c,true,10)
				box(left+.55,.821,z+s*1.25,2.16,.74,.2,c,false,10)
			box(left+.55,.845,z,2.03,.1,1.,cream,true)
			cyl(left+.55,.42,z,.15,.84,steel)
			for i in 2:cyl(left+i*.22,1.036,z,.135,.294,[red,gold][i])
		box(.8,2.171,back,3.73,1.579,.22,dark)
		signboard(.8,2.626,back+.121,"COASTAL LUNCH" if id==11 else "DAILY SPECIALS",.218,gold)
		signboard(.8,2.311,back+.121,"REEF TACOS    8" if id==11 else "LIME PIE    4.50",.177)
		signboard(.8,2.029,back+.121,"GUAVA FIZZ    3" if id==11 else "BLACK COFFEE    2",.177)
		shelf(right-.36,back+.29,1.71)
		box(-2.42,1.16,back+.73,1.39,2.32,1.28,cream,true)
		box(-2,1.48,back+1.4,.09,.69,.08,steel)
	elif kind=="market":
		for i in 3:
			if id==12:gift_shelf(left+.72+i*3.39,back+.26,i)
			else:shelf(left+.72+i*3.39,back+.26,3.19)
		for i in 2:
			if id==12:gift_shelf(left+1.05,-2.4-i*2.23,i+2)
			else:shelf(left+1.05,-2.4-i*2.23,3.2)
		counter(right-1,-2.66,3.35,c)
		if id==12:
			for j in 2:
				var x=right-1.025+j*1.454
				box(x,.447,-4.67,1.421,.875,1.26,wood,true,5)
				box(x,.926,-4.67,1.453,.075,1.264,cream)
				for s in [-1,1]:
					for k in [-1,1]:
						box(x+s*.636,1.264,-4.67+.58*k,.041,.694,.044,gold,false,11)
					if j==0:
						ceramic_vase(x+s*.279,-4.65,c if s==1 else red)
					else:
						box(x+s*.294,1.136,-4.65,.456,.367,.441,teal if s==1 else red)
						box(x+s*.294,1.322,-4.65,.068,.023,.461,gold)
						box(x+s*.294,1.141,-4.411,.054,.386,.026,gold)
				glazing(Vector3(x,1.26,-4.068),Vector3(1.279,.609,.025),Vector3.ZERO)
				box(x,1.603,-4.653,1.354,.053,1.224,wood,false,5)
		else:
			for i in 2:
				box(right-1+i*1.32,.43,-4.67,1.28,.85,1.36,wood,true)
				for j in 30:ball(right-1+i*1.32+randf_range(-.53,.53),.91+randf()*.087,-4.67+randf_range(-.54,.54),.22,.22,.22,[leaf,red][i])
	else:
		if kind!="studio":desk(left+1,-d*.55)
		desk(right-1,back+1.5)
		shelf(left+1,back+.29,3.4,true)
		couch(right-1,-2.1,c)
		plant(left,0,-1.2)
		if kind=="office":framed(.7,1.91,back,teal,id)
		if kind=="radio":
			for s in [-1,1]:
				box(s*1.48,1.3,-3.16,.73,1.18,.55,ink,true)
				cyl(s*1.48,1.29,-2.86,.55,.05,gold,Vector3(PI/2,0,0))
				cyl(s*1.48,1.29,-2.82,.24,.05,ink,Vector3(PI/2,0,0))
			box(0,.51,-3.1,3.84,.92,.97,dark,true)
			box(0,1,-3.1,2.14,.11,.91,steel)
			for i in 12:
				box(-.87+.16*i,1.06,-3.1,.03,.02,.63,ink)
				box(-.87+.16*i,1.092,-3.35+randf()*.5,.096,.065,.12,red if i%3 else chalk)
	if home:
		# A compact galley opposite the dining area.
		origin=base.translated_local(Vector3(w*.5-.21,0,-d*.51))*Transform3D(Basis(Vector3.UP,-PI/2),Vector3.ZERO)
		box(.68,.46,.46,2.61,.88,.82,"b69570",true)
		box(.68,.943,.46,2.74,.114,.92,"d7cdb6",false,9)
		for j in 3:
			var u=-.18+.86*j
			box(u,.468,.884,.79,.76,.057,cream)
			box(u,.698,.932,.21,.047,.046,dark)
			box(u,2.19,.29,.846,.846,.5,"b89a74")
			box(u,2.19,.56,.782,.771,.044,cream)
			box(u,1.95,.605,.22,.047,.069,dark)
		box(.92,1.006,.46,.96,.037,.6,steel)
		box(.92,1.03,.46,.81,.036,.498,pane)
		cyl(.92,1.21,.15,.06,.42,steel)
		box(.92,1.413,.31,.058,.062,.32,steel)
		cyl(-.169,1.17,.52,.287,.351,red)
		cyl(-.169,1.361,.52,.307,.05,steel)
		origin=base
		# Reading light and framed album above the bed.
		framed(right-.48,1.89,back,["d5644d",blue,teal][id%3],id,"bed")
		box(right-2.01,.316,back+.81,.697,.6,.753,wood,true)
		cyl(right-2.01,.821,back+.81,.048,.42,ink)
		put(3,Vector3(right-2.01,1.123,back+.81),Vector3(.505,.339,.516),cream,Vector3.ZERO,4)
	elif kind=="diner":
		origin=base.translated_local(Vector3(-w*.5+.19,0,-d*.5))*Transform3D(Basis(Vector3.UP,PI/2),Vector3.ZERO)
		for j in [-1.74,1.74]:
			framed(j,1.99,.012,teal if j>0 else red,id)
		origin=base
		for j in (1 if id==11 else 2):
			var z=-2.26-j*3.47
			cyl(left+1.05,.923,z,.51,.05,chalk)
			for i in 3:cyl(left+1.05,.98+i*.06,z,.36,.058,cream if i%2 else "b46c38")
			cyl(left+1.05,1.123,z,.193,.055,"9c4028")
			box(left+1.05,1.163,z,.092,.031,.092,gold)
		for j in 4:
			cyl(.143+j*.229,1.12,-d*.58,.175,.216,chalk)
			cyl(.143+j*.229,1.23,-d*.58,.147,.014,dark)
	elif kind=="wash":
		for j in 3:
			box(right-1.34,.65+j*.12,-2.5,.73,.115,.48,[cream,teal,gold][j])
		for j in 5:
			var a=left+.063+j*.39
			box(a,1.219,-2.31,.277,.391,.223,goods[j])
			cyl(a,1.441,-2.31,.122,.073,chalk)
			box(a,1.244,-2.18,.21,.202,.02,cream)
	elif kind=="radio":
		box(0,2.393,back+.14,2.796,.663,.104,ink)
		signboard(0,2.393,back+.207,"ON AIR",.395,"ff8762")
		for j in 3:
			var u=left+.477+j*.66
			cyl(u,1.332,back+.79,.47,.069,ink,Vector3(PI/2,0,0))
			cyl(u,1.332,back+.836,.153,.036,gold,Vector3(PI/2,0,0))
		beam(Vector3(-.91,1.031,-3.42),Vector3(-.91,1.76,-3.42),.038,ink)
		beam(Vector3(-.91,1.76,-3.42),Vector3(-.49,1.583,-3.16),.043,ink)
		ball(-.489,1.585,-3.16,.136,.132,.19,ink)
	elif kind=="market":
		for j in 2:
			box(left+1.05,2.581,-2.4-j*2.23,2.063,.48,.091,teal)
			signboard(left+1.05,2.58,-2.334-j*2.23,(["CARDS","HOME"][j] if id==12 else ("PANTRY" if j==1 else "SNACKS")),.241,chalk)
			for s in [-1,1]:
				box(left+1.05+s*.71,2.99,-2.4-j*2.23,.027,.37,.046,ink)

func cafe_pendant(w: float,d: float,side: int,id: int):
	# Reuse the original pair of lights: a pool on the counter and soft booth fill.
	var task := side>0
	var x := w*.283 if task else -w*.188
	var z := -d*.581 if task else -d*.679
	var pearl := id==11
	var width := .59 if task else .47
	cyl(x,3.072,z,.169,.119,"575b55",Vector3.ZERO,11)
	cyl(x,2.872,z,.034,.364,ink)
	put(3,Vector3(x,2.566,z),Vector3(width,.295,width),
		"697e77" if pearl else "71635a",Vector3.ZERO,11 if pearl else 9)
	cyl(x,2.425,z,width+.016,.049,"a39170" if pearl else "5c5852",Vector3.ZERO,11)
	cyl(x,2.393,z,width*.82,.029,"ffddac",Vector3.ZERO,4)
	bulb(x,2.27,z,4.62 if task else 4.42,2.46 if task else 1.69)
	lights[-1].light_color=Color("ffd09e") if task else Color("ffe1be")

func finish_room(kind,w,d,c,id):
	var left=-w*.5+.204
	var back=-d+.202
	var half=w*.5
	var home=kind=="house"
	var shop=kind in ["wash","market","diner"]
	var factory=kind in ["garage","freight","depot"]
	# Ceiling coves, conduits, wainscot and baseboards.
	small=true
	for side in [-1,1]:
		var edge=-left*side
		box(edge,3.055,-d*.5,.205,.157,d-.283,steel if factory else cream)
		box(edge-.042*side,.331,-d*.5,.094,.056,d-.368,wood if home else cream)
		if factory:
			for j in 2:
				cyl(edge-side*.116,2.874-.166*j,-d*.5,.113,d-.55,red if j==0 else steel,Vector3(PI/2,0,0))
			for j in 4:box(edge-side*.1,1.55,-1.3-j*2.39,.182,3.075,.234,steel)
		else:
			box(edge,.67,-d*.5,.123,.707,d-.39,c,false,9)
			box(edge-side*.021,1.057,-d*.5,.151,.087,d-.394,chalk)
			for j in 14:box(edge-.063*side,.684,-.584-j*.515,.029,.695,.037,cream)
	box(0,3.039,back,w-.383,.19,.183,cream if !factory else steel)
	box(0,1.071,back,w-.41,.075,.104,cream if !factory else gold)
	for j in 5:
		box(0,3.119,-.79-j*(d-1.5)*.25,w-.45,.063,.131,wood if home else (steel if factory else "b7aa92"))
	if home:
		box(1.289,1.566,back+1.46,.159,3.11,2.86,["9eae90","92aebb","d4ab83"][id%3],true,9)
		box(1.283,1.565,back+2.914,.191,3.098,.117,wood)
		box(half-1.65,.527,back+.224,2.306,.914,.195,dark)
		for j in 5:
			box(half-2.526+j*.425,.816,back+.344,.394,.308,.084,wood)
		for j in 2:
			box(half-1.643,.788,back+2.734+j*.129,2.177,.031,.063,cream)
		# One side of each cottage doubles as a studio, study or breakfast nook.
		origin=base.translated_local(Vector3(left,0,-2.423))*Transform3D(Basis(Vector3.UP,PI/2),Vector3.ZERO)
		if id in [8,11]:
			desk(0,.685)
			framed(0,2.16,0,blue,id)
		elif id==10:
			shelf(.0,.25,2.138,true)
			plant(1.42,.029,.48,1.264)
		else:
			box(0,.449,.482,1.91,.833,.791,"844930",true,5)
			box(0,.891,.47,2.03,.098,.859,wood)
			for s in [-1,1]:
				box(.462*s,.511,.884,.851,.57,.048,"bc8458")
				disc_knob(.29*s,.663,.939)
			if id==5:
				turntable(0,.95,.483)
			else:
				cyl(.33,1.152,.474,.379,.39,red)
				box(-.317,1.148,.483,.564,.383,.324,steel)
				for j in 2:box(-.318,1.341,.421+j*.15,.428,.014,.049,ink)
			framed(0,1.991,.023,["9a4352","287579","b26338"][id%3],id)
		origin=base
	elif shop:
		if kind=="diner":
			for j in 4:
				var x=.092+j*1.26
				cyl(x,.089,-d*.58+1.02,.473,.105,steel)
				cyl(x,.718,-d*.58+1.02,.435,.088,steel)
				cyl(x,.802,-d*.58+1.02,.559,.037,cream)
				shade(x,-d*.58+1.02,1.,1.,.041,.375)
			for j in (1 if id==11 else 2):
				var z=-2.26-j*3.47
				for s in [-1,1]:
					box(left+1.616,1.175,z+s*1.25,2.226,.081,.241,cream)
					box(left+1.616,.554,z+s*1.,2.201,.097,.758,"aa3426")
					for k in 6:box(left+.732+k*.359,.889,z+s*1.153,.031,.447,.064,"992c23")
				box(left+1.331,1.015,z+.205,.29,.207,.144,steel)
				box(left+1.331,1.141,z+.205,.159,.091,.054,chalk)
			box(.673,.384,-d*.58+.602,4.748,.057,.067,"b28c5b")
			box(half-1.288,1.397,-d*.58,1.,.781,.393,steel)
			box(half-1.288,1.29,-d*.58+.19,.796,.459,.237,ink)
			for j in 3:box(half-1.561+j*.256,1.658,-d*.58+.209,.148,.081,.045,red if j==0 else cream)
		elif kind=="market":
			for j in 3:
				var x=left+.81+j*.671
				box(x,1.668,-1.643,.518,.707,.041,[red,teal,gold][j])
				box(x,1.787,-1.615,.426,.089,.031,chalk)
				disc_knob(x,1.549,-1.612)
			# Hanging price rail in front of the pantry gondola.
			box(left+1.594,1.668,-1.716,2.619,.061,.138,ink)
			for j in 2:box(left+.78+j*1.58,2.39,-1.67,.029,1.507,.029,steel)
		else:
			for j in 5:
				var x=left+1.066+j*(w-2.54)/4
				for row in 2:
					var y=.7+row*1.32
					box(x-.512,y+.48,back+1.533,.21,.12,.046,ink)
					disc_knob(x-.201,y+.48,back+1.552)
					box(x+.445,y-.043,back+1.504,.082,.261,.084,stone)
	elif factory:
		origin=base.translated_local(Vector3(-left,0,-d*.72))*Transform3D(Basis(Vector3.UP,-PI/2),Vector3.ZERO)
		box(0,1.654,.058,3.913,1.682,.107,ink)
		for j in 5:
			box(-1.479+j*.741,1.68,.137,.607,.803,.062,[cream,stone,gold,cream,chalk][j])
			for i in 5:box(-1.51+j*.741,1.536+i*.094,.174,.385,.024,.022,steel)
		origin=base
		for j in (4 if kind=="garage" else 5):
			var x=half-.722-j*.759
			box(x,1.028,back+.529,.792,2.03,.731,teal if kind=="garage" else steel,true)
			box(x,.994,back+.91,.703,1.894,.071,"577676")
			for k in 3:box(x,1.645+k*.079,back+.958,.437,.04,.028,ink)
			box(x+.223,.99,back+.974,.046,.237,.061,cream)
		for s in [-1,1]:
			box(s*(half-1.04),.034,-d*.5,.104,.014,d-.72,gold)
			for j in 6:box(s*(half-1.264),.036,-1.011-j*.354,.333,.015,.15,gold,false,0,Vector3(0,.413*s,0))
	else:
		for s in [-1,1]:
			origin=base.translated_local(Vector3(s*(-left),0,-d*.53))*Transform3D(Basis(Vector3.UP,-PI/2*s),Vector3.ZERO)
			if kind=="radio":
				for j in 12:
					box(-2.068+j*.376,2.042,.096,.323,1.496,.145,ink if j%2==0 else "43576a")
				for j in 3:
					var x=-1.49+j*1.49
					var y=2.08+sin(j*2.81)*.243
					cyl(x,y,.203,.984,.105,dark,Vector3(PI/2,0,0))
					cyl(x,y,.27,.321,.042,[gold,teal,red][j],Vector3(PI/2,0,0))
			else:
				framed(1.21,1.971,.078,teal,id)
				framed(-1.21,1.971,.078,red,id)
			origin=base
		if kind=="radio":
			for j in 2:
				var unit=1.85*j-.929
				box(unit,1.266,-3.483,.188,.378,.113,ink)
				for i in 4:box(unit,1.166+i*.072,-3.413,.103,.04,.039,green if i<3 else red,false,4)
			box(0,.034,-2.03,3.848,.014,1.34,"395261")
		else:
			box(0,.526,back+.667,2.065,1.034,.818,steel,true)
			for j in 3:
				box(0,.263+.307*j,back+1.099,1.961,.266,.07,stone)
				box(0,.263+.307*j,back+1.147,.341,.058,.047,ink)
			for i in 4:box(-.583,1.092+i*.058,back+.697,.587,.053,.451,chalk,false,0,Vector3(0,i*.108,0))
	small=false

func disc_knob(x,y,z):
	cyl(x,y,z,.105,.091,cream,Vector3(PI/2,0,0))

func turntable(x,y,z):
	box(x,y+.105,z,.843,.193,.595,ink)
	cyl(x-.065,y+.225,z,.494,.065,"393546")
	cyl(x-.065,y+.261,z,.15,.023,gold)
	beam(Vector3(x+.313,y+.262,z-.183),Vector3(x+.097,y+.299,z+.013),.019,stone)
	for s in [-1,1]:
		box(x+s*.716,y+.26,z,.416,.527,.411,dark)
		cyl(x+s*.716,y+.217,z+.23,.292,.066,ink,Vector3(PI/2,0,0))
		disc_knob(x+s*.716,y+.217,z+.241)


func pallet(x,z,rows):
	for s in [-1,0,1]:box(x+s*.742,.103,z,.137,.175,1.53,wood)
	for j in 7:box(x,.207,z-.665+j*.222,1.735,.084,.182,"c29358")
	shade(x,z,2.676,2.274,.04,.46)
	collide(origin.translated_local(Vector3(x,.12+rows*.264,z)),Vector3(1.685,.239+rows*.528,1.532))
	for j in rows:
		for side in [-1,1]:
			var a=x+.405*side
			var y=.513+j*.536
			box(a,y,z,.791,.53,1.327,"bb824e" if j%2 else "d6a36a")
			box(a,y,z,.121,.537,1.334,"905636")
			box(a+.178,y,z+.678,.193,.153,.009,cream)
			for k in 7:box(a+.112+k*.022,y,z+.688,.011 if k%2 else .006,.081,.007,dark)
	for s in [-1,1]:
		box(x+s*.213,.224+rows*.268,z,.039,.268+rows*.535,1.352,"32485b")

func workshop_props(kind,w,d):
	var half=w*.5
	# A painted floor boundary leaves a clear lane to the recorder.
	for j in 10:
		box(-2.42,.032,-1.34-.795*j,.121,.018,.637,gold)
		box(2.436,.032,-1.34-.795*j,.087,.018,.64,gold)
	for j in range(-2,3):
		box(j*.933,.033,-7.365,.83,.014,.087,gold)
	for s in [-1,1]:
		box(s*2.4,2.942,-6.29,.139,.25,5.87,ink)
		box(s*2.4,2.814,-6.29,.211,.039,5.87,"dd8a2e")
		for j in 4:box(s*2.4,2.944,-3.88-j*1.61,.219,.32,.14,steel)
	box(0,2.707,-7.64,5.471,.311,.235,steel)
	box(0,2.717,-7.473,3.208,.554,.144,"1d3444")
	signboard(0,2.719,-7.388,"SERVICE" if kind=="garage" else ("DISPATCH" if kind=="freight" else "STORAGE"),.269)
	if kind=="garage":
		# Low twin ramps and axle stands for the engine test rig.
		for s in [-1,1]:
			var x=-.49+1.286*s
			box(x,.09,-4.84,.522,.132,3.993,ink)
			box(x,.191,-4.84,.49,.097,3.85,"b8392d")
			for j in 15:box(x,.241,-3.14-j*.238,.409,.022,.051,dark)
			box(x,.984,-5.706,.262,1.928,.37,red,true)
			box(x,1.937,-5.706,.471,.116,.572,ink)
			box(x,1.36,-5.477,.143,.939,.106,steel)
			for j in 3:box(x,.689+j*.164,-5.515,.287,.078,.037,gold)
			beam(Vector3(x,.44,-5.489),Vector3(-.49+s*.388,.511,-4.237),.112,steel)
			cyl(-.49+s*.315,.706,-4,.137,.676,cream)
		for k in 2:
			var x=3.24+k*1.33
			for i in 3:
				cyl(x,.214+.348*i,-7.99,1.187,.337,ink)
				for j in 2:cyl(x,.147+.348*i+.117*j,-7.99,1.202,.029,"181e28")
			cyl(x,1.089,-7.99,.756,.043,steel)
			cyl(x,1.123,-7.99,.457,.039,dark)
		box(-3.892,.581,-7.141,2.428,1.128,.921,red,true)
		for j in 5:
			box(-3.892,.221+.184*j,-6.65,2.287,.162,.072,"972d2c")
			box(-3.892,.248+.184*j,-6.594,1.75,.044,.082,steel)
		box(-3.892,1.173,-7.141,2.552,.082,1.031,ink)
		for j in 4:cyl(-4.717+j*.24,1.413,-7.14,.172,.382,goods[j])
	else:
		pallet(-3.931,-6.207,3)
		pallet(-1.991,-6.673,2)
		pallet(3.382,-7.113,2)
		if kind=="depot":pallet(-4.43,-1.599,2)
		# Pallet truck parked in the rear aisle.
		var x=.749 if kind=="freight" else .024
		var z=-6.072
		for side in [-1,1]:
			box(x+side*.336,.165,z+.51,.229,.137,1.871,gold)
			cyl(x+side*.336,.139,z+1.382,.21,.252,ink,Vector3(0,0,PI/2))
			cyl(x+side*.215,.179,z-.489,.296,.19,ink,Vector3(0,0,PI/2))
		box(x,.36,z-.35,1.028,.327,.471,gold,true)
		cyl(x,.663,z-.376,.175,.51,steel)
		beam(Vector3(x,.86,z-.377),Vector3(x,1.463,z-.127),.075,ink)
		box(x,1.46,z-.125,.55,.061,.062,ink)
		box(x,1.658,z-.125,.55,.061,.062,ink)
		for s in [-1,1]:box(x+.261*s,1.56,z-.125,.052,.201,.074,ink)
		for n in 3:
			var px=half-1.152-n*.651
			var pz=-3.568
			box(px,.064,pz,.502,.08,.505,ink)
			put(3,Vector3(px,.402,pz),Vector3(.437,.642,.437),"ee592b")
			cyl(px,.417,pz,.244,.097,chalk)

func dress_room(kind,w,d,c,id):
	var rear=-d+.27
	var edge=w*.5-1.27
	if kind=="diner":
		if id==11:
			var px=-edge+.56
			cyl(px,.839,-5.75,1.573,.123,wood,Vector3.ZERO,5)
			cyl(px,.461,-5.75,.211,.826,steel)
			collide(origin.translated_local(Vector3(px,.466,-5.75)),Vector3(1.36,.891,1.36))
			for j in 3:
				var a=j*TAU/3
				var v=Vector3(sin(a),0,cos(a))
				var q=Vector3(px,0,-5.75)+v*1.034
				cyl(q.x,.503,q.z,.629,.152,teal)
				cyl(q.x,.24,q.z,.14,.48,ink)
				box(q.x+v.x*.289,.788,q.z+v.z*.289,.59,.624,.094,teal,true,10,Vector3(0,a,0))
				cyl(px+v.x*.519,.923,-5.75+v.z*.519,.391,.042,chalk)
			plant(px,.91,-5.75,.58)
		for k in [-1,1]:
			box(.8,2.171+k*.789,rear+.133,3.91,.075,.097,wood)
			box(.8+1.902*k,2.171,rear+.133,.067,1.626,.098,wood)
		# Pastry display, price cards and countertop steel rails.
		var z=-d*.58
		box(1.944,1.06,z,1.646,.092,.763,ink)
		for s in [-1,1]:
			for t in [-1,1]:box(1.942+s*.773,1.373,z+.33*t,.051,.644,.051,steel)
		for j in 2:
			var y=1.105+.269*j
			box(1.944,y,z,1.58,.037,.66,chalk)
			for k in 4:
				var x=1.38+.38*k
				cyl(x,y+.053,z,.295,.071,"ae6c36")
				ball(x,y+.118,z,.291,.167,.285,cream if j else gold)
				ball(x,y+.205,z,.083,.084,.082,red)
				box(x,y+.06,z+.322,.217,.089,.012,ink)
		box(1.944,1.694,z,1.659,.084,.808,c)
		glazing(Vector3(1.944,1.368,z+.343),Vector3(1.57,.572,.02),Vector3.ZERO)
	elif kind=="house":
		var premium=id>=14 or id==8
		var x=1.-edge
		var z=rear+2.61
		for j in 7:box(x-1.55+j*.509,.051,z,.075,.009,2.417,c,false,10)
		for j in 3:box(x+.083,.454+j*.058,z-.214,.47,.053,.293,[dark,cream,c][j],false,0,Vector3(0,.124*j,0))
		cyl(x-.613,.525,z-.21,.158,.183,chalk)
		cyl(x-.613,.621,z-.21,.132,.016,dark)
		for k in 5:
			box(edge-1.17+k*.404,.784,rear+2.418,.177,.025,.538,cream,false,10)
		for j in 4:
			box(edge-.724,.332+.183*j,-.803,.887,.154,.053,teal if premium else dark)
			box(edge-.724,.332+.183*j,-.762,.228,.029,.046,gold)
		if premium:
			for k in range(13):
				box(x-1.421+k*.236,1.634,rear-.068,.124,2.793,.067,wood,false,5)
			for s in [-1,1]:
				ball(x+s*.912,.889,rear+1.184,.646,.627,.351,cream,10,Vector3(.26,0,.227*s))
				cyl(x+s*1.222,2.626,rear+.652,.034,1.03,ink)
				ball(x+s*1.222,2.146,rear+.652,.326,.381,.326,"ffcf78",4)
		else:
			box(x,.822,rear+1.34,.95,.124,.537,c,false,10)
			for j in 3:box(x+.355-j*.11,.888,rear+1.34,.041,.024,.519,chalk)
	elif kind=="studio":
		var x=-2.53
		var z=-4.48
		box(x,.814,z,2.866,.111,1.28,wood,true,5)
		for s in [-1,1]:
			box(x+s*1.241,.41,z,.094,.822,1.074,ink)
			box(x+s*.916,.611,z+.466,.613,.338,.178,cream)
			box(x+s*.916,.61,z+.568,.248,.051,.053,steel)
		box(x,.886,z,1.903,.029,.874,teal)
		for j in 21:box(x-.927+j*.091,.904,z+.404,.015,.009,.067 if j%5 else .125,chalk)
		box(x,.93,z,.883,.071,.406,cream)
		for j in 5:
			cyl(x-.74+j*.303,1.058,z-.463,.169,.376,[c,gold,red,blue,cream][j])
			cyl(x-.74+j*.303,1.262,z-.463,.202,.046,wood)
		cyl(x+.18,1.404,z,.134,.221,red)
		cyl(x+.454,1.231,z,.221,.113,steel,Vector3(0,0,PI/2))
		for j in 4:box(x+1.054,.934+j*.116,z+.072,.652,.105,.738,goods[j],false,10)
		for s in [-1,1]:
			var u=s*(edge-.411)
			cyl(u,.09,-.68,.649,.13,ink)
			cyl(u,.914,-.68,.069,1.732,steel)
			ball(u,1.183,-.68,.418,.826,.303,cream,10)
			ball(u,1.439,-.68,.682,.251,.364,cream,10)
			cyl(u,1.617,-.68,.158,.267,wood)
			cyl(u,1.796,-.68,.139,.104,gold)
			ball(u,1.198,-.68,.513,.622,.392,c if s==1 else red,10)
			collide(origin.translated_local(Vector3(u,.878,-.68)),Vector3(.57,1.77,.533))
	elif kind=="market":
		for j in 3:
			var x=edge-1+j*.659
			box(x,2.414,-4.667,.623,.489,.088,ink)
			signboard(x,2.441,-4.609,(["VASES","ART","GIFTS"][j] if id==12 else ["KIWI","LIME","APPLE"][j]),.123,chalk)
			box(x,2.764,-4.667,.031,.712,.042,steel)
			box(x,2.309,-4.611,.406,.047,.025,gold)
		for j in 3:
			box(-edge+.718+j*3.39,2.32,rear+.341,2.944,.351,.129,c)
			signboard(-edge+.718+j*3.39,2.323,rear+.42,(["LOCAL","DESIGN","OBJECTS"][j] if id==12 else ["PANTRY","COFFEE","SPICES"][j]),.193)
	elif kind=="office":
		for j in 16:
			box(1.85+(j-7.5)*.49,1.562,rear+.016,.316,3.046,.096,wood,false,5)
		for j in 3:
			var x=.55+j*1.25
			for s in [-1,1]:
				box(x,.883,-8.5+s*.685,.712,.021,.509,ink)
				box(x,.901,-8.5+s*.685,.32,.013,.396,cream)
				cyl(x+.4,.972,-8.5+s*.685,.117,.213,teal)
				cyl(x+.4,1.082,-8.5+s*.685,.095,.02,dark)
			cyl(x,2.788,-8.5,.036,.648,ink)
			cyl(x,2.457,-8.5,.661,.082,ink)
			cyl(x,2.41,-8.5,.604,.038,cream,Vector3.ZERO,4)
		bulb(1.8,2.21,-8.5,5.4,2.26)
		lights[-1].light_color=Color("ffdfb8")
		box(1.82,.046,-8.5,5.186,.026,4.968,"304d61",false,10)
		for s in [-1,1]:
			box(1.82+s*2.43,.063,-8.5,.048,.013,4.767,gold)
			plant(1.82+s*3.476,0,-11.5,1.73)
	else:
		for j in 3:
			box(-edge+1+j*3.015,2.399,rear+.49,2.884,.365,.111,ink)
			signboard(-edge+1+j*3.015,2.41,rear+.558,["TOOLS","PARTS","OIL"][j] if id==3 else ["INBOUND","SORTING","OUTBOUND"][j],.173,gold)
		for s in [-1,1]:
			box(2.06*s,.034,-2.1,.091,.012,3.796,gold,false,15)
			for j in 5:box(2.391*s,.034,-.741-j*.704,.576,.012,.122,gold,false,15,Vector3(0,-.434*s,0))

func ceramic_vase(x,z,c):
	component("Urn",x,.971,z,.765,.715,.765,c,9)
	cyl(x,1.387,z,.419,.043,gold,Vector3.ZERO,11)
	cyl(x,1.417,z,.326,.018,ink)

func gift_shelf(x,z,variant):
	box(x,1.044,z,3.17,2.083,.273,"396573",true,9)
	for s in [-1,1]:box(x+1.553*s,1.054,z+.201,.092,2.104,.535,wood,false,5)
	for j in 4:
		var y=.143+j*.633
		box(x,y,z+.242,3.15,.072,.592,cream)
		box(x,y,z+.547,3.169,.032,.039,gold,false,11)
		if j==3:break
		small=true
		for i in 6:
			var u=x+(i-2.5)*.469
			var color=goods[(variant+i+j)%goods.size()]
			match (j+variant)%3:
				0:
					box(u,y+.294,z+.304,.384,.443,.064,wood,false,5)
					box(u,y+.307,z+.345,.334,.381,.032,color)
					ball(u,y+.374,z+.364,.146,.141,.023,cream)
					for k in 3:box(u,y+.189+k*.048,z+.368,.281,.021,.013,teal)
				1:
					component("Urn",u,y+.039,z+.319,.636,.803,.636,color,9)
					cyl(u,y+.498,z+.319,.335,.04,gold,Vector3.ZERO,11)
				2:
					box(u,y+.244,z+.294,.404,.411,.439,color)
					box(u,y+.436,z+.306,.418,.056,.452,cream)
					box(u,y+.25,z+.521,.068,.431,.028,gold)
		small=false
