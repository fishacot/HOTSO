extends "res://src/rooms.gd"

func room(kind,w,d,c,id):
	if id in [8,14,15]:
		suite(w,d,c,id)
		return
	super.room(kind,w,d,c,id)
	origin=base
	match id:
		0:
			cafe_service(w,d,false)
		5:
			# Family photographs, hooks, school bag and shoe rack.
			for i in 3:
				var x=-1.641+i*.424
				box(x,1.684,-d+.233,.383,.496,.071,wood)
				box(x,1.685,-d+.278,.322,.422,.041,cream)
				box(x,1.689,-d+.304,.262,.351,.017,[blue,teal,red][i])
				ball(x,1.751,-d+.317,.132,.14,.028,gold)
				ball(x,1.587,-d+.324,.218,.126,.032,cream)
			box(-1.751,.259,-.56,1.281,.477,.474,wood,true,5)
			for i in 4:ball(-2.165+.226*i,.57,-.579,.211,.147,.309,red if i<2 else blue,10)
		6:
			# A compact sleeping nook with a partial slatted screen.
			for i in 9:box(2.994+.203*i,1.457,-4.313,.097,2.867,.119,wood,false,5)
			box(3.809,2.901,-4.313,1.857,.14,.161,teal)
			collide(origin.translated_local(Vector3(3.809,1.45,-4.313)),Vector3(1.834,2.888,.123))
			desk(-1.925,-1.81)
		7:
			breakfast(-2.046,-2.435,c)
		10:
			# A luminous model of the tower in the lobby.
			component("Bullnose",-4.532,.536,-4.87,1.755,1.039,1.612,ink,11)
			collide(origin.translated_local(Vector3(-4.532,.519,-4.87)),Vector3(1.749,1.027,1.591))
			for j in 12:
				var w0=.925-j*.043
				box(-4.532,1.109+.103*j,-4.87,w0,.111,w0,teal,false,13)
				box(-4.532,1.149+.103*j,-4.87,w0+.044,.026,w0+.044,cream,false,7)
			cyl(-4.532,2.468,-4.87,.047,.358,gold)
			signboard(-4.532,.711,-4.043,"AZURE  /  01",.151)
			for j in 9:box(-3.841,1.612,-8.106-.452*j,.036,2.912,.137,wood,false,5)
			for s in [-1,1]:
				box(1.79,2.976,-8.52+s*1.121,4.233,.08,.062,gold,false,4)
		11:
			cafe_service(w,d,true)
			for j in 12:box(-1.841+j*.472,1.329,-d+.261,.226,2.57,.085,wood,false,5)
			signboard(-3.961,2.551,-d+.331,"PEARL",.386,cream)
		13:
			# Fitting booth beside the stock shelves.
			box(-4.973,1.29,-6.257,1.822,2.51,.083,wood,true,5)
			box(-4.064,1.29,-5.373,.108,2.51,1.817,ink,true)
			box(-4.961,2.545,-4.503,1.93,.081,.109,gold)
			for i in 8:
				cyl(-5.811+i*.106,1.341,-4.52+.044*sin(i*2),.136,2.332,c,Vector3.ZERO,10)
			box(-4.888,1.356,-6.162,.856,1.926,.079,steel,false,13)
			signboard(-4.994,2.781,-4.517,"FITTING",.157)
			for s in [-1,1]:box(s*1.3,.047,-3.812,.051,.013,6.441,gold,false,11)
		3:
			for i in 6:
				box(-.49,.663+i*.123,-3.531,.875,.072,.154,steel,false,11)
			for s in [-1,1]:
				cyl(-.49+s*.462,.588,-3.995,.374,.133,steel,Vector3(0,0,PI/2),11)
				beam(Vector3(-.49+s*.38,1.144,-3.781),Vector3(-.49+s*.672,.713,-3.943),.067,red)
			box(-.49,1.203,-4,.576,.174,.482,blue,false,16)
		4,9:
			# Dispatch board and hanging bay signs.
			for s in [-1,1]:
				var x=s*3.719
				box(x,2.431,-3.,1.713,.452,.096,ink)
				signboard(x,2.43,-2.936,("SORT" if s<0 else "PICKUP") if id==4 else ("BULK" if s<0 else "ORDERS"),.184,gold)
				for k in [-1,1]:cyl(x+k*.52,2.938,-3.,.033,.589,steel)

