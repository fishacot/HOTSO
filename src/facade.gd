extends "res://src/interiors.gd"
# Local X follows the frontage. +Z points from the display windows to the curb.
func disc(x,y,z,diameter,depth,c,kind=0):
	cyl(x,y,z,diameter,depth,c,Vector3(PI/2,0,0),kind)

func bracket(x,y,z,length,color):
	box(x,y,z+length*.5,.075,.09,length,color)
	beam(Vector3(x,y-.42,z),Vector3(x,y,z+length*.71),.061,color)

func compressor(x,y,z):
	box(x,y,z,1.19,.62,.63,"bcb9a9")
	box(x,y,z+.32,1.07,.5,.034,ink)
	for i in 7:box(x,y-.214+i*.071,z+.35,1.014,.037,.046,stone)
	for s in [-1,1]:bracket(x+s*.418,y-.32,z-.274,.61,steel)

func porch(id,a,h,d,rise,trim):
	# Overlapping eaves, ridge capping, returns and support brackets.
	box(0,h+rise+.088,-d*.5,.31,.177,d+1.17,trim)
	for s in [-1,1]:
		beam(Vector3(0,h+rise-.24,.21),Vector3(s*(a+.1),h-.253,.21),.108,trim)
		box(s*(a+.528),h-.188,-d*.5,.158,.11,d+.994,ink)
		for j in 10:
			box(s*(a+.252),h-.274,.18-j*.93,.6,.123,.108,chalk)
		for y in [.74,2.42]:
			box(s*1.48,y,1.69,.304,.093,.316,cream)
			box(s*1.48,y+.083,1.69,.237,.083,.231,trim)
		beam(Vector3(s*1.48,2.11,1.69),Vector3(s*.936,2.617,1.69),.106,chalk)
		box(s*1.48,2.627,1.09,.159,.139,1.91,cream)
		box(s*(a+.29),h-.397,-.398,.225,.21,.22,steel)
		beam(Vector3(s*(a+.24),.31,-.391),Vector3(s*(a+.52),.13,-.391),.136,steel)
		if id in [8,10,11]:
			box(s*1.49,.887,.916,.132,.081,1.47,chalk)
			for n in 5:box(s*1.49,.45,.36+n*.253,.057,.82,.071,cream)
		if id in [5,9,10]:
			var x=s*(a+.92)*.5
			box(x,.713,.393,1.877,.278,.364,wood,false,5)
			box(x,.842,.394,1.935,.079,.414,cream)
			for j in 9:
				ball(x-.79+j*.198,.924,.402,.306,.274,.291,green if j%2 else leaf,2)
				ball(x-.79+j*.198,1.047+.051*sin(j*2),.483,.145,.124,.16,[chalk,gold,"cf5270"][j%3],2)
	# Roof vent and TV aerial.
	if id%2:
		var y=h+rise-.46
		cyl(-1.67,y+.64,-d*.67,.044,2.14,ink)
		beam(Vector3(-2.53,y+1.499,-d*.67),Vector3(-.81,y+1.499,-d*.67),.041,steel)
		for j in 5:box(-2.361+j*.34,y+1.522,-d*.67,.036,.036,.94-j*.103,steel)
	else:
		box(0,h+rise*.551,.221,.114,rise*.87,.161,cream)
		for s in [-1,1]:beam(Vector3(0,h+.14,.202),Vector3(s*1.76,h+rise*.55,.202),.098,cream)
	if id==7:return
	box(0,2.591,1.689,3.49,.155,.187,chalk)
	for j in 11:box(-1.72+j*.344,2.942,.924,.049,.046,2.34,trim,false,0,Vector3(.16,0,0))

func upper_details(kind,a,h,trim):
	for i in 5:
		var x=(i-2)*a*.476
		box(x,5.573,.173,.225,2.704,.235,cream if kind=="office" else "884b39")
		box(x,6.721,.277,.442,.187,.244,chalk)
		box(x,6.543,.281,.322,.149,.219,stone)
	for s in [-1,1]:
		box(s*(a-.192),5.353,.228,.282,2.426,.267,trim)
		box(s*(a-.192),4.36,.243,.441,.205,.396,cream)
	box(0,h+.485,.106,a*2+.34,.411,.412,trim)
	box(0,h+.699,.121,a*2+.529,.1,.527,chalk)
	if kind=="market":
		compressor(-.715*a,4.76,.445)
		compressor(.238*a,4.76,.445)
		box(0,h+.918,.3,3.36,.81,.316,"954735",false,3)
		box(0,h+1.359,.33,3.607,.16,.412,cream)
		signboard(0,h+.978,.478,"EST.  1986",.294)
	else:
		var y=h+.717
		box(0,y-.145,0.,2.76,1.779,.62,trim)
		box(0,y+.757,0.,2.99,.128,.841,cream)
		disc(0,y,.412,1.5,.29,ink)
		disc(0,y,.58,1.286,.074,chalk,7)
		for j in 12:
			var v=TAU*j/12.
			box(.54*sin(v),y+.54*cos(v),.639,.041,.097,.035,ink,false,0,Vector3(0,0,-v))
		beam(Vector3(0,y,.664),Vector3(.351,y+.214,.664),.055,ink)
		beam(Vector3(0,y,.664),Vector3(-.231,y+.145,.664),.068,ink)