func cafe_service(w: float,d: float,pearl: bool):
	# Same counter and walls; dress only their faces/footprints. No new collision.
	var trim_width := w*.59
	var counter_x := 1.53
	var z := -d*.58
	var front := z+.473
	var old_small = small
	small=true
	var fascia := "4d6664" if pearl else "815344"
	var facing := "3a5857" if pearl else "98725b"
	var edge := "a39272" if pearl else "665b4d"
	var plane := "d9d2be" if pearl else "c8bb9f"
	# The counter reads as a dark toe recess, joined cabinet panels, and one work plane.
	box(counter_x,.309,front,trim_width-.08,.265,.048,fascia,false,9)
	box(counter_x,.563,front,trim_width-.08,.207,.048,fascia,false,9)
	for i in 5:
		var x := counter_x+(i-2)*trim_width*.199
		box(x,.564,front+.027,trim_width*.199-.052,.178,.027,facing,false,9)
		box(x,.307,front+.027,trim_width*.199-.052,.213,.027,facing,false,9)
	box(counter_x,.085,front-.023,trim_width+.022,.065,.066,"463f38",false,9)
	box(counter_x,.927,front+.029,trim_width+.13,.033,.045,edge,false,11)
	box(counter_x,1.019,z-.011,trim_width+.09,.019,.941,plane,false,1)
	# Behind the bar, a reachable shallow work ledge and sockets beneath the menu.
	var rear := -d
	box(.52,1.243,rear+.196,3.168,.219,.052,plane,false,1)
	box(.52,1.112,rear+.245,3.192,.059,.148,fascia,false,9)
	box(.52,1.151,rear+.268,3.236,.031,.181,plane,false,1)
	for x in [-.58,1.61]:
		box(x,1.246,rear+.235,.144,.084,.026,"aaa495",false,11)
		for u in [-1,1]:
			box(x+u*.026,1.246,rear+.251,.01,.028,.008,"3e4540",false,11)
	# Lined inner window returns ground the existing daylight openings.
	var span := (w*.5-.94)*.84
	for side in [-1,1]:
		var center: float = (w*.5+.92)*.5*side
		for edge_side in [-1,1]:
			box(center+edge_side*(span*.5-.009),1.458,-.167,.055,1.90,.064,edge,false,11)
		box(center,2.393,-.17,span,.055,.064,edge,false,11)
		box(center,.486,-.178,span+.107,.062,.121,plane,false,1)
	if pearl:
		# Small commercial espresso group on the clear section of the counter.
		var x := 3.61
		box(x,1.059,z-.084,.83,.067,.511,"303b3b",false,11)
		box(x,1.287,z-.215,.82,.406,.361,"7f837c",false,11)
		box(x,1.354,z-.021,.817,.13,.049,fascia,false,9)
		box(x,1.112,z+.107,.811,.027,.219,"565c54",false,11)
		for i in 8:
			box(x+(i-3.5)*.09,1.128,z+.124,.031,.011,.163,"999b8e",false,11)
		for u in [-1,1]:
			cyl(x+u*.2,1.269,z+.036,.09,.084,"575c53",Vector3.ZERO,11)
			box(x+u*.2,1.255,z+.107,.028,.025,.141,"49443f",false,9)
			cyl(x+u*.2,1.172,z+.111,.09,.077,plane)
		box(x,1.515,z-.185,.749,.035,.31,"4e5752",false,11)
		for i in 3:
			cyl(x+(i-1)*.168,1.583,z-.168,.113,.101,plane)
	else:
		# Simpler lime-soda prep: one inset laminate board, enamel tray and bottle.
		var x := 3.34
		box(x,1.044,z+.027,.65,.026,.462,"667265",false,10)
		box(x-.081,1.066,z+.034,.411,.017,.29,"bdb7a2",false,1)
		for u in [-1,1]:
			box(x-.081+u*.198,1.083,z+.034,.02,.024,.284,"8c8d82",false,11)
		cyl(x+.222,1.178,z-.067,.114,.248,"657953")
		cyl(x+.222,1.321,z-.067,.058,.057,"b29d74",Vector3.ZERO,11)
	small=old_small

func breakfast(x,z,c):
	cyl(x,.816,z,1.389,.107,wood,Vector3.ZERO,5)
	cyl(x,.435,z,.161,.81,steel)
	cyl(x,.089,z,.726,.099,ink)
	collide(origin.translated_local(Vector3(x,.441,z)),Vector3(1.24,.879,1.24))
	for s in [-1,1]:
		cyl(x,.904,z+.447*s,.323,.027,chalk)
		cyl(x+.24,.967,z+.282*s,.127,.184,c)
		cyl(x,.488,z+s*.949,.545,.117,c,Vector3.ZERO,10)
		cyl(x,.25,z+s*.949,.13,.48,steel)
		box(x,.788,z+1.17*s,.52,.69,.098,c,true,10)
	pot(x-.162,.881,z,.35)

func bath(a,d,c):
	# Accessible 2.6 m deep washroom at the back left, with an open doorway.
	var x=-a+1.855
	var z=-d+2.962
	var wall="a4b8b2"
	box(x,1.604,z-.01,3.349,3.187,.142,wall,true,9)
	box(x+1.635,1.596,z-.397,.133,3.19,.924,wall,true,9)
	box(x+1.635,1.596,z-2.511,.133,3.19,.755,wall,true,9)
	box(x+1.635,2.834,z-1.471,.139,.753,1.401,wall,true,9)
	box(x,.033,z-1.383,3.241,.021,2.765,"9db6ac",false,1)
	for j in 5:box(x,.046,z-.33-j*.532,3.201,.004,.019,cream)
	for i in 6:box(x-1.359+i*.518,.047,z-1.434,.019,.004,2.663,cream)
	# Shower at left, vanity at right.
	box(x-.981,.094,z-2.13,1.164,.109,1.197,chalk)
	glazing(Vector3(x-.373,1.199,z-2.131),Vector3(.041,2.267,1.255),Vector3.ZERO)
	collide(origin.translated_local(Vector3(x-.373,1.199,z-2.131)),Vector3(.064,2.267,1.255))
	box(x-.373,1.192,z-1.508,.052,2.315,.063,steel)
	cyl(x-.922,1.36,z-2.611,.046,1.871,steel)
	box(x-.922,2.291,z-2.372,.052,.052,.532,steel)
	cyl(x-.922,2.254,z-2.074,.337,.068,steel)
	box(x+.671,.47,z-2.463,1.299,.878,.606,wood,true,5)
	component("Bullnose",x+.671,.969,z-2.429,1.421,.143,.73,chalk)
	ball(x+.671,1.041,z-2.398,.794,.127,.497,pane,13)
	cyl(x+.671,1.215,z-2.638,.047,.326,steel)
	box(x+.671,1.376,z-2.541,.053,.053,.233,steel)
	box(x+.671,1.977,z-2.731,1.243,1.107,.063,ink)
	box(x+.671,1.977,z-2.689,1.151,1.035,.035,"76a7ad",false,13)
	box(x+.671,2.556,z-2.636,1.22,.046,.089,cream,false,4)
	box(x-1.221,.498,z-.461,.306,.964,.707,chalk,true)
	ball(x-.804,.373,z-.461,.782,.482,.576,chalk)
	ball(x-.766,.598,z-.461,.703,.097,.54,chalk)
	box(x+.189,1.397,z-.205,.897,.064,.069,steel)
	box(x+.194,1.154,z-.238,.633,.574,.056,c,false,10)
	bulb(x,2.697,z-1.561,3.274,1.55)
	lights[-1].light_color=Color("f6eddf")