func diner_front(a,h):
	# Sunrise crown and a chrome canopy.
	for i in 3:
		for s in [-1,1]:box(s*4.,3.177+i*.27,.311,2.83,.079,.159,red if i%2 else chalk,false,7)
	disc(0,h+.193,.242,2.41,.38,red)
	disc(0,h+.193,.45,2.168,.058,cream,7)
	disc(0,h+.193,.492,1.876,.045,"f69b26",7)
	for i in 11:
		var v=PI*(i+.5)/11.
		beam(Vector3(cos(v)*1.196,h+.193+sin(v)*1.196,.259),Vector3(cos(v)*1.55,h+.193+sin(v)*1.55,.259),.122,gold)
	for j in 3:
		box(0,h+.24+j*.134,.523,1.805-j*.134,.049,.04,red)
	box(0,2.836,.88,2*a+.42,.229,1.899,red)
	for j in 3:box(0,2.756+.075*j,1.853,2*a+.46,.041,.091,chalk if j!=1 else ink,false,7)
	for s in [-1,1]:
		bracket(s*(a-.462),2.68,.169,1.614,ink)
		for j in 3:
			disc(s*(1.25+j*1.366),2.826,1.913,.061,.036,gold,4)
			box(s*3.04,.106+j*.151,.307,4.12,.068,.046,red if j!=1 else cream)

func blade(x,y,title,c):
	bracket(x,y+.64,.184,1.66,ink)
	for u in [.62,1.564]:box(x,y+.417,u,.042,.456,.045,ink)
	box(x,y,1.101,.181,.855,1.558,ink)
	for s in [-1,1]:
		box(x+.097*s,y,1.101,.043,.755,1.462,c,false,7)
		signboard(x+.129*s,y,1.101,title,.213,ink if c==gold else chalk,s*PI/2)

func frontage(kind,a,h,trim):
	if kind=="diner":diner_front(a,h)
	if kind=="market" or kind=="office":upper_details(kind,a,h,trim)
	if kind=="market":
		blade(-a+.326,3.37,"GROCERY",gold)
		for s in [-1,1]:
			for i in 2:
				var x=(a-.48-i*.79)*s
				box(x,.344,.564,.761,.664,.664,wood,false,5)
				box(x,.587,.586,.798,.254,.747,"75442b")
				for j in 3:box(x,.495+j*.099,.988,.797,.066,.066,"cb9555")
				for j in 9:
					ball(x-.244+j%3*.245,.731+.047*sin(j),.364+.22*(j/3),.25,.218,.239,[red,"91ac34",gold][(i+int(s)+1)%3])
	elif kind=="office":
		blade(a-.456,3.46,"INFO",trim)
	elif kind=="radio":
		blade(-a+.453,3.482,"LIVE",red)
		for s in [-1,1]:
			for j in 6:
				box(s*(3.475+j*.279),3.48,.346,.133,.398+.482*absf(sin(j*1.2)),.15,gold if j<4 else red,false,7)
		origin=base.translated_local(Vector3(-a,0,-4))*Transform3D(Basis(Vector3.UP,-PI/2),Vector3.ZERO)
		box(0,3.237,.289,6.634,.997,.277,trim)
		signboard(0,3.235,.441,"96.4   •   BELLWICK",.417)
		origin=base
	elif kind=="wash":
		for s in [-1,1]:
			for i in 3:
				var x=s*(a-.99-.45*i)
				var y=3.614+.133*sin(5*i)
				disc(x,y,.295,.622-i*.113,.154,trim)
				disc(x,y,.386,.496-i*.111,.055,"7ae4e2",7)
			box(s*4.08,.308,.195,2.121,.08,.124,teal)
		box(0,h+.54,-.24,5.944,.759,.697,trim)
		signboard(0,h+.548,.124,"SELF SERVICE   /   24 HR",.247)
	else:
		if kind in ["garage","freight","depot"]:
			box(0,h+.377,-.481,a*2-.68,.472,.807,trim)
			for s in [-1,1]:
				bracket(s*(a*.48),2.765,.26,1.38,steel)
				for j in 3:box(s*(a-.256),1.116+j*.371,.258,.32,.17,.077,gold,false,0,Vector3(0,0,-.42))
			box(0,2.849,.936,a*2-.364,.127,1.894,steel,false,0,Vector3(.129,0,0))
			box(0,2.732,1.867,a*2-.224,.188,.093,trim)
			for i in 6:box((i-2.5)*a*.316,h-.824,.288,.071,.64,.124,cream)
			for j in 17:
				box(-a*.563-1.796+j*.218,1.42,.225,.036,1.847,.067,ink)
			compressor(-a+.997,3.847,.49)
			var stack_height=3.04 if kind=="freight" else 1.707
			cyl(a*.706,h+stack_height*.5,-1.41,.722,stack_height,steel)
			cyl(a*.706,h+stack_height,-1.41,.886,.207,trim)
			for i in 2:
				cyl(a*.706,h+stack_height-.379-.343*i,-1.41,.757,.188,cream)
			signboard(a*.528,1.157,.399,"BAY  0"+str(1 if kind=="garage" else (2 if kind=="freight" else 3)),.326,cream)
			box(a*.528,1.148,.322,2.441,.685,.128,ink)
	if kind not in ["diner","garage","freight","depot"]:
		for s in [-1,1]:
			box(s*1.051,3.935,.61,.061,.071,.936,steel)
			box(s*1.051,3.91,1.023,.417,.148,.227,ink)
			box(s*1.051,3.824,1.016,.343,.042,.17,cream,false,7)
	lantern(0,3.329,1.61,4.32,1.46)