func suite(w,d,c,id):
	var a=w*.5
	var rear=-d+.24
	var linen={8:"bf866d",14:"678982",15:"596377"}[id]
	var finish=wood if id!=15 else "55464b"
	var stonework="e3d9c5" if id!=15 else "babdc2"
	var accent=teal if id==8 else ("b57a39" if id==14 else "253545")
	var material=5 if id!=15 else 1
	box(0,.006,-d*.5,w-.32,.031,d-.327,"ac7858" if id!=15 else "c3bbb4",false,material)
	for s in [-1,1]:
		box(s*(a-.22),1.576,-d*.5,.106,3.122,d-.343,stonework,false,9)
		box(s*(a-.293),.097,-d*.5,.113,.176,d-.33,finish,false,5)
		box(s*(a-.43),3.063,-d*.5,.486,.183,d-.319,accent)
		box(s*(a-.658),2.962,-d*.5,.035,.041,d-.328,cream,false,4)
		box(s*(a-.993),3.102,-d*.5,.168,.129,d-.27,finish,false,5)
	box(0,3.074,rear+.148,w-.438,.172,.294,accent)
	for j in 5:
		box(0,3.146,-.974-j*(d-1.836)*.25,w-.488,.064,.131,finish,false,5)
	bath(a,d,c)
	# Living zone faces the central aisle. Each dwelling has its own textile set.
	var lounge=-d*.359
	var center=-a+2.477
	component("Bullnose",center,.047,lounge,3.822,.044,3.65,linen,10)
	for j in 9:
		box(center+.175,.073,lounge-1.432+j*.361,3.33,.008,.031,cream,false,10)
	origin=base*Transform3D(Basis(Vector3.UP,PI/2),Vector3(-a+1.009,0,lounge))
	couch(0,.028,accent)
	framed(0,1.978,-.636,blue if id==14 else teal)
	origin=base
	component("Bullnose",center+.1,.416,lounge,.951,.122,1.846,finish,5)
	collide(origin.translated_local(Vector3(center+.1,.216,lounge)),Vector3(.916,.432,1.787))
	for s in [-1,1]:
		box(center+.11,.231,lounge+s*.676,.754,.346,.063,ink)
	for j in 3:box(center+.117,.501+j*.049,lounge-.454,.532,.048,.364,[c,cream,ink][j],false,10,Vector3(0,.175*j,0))
	pot(center+.047,.482,lounge+.36,.496)
	var tv=-d+3.065
	box(center-.549,1.757,tv,2.418,1.326,.104,ink)
	box(center-.549,1.757,tv+.065,2.303,1.197,.039,"284558",false,13)
	box(center-.548,1.028,tv+.094,1.693,.083,.114,steel)
	if id!=8:
		box(center-.543,.444,tv+.281,2.672,.846,.482,finish,true,5)
		for j in 4:box(center-1.545+j*.667,.473,tv+.541,.623,.684,.076,accent)
		pot(center-.548,.877,tv+.288,.501)
		pot(-a+.841,.034,-1.007,1.312,linen)
	# Sleek kitchen along the back wall.
	var kx=-.583
	box(kx,.501,rear+.41,3.337,.954,.745,finish,true,5)
	component("Bullnose",kx,.998,rear+.461,3.469,.139,.906,stonework,1)
	for j in 4:
		var x=kx-1.242+j*.826
		box(x,.501,rear+.794,.794,.76,.046,linen)
		box(x,.736,rear+.833,.334,.039,.039,gold,false,11)
		box(x,2.269,rear+.263,.814,.917,.633,finish,false,5)
		box(x,2.269,rear+.594,.789,.886,.043,stonework)
		box(x,1.96,rear+.641,.236,.037,.037,steel)
		box(x,1.776,rear+.457,.743,.025,.09,cream,false,4)
	box(kx+.611,1.076,rear+.417,.831,.032,.513,steel)
	box(kx+.611,1.095,rear+.421,.736,.017,.41,pane)
	cyl(kx+.611,1.239,rear+.126,.048,.314,steel)
	box(kx+.611,1.395,rear+.28,.05,.05,.348,steel)
	for s in [-1,1]:
		cyl(kx-.833+s*.279,1.091,rear+.449,.433,.039,ink)
		cyl(kx-.833+s*.279,1.114,rear+.449,.31,.012,steel)
	if id==14:
		breakfast(3.71,-2.487,linen)
	elif id==15:
		desk(3.65,-2.024)
	else:
		breakfast(3.847,-2.066,accent)
	# Sliding privacy partition with a clear opening on its west end.
	var bx=a-2.127
	var foot=rear+3.817
	box(1.384,1.604,rear+1.149,.16,3.183,2.411,stonework,true,9)
	for j in 8:box(1.264,1.548,rear+.185+j*.288,.092,3.046,.082,finish,false,5)
	box(bx+.186,.476,foot,a-2.494,.905,.148,accent,true)
	for j in 13:
		var px=2.529+j*(a-2.943)/12
		box(px,2.014,foot,.111,2.211,.146,finish,false,5)
	box(bx+.186,2.989,foot,a-2.494,.147,.206,accent)
	box(bx,.301,rear+1.596,2.261,.542,2.822,finish,true,5)
	component("Bullnose",bx,.599,rear+1.596,2.177,.269,2.746,chalk,10)
	component("Bullnose",bx,.728,rear+2.038,2.23,.183,1.958,linen,10)
	box(bx,.831,rear+2.47,2.19,.033,.481,accent,false,10)
	for s in [-1,1]:
		ball(bx+.514*s,.796,rear+.622,.956,.267,.609,chalk,10)
		box(bx+1.409*s,.351,rear+.614,.516,.669,.629,finish,true,5)
		place(SCONCE,bx+1.41*s,1.57,rear+.115)
	box(bx,1.011,rear+.069,2.272,1.386,.214,accent,false,10)
	for i in 9:box(bx-1.041+i*.26,1.143,rear+.185,.022,1.093,.02,cream)
	framed(bx,2.322,rear+.02,red if id==8 else blue)
	var fixtures := [
		[center,lounge,"ffe3c4",1.86], # lounge pool
		[bx,rear+2.4,"ffd9b0",1.38], # quieter bedroom
		[3.77,-2.063,"ffe7cf",1.96], # breakfast desk
		[-.39,rear+1.67,"fff0d9",2.21] # kitchen task plane
	]
	for f in fixtures:
		cyl(f[0],2.965,f[1],.339,.096,accent)
		cyl(f[0],2.912,f[1],.287,.021,f[2],Vector3.ZERO,4)
		bulb(f[0],2.534,f[1],5.03,f[3])
		lights[-1].light_color=Color(f[2])
	if id==14:
		for j in 3:
			cyl(3.167+.536*j,2.811,-2.432,.021,.719,ink)
			ball(3.167+.536*j,2.393,-2.432,.319,.413,.319,"ffd587",4)
	if id==15:
		for j in 12:box(-a+.281,1.631,-1.189-j*.334,.038,2.821,.148,finish,false,5)
		for j in 3:
			box(-a+.348,2.328,-4.462-j*.494,.064,.689,.452,gold,false,11)
	origin=base