func business_portal(id,a,trim):
	# Added construction is dress geometry only; the existing opening, hinge,
	# floor and collision remain authoritative. Local +Z faces the street.
	match id:
		2:
			# Reef Works: painted structural reveal around the tailor's recessed door.
			for s in [-1,1]:
				box(s*1.168,1.132,.246,.153,2.251,.244,"535763",false,11)
				box(s*1.113,1.132,.356,.034,2.242,.044,trim,false,11)
				box(s*1.168,.156,.282,.198,.273,.223,"77736c",false,1)
			box(0,2.332,.263,2.49,.181,.284,"55535a",false,11)
			box(0,2.36,.415,2.46,.036,.044,"cfb89d",false,5)
			box(0,.013,.486,1.584,.017,.453,"77726a",false,1)
			box(0,.023,.685,1.552,.009,.024,"64676b",false,11)
			# A service line leaves the cabinet on Reef's side return and
			# terminates at the higher junction, with clips on the masonry face.
			var prior=origin
			origin=base*Transform3D(Basis(Vector3.UP,PI/2),Vector3(a,0,-1.83))
			box(-.223,1.077,.2,.354,.478,.129,"58635f",false,11)
			box(-.223,1.077,.267,.313,.419,.035,"808980",false,11)
			box(-.223,1.118,.289,.102,.017,.012,"393d3c",false,11)
			box(-.223,2.647,.2,.168,.186,.131,"767d75",false,11)
			beam(Vector3(-.223,1.316,.211),Vector3(-.223,2.551,.211),.039,steel)
			beam(Vector3(-.297,2.647,.211),Vector3(-.674,2.647,.211),.036,steel)
			box(-.678,2.647,.178,.068,.067,.109,"656c67",false,11)
			for y in [1.506,1.992,2.414]:
				box(-.223,y,.177,.121,.036,.084,"656c67",false,11)
			origin=prior
		4:
			# Pier Cargo: load-bearing shutter guides and a capped head rail.
			# This is the existing non-enterable roll-up, not a new interaction.
			var mid=(a+.92)*.5
			var span=a-1.8
			for s in [-1,1]:
				var x=mid+s*span*.5
				box(x,1.186,.272,.174,2.365,.203,"526065",false,11)
				box(x-s*.069,1.201,.38,.044,2.296,.044,"333d43",false,11)
				for y in [.317,1.169,2.059]:
					box(x,y,.389,.066,.05,.032,"bcb9a9",false,11)
			box(mid,2.399,.243,span+.242,.221,.239,"526065",false,11)
			box(mid,2.333,.379,span+.146,.042,.036,"333d43",false,11)
			box(mid,.011,.745,span+.103,.018,1.013,"988a76",false,1)
			for s in [-1,1]:
				box(mid+s*span*.31,.022,.74,.024,.007,.99,"69635b",false,1)
			# The isolator belongs beside the guide, not in the pedestrian doorway.
			box(mid-span*.5+.241,1.095,.358,.191,.273,.102,"767970",false,11)
			box(mid-span*.5+.241,1.118,.422,.073,.072,.024,"bd9860",false,11)
			box(mid-span*.5+.241,1.702,.315,.038,.936,.049,"637077",false,11)
		12:
			# Portico: a dressed limestone reveal and a calm, flush brass sill.
			# Stay below the arcade and out of the existing timber soffit.
			for s in [-1,1]:
				box(s*1.206,1.165,.298,.223,2.312,.264,"c4b49a",false,1)
				box(s*1.127,1.165,.443,.041,2.252,.044,"9b8f7b",false,1)
				box(s*1.209,.129,.338,.249,.238,.279,"a7987d",false,1)
				box(s*1.209,2.157,.333,.24,.055,.279,"a89981",false,1)
				var x=s*(a+.92)*.5
				box(x,.245,.265,a-1.433,.205,.074,"c1af91",false,1)
				box(x,.344,.310,a-1.427,.032,.061,"e2cdb0",false,1)
				for j in [-1,0,1]:
					box(x+j*.944,.246,.306,.017,.201,.014,"938876",false,1)
			box(0,2.356,.308,2.639,.136,.276,"cbbba0",false,1)
			box(0,2.409,.463,2.659,.044,.058,"e3d1b5",false,1)
			box(0,.01,.545,1.716,.019,.625,"bcad94",false,1)
			box(0,.022,.783,1.7,.008,.032,"96804f",false,11)
