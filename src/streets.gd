extends "res://src/blocks.gd"
var route=[Vector3(-16,0,-5.32),Vector3(16,0,-5.32),Vector3(26.36,0,-5.32),Vector3(26.36,0,19.8),Vector3(15.72,0,19.8),Vector3(-15.72,0,19.8),Vector3(-26.36,0,19.8),Vector3(-26.36,0,-5.32)]
func roads():
	module(0,0)
	box(0,-.22,1,92,.35,90,"799046",false,14)
	collide(Transform3D(Basis(),Vector3(0,-.515,1)),Vector3(92,1.,92))
	for s in [-1,1]:
		box(21*s,-.07,0,8,.091,66,"474e59",false,12)
		box(21*s,-.01,0,.117,.016,65,"dba852")
		for i in range(-7,8):
			box(21*s+.24,-.009,i*4,.09,.016,2.04,cream)
		for side in [-1,1]:
			for j in range(-15,16):
				if abs(j*2)<5 or abs(j*2-25)<4:continue
				box(21*s+side*5.69,-.045,j*2,3.39,.105,1.986,"b1aea6",false,1)
				box(21*s+side*4.11,.003,j*2,.23,.045,1.98,stone)
	for z in [0,25]:
		box(0,-.067,z,60,.108,8.01,"474e59",false,12)
		for s in [-1,1]:
			box(0,-.003,z+.126*s,.11+29,.015,.088,"f0bc50")
			for j in 8:box(s*15.37,-.002,z-3.15+j*.9,1.453,.016,.49,cream)
			for j in range(-14,15):
				if abs(j*2)>16 and abs(j*2)<26:continue
				box(j*2,-.046,z+s*5.65,1.989,.116,3.3,"b3afa6",false,1)
				box(j*2,.003,z+s*4.098,1.988,.054,.21,stone)
			for i in [-1,1]:
				box(s*21,.0,z+i*4.87,7.6,.016,.181,cream)
				for j in 8:box(s*21-3.15+j*.9,-.002,z+i*6.28,.46,.016,1.72,cream)
	box(0,-.075,-21.48,54,.094,10.27,"706d6a",false,12)
	box(31,-.066,7,6,.084,30,"83817c",false,12)
	for j in 12:box(-15+j*2.76,-.016,-18.65,.122,.014,4.16,chalk)
	box(-7,-.027,12.49,2.35,.06,10.8,"cfae7a")
	box(-7,-.027,12.49,17.94,.064,2.19,"cfae7a")

# Exterior-only pool at a few existing street lamp heads. The main day/night
# registry and distance fades are the same as for the lamps replaced.
func street_pool(at: Vector3,aim: Vector3,reach: float,power: float,temperature: String,width: float):
	var l=SpotLight3D.new()
	l.transform=origin.translated_local(at)
	l.transform.basis=Basis.looking_at((origin.basis*aim).normalized(),Vector3.UP)
	l.light_color=Color(temperature)
	l.light_energy=0.
	l.spot_range=reach
	l.spot_angle=width
	l.spot_attenuation=1.15
	l.spot_angle_attenuation=.91
	l.distance_fade_enabled=true
	l.distance_fade_begin=25.
	l.distance_fade_length=9.
	add_child(l)
	after_dark.append([l,power])

func pole(x,z):
	lantern(x,5.32,z+1.79,8.13,3.66)
	cyl(x,4.05,z,.23,8.1,"784f36")
	collide(origin.translated_local(Vector3(x,1,z)),Vector3(.25,2,.25))
	for j in 2:
		box(x,7.13+j*.67,z,.16,.16,2.43,wood)
		for s in [-1,1]:cyl(x,7.26+j*.67,z+s*.96,.147,.291,ink)
	cyl(x-.32,6.61,z,.51,1.,steel)
	cyl(x-.32,7.06,z,.573,.092,stone)
	beam(Vector3(x,5,z),Vector3(x,5.69,z+1.67),.081,steel)
	box(x,5.67,z+1.86,.44,.159,.88,ink)
	box(x,5.58,z+1.87,.37,.056,.71,chalk,false,4)

var chassis=-1
# Parked cars stay in the street batches. Moving vehicles use a separate
# pivot per wheel so that the tyre, rim, spokes and bolts rotate together.
func wheel_parts(side):
	for b in 6:
		var a=TAU*b/6.
		box(.16*side,.121*sin(a),.121*cos(a),.052,.038,.179,"c7c4aa",false,11,Vector3(-a,0,0))
	for b in 5:
		var a=TAU*b/5.
		box(.16*side,sin(a)*.134,cos(a)*.134,.044,.045,.045,dark)
	cyl(0,0,0,.738,.24,"1a1e25",Vector3(0,0,PI/2))
	cyl(side*.128,0,0,.467,.039,"23232b",Vector3(0,0,PI/2))
	cyl(side*.155,0,0,.145,.058,steel,Vector3(0,0,PI/2))

func car(x,z,yaw,c):
	module(x,z,yaw)
	shade(0,0,3.11,5.57,.015,.53)
	collide(origin.translated_local(Vector3(0,.72,0)),Vector3(1.94,1.38,4.36))
	# One shared shell per paint colour instance, with a sloping bonnet.
	if chassis<0:
		chassis=shapes.size()
		shell([[.25,.828,-2.,2.,.21],[.43,.95,-2.16,2.16,.16],[.79,.946,-2.16,2.16,.14],[.94,.862,-1.99,1.99,.14]],c)
		shell([[1.55,.799,-1.29,.72,.17],[1.625,.766,-1.26,.689,.2],[1.66,.675,-1.19,.61,.2]],c)
	else:
		for id in [chassis,chassis+1]:put(id,Vector3.ZERO,Vector3.ONE,c,Vector3.ZERO,16)
	box(0,.948,-.16,1.7,.036,2.81,ink)
	for j in [-1,1]:
		glazing(Vector3(0,1.245,-.241+1.196*j),Vector3(1.57,.825,.013),Vector3(-.688*j,0,0))
		glazing(Vector3(.817*j,1.245,-.251),Vector3(.018,.614,2.021),Vector3(0,0,.126*j))
		for row in [-.88,.022]:
			box(.429*j,1.029,row,.61,.268,.147,"443939",false,10,Vector3(-.16,0,0))
			box(.429*j,1.246,row-.041,.341,.216,.141,"ad734f",false,10)
		box(.809*j,1.556,-.264,.072,.082,1.986,c)
		box(.925*j,.552,-.051,.087,.08,1.83,ink)
		box(.936*j,.783,.03,.052,.026,3.77,cream)
		box(1.026*j,1.039,.695,.19,.097,.044,pane)
		for i in [-1,1]:
			for b in 7:
				var t=PI*b/6.
				box(.949*j,.355+.405*sin(t),1.416*i+.405*cos(t),.099,.059,.202,ink,false,0,Vector3(t-PI/2,0,0))
			if !moving:
				origin=base.translated_local(Vector3(.912*j,.36,1.416*i))
				wheel_parts(j)
				origin=base
		box(.587*j,.736,2.174,.425,.164,.08,ink)
		for u in [.478,.68]:disc(u*j,.74,2.228,.158,.046,"ffdb98",4)
		box(.591*j,.749,-2.179,.469,.161,.082,"ad2d24",false,7)
		box(.583*j,.764,-2.225,.416,.044,.02,"ff6039",false,7)
	box(0,1.018,1.008,1.49,.136,.44,ink)
	disc(-.42,1.135,.724,.289,.044,ink)
	disc(-.42,1.135,.693,.21,.026,steel)
	box(0,.939,1.528,1.746,.086,.99,c,false,0,Vector3(.071,0,0))
	box(0,.944,-1.803,1.819,.138,.519,c)
	box(0,.784,2.185,.702,.151,.048,ink)
	for j in 3:box(0,.745+j*.046,2.215,.665,.013,.019,steel)
	box(0,.798,2.229,.098,.067,.018,stone)
	box(0,.872,-2.144,1.787,.061,.097,ink)
	if c in [teal,blue]:
		for side in [-1,1]:
			box(.708*side,1.7,-.24,.056,.092,1.974,ink)
			box(0,1.745,-.26+side*.678,1.554,.056,.081,steel)
	else:
		cyl(-.634,1.816,-1.039,.019,.37,ink)
		ball(-.634,2.01,-1.039,.044,.058,.044,ink)
	for s in [-1,1]:
		box(0,.45,s*2.15,1.95,.15,.18,ink)
		box(0,.637,s*2.17,.489,.178,.039,cream)
		box(0,.611,s*2.146,1.671,.333,.039,ink)
		for k in 5:box(-.147+k*.072,.64,s*2.194,.044,.088,.009,ink)
		box(s*.883,1.502,-.191,.033,.052,1.96,"526b74")
		box(s*.818,1.24,-1.153,.084,.65,.17,c,false,0,Vector3(0,0,.126*s))
		for j in [-1,1]:
			beam(Vector3(s*.721,.864,1.328*j-.231),Vector3(s*.721,1.035,1.251*j-.226),.028,ink)
		box(s*.957,.612,0,.039,.038,3.948,stone)
		box(s*.937,.599,-.364,.039,.547,.029,ink)
		box(s*.747,.857,-1.85,.086,.059,.743,c)
		for j in [-1,1]:
			box(s*.838,.736,j*2.19,.164,.163,.047,"e69c33")
		box(s*.824,1.24,-.3,.062,.66,.108,ink,false,0,Vector3(0,0,.126*s))
		box(s*1.014,1.042,.85,.226,.147,.298,c)
		for j in [-1,1]:
			box(s*.63,.735,j*2.151,.477,.191,.063,chalk if j>0 else red)
			beam(Vector3(s*.853,.924,-.241+j*1.46),Vector3(s*.781,1.58,-.241+j*.953),.105,c)
			box(s*.95,.829,j*.59-.32,.03,.056,.278,ink)
	module(0,0)

func bench(x,z,yaw,reserved_for_ash=false):
	module(x,z,yaw)
	shade(0,0,2.89,1.31,.037,.39)
	# Size the visual supports to the seated cast; Ash is shorter and has a reserved bench.
	var slat_y=.374 if reserved_for_ash else .403
	var rail_drop=.01 if reserved_for_ash else 0.
	var leg_h=slat_y+.035
	for s in [-1,1]:
		for j in 3:cyl(s*.84,slat_y+.051,-.23+j*.218,.038,.011,steel)
		box(s*.84,.0055+leg_h*.5,0,.114,leg_h,.64,ink)
		box(s*.84,.72,-.286,.104,.59,.085,ink)
	# Low slatted foot rail under the bench.
	for u in [-.84,.84]:beam(Vector3(u,.11,.24),Vector3(u,.066-rail_drop,.604),.059,ink)
	for u in [.49,.603]:box(0,.085-rail_drop,u,1.884,.052,.099,wood,false,5)
	for j in 3:
		box(0,slat_y,-.23+j*.218,2.19,.09,.197,wood)
		box(0,.681+.149*j,-.317,2.19,.122,.095,wood)
	collide(origin.translated_local(Vector3(0,.25,0)),Vector3(2.19,.52,.66))
	seats.append(origin.translated_local(Vector3(0,0,.093)))
	module(0,0)

func props():
	# The last building was the loft. Start utility runs in street space.
	module(0,0)
	var poles=[-28.,-14.,-4.96,6.09,14.,28.]
	for j in poles.size():
		var x=poles[j]
		pole(x,-4.43)
		if j==poles.size()-1:break
		var spacing=(poles[j+1]-x)/8.
		for k in [-1,0,1]:
			for i in 8:
				var h=7.99 if k else 6.15
				beam(Vector3(x+spacing*i,h-.73*sin(i*PI/8),-4.43+k*.96),Vector3(x+spacing*(i+1),h-.73*sin((i+1)*PI/8),-4.43+k*.96),.038,ink)
	for a in [[-23.8,13,0.,teal],[23.86,-13,0.,"e1d8c5"],[6,27.6,-PI/2,blue],[-10.87,-18.65,PI,blue],[-5.35,-18.65,0.,cream],[8.46,-18.65,PI,red],[13.98,-18.65,PI,teal]]:
		car(a[0],a[1],a[2],a[3])
	for p in [[-11.39,8.221,1.17],[-2,9,.9],[-14.51,16.098,1.],[-1.576,15.174,1.33],[.23,9,.75],[15.07,8,.63],[12,18.05,.7],[-32,-3,1.04],[-31,14,.68],[-21,36,1.4],[-3,34,1.11],[5.63,33,1.1],[19.72,35,1.2],[28,-20,1.],[29,23,1.2],[-26.82,-17,1.33],[32.42,32,1.2]]:
		palm(p[0],p[1],p[2])
		for i in 15:
			var a=i*2.4
			ball(p[0]+.77*cos(a),.185,p[1]+.67*sin(a),.67,.58,.667,green if i%2 else leaf,2)
			ball(p[0]+.92*cos(a),.447,p[1]+.71*sin(a),.146,.153,.16,chalk if i%3 else gold,2)

	bench(-9.58,10.5,0.)
	bench(-4.57,15.718,PI)
	bench(1.74,17.34,PI,true)
	bench(28.26,7.,-PI/2)
	for x in [-16.,-7.,6.7,16.]:
		box(x,.472,-6.41,.66,.95,.69,green,true)
		box(x,.99,-6.41,.72,.132,.74,ink)
		box(x,.68,-6.055,.26,.146,.03,cream)
		for s in [-1,1]:cyl(x+s*.314,.113,-6.596,.214,.094,ink,Vector3(0,0,PI/2))
	for x in [-16.7,16.7]:
		for z in [-4.47,4.47,20.51,29.47]:
			cyl(x,1.59,z,.089,3.18,steel)
			box(x,2.96,z,1.66,.38,.093,teal)
			signboard(x,2.96,z+.06,"LIME AV" if z<11 else "KEYS RD",.206)
			signboard(x,2.96,z-.06,"LIME AV" if z<11 else "KEYS RD",.206,chalk,PI)
	for j in 6:
		var x=-14+j*5.49
		box(x,.079,-16.49,1.74,.16,.26,stone)

func nav():
	# Shared vertices connect the pavement and crossing strips.
	var region=NavigationRegion3D.new()
	var mesh=NavigationMesh.new()
	var verts=PackedVector3Array()
	var xs=[-27.,-25.7,-16.3,-15.,15.,16.32,25.7,27.]
	var zs=[-5.97,-4.75,4.83,5.99,19.21,20.43,29.64,30.83]
	for z in zs:
		for x in xs:verts.append(Vector3(x,0,z))
	mesh.vertices=verts
	for j in 7:
		for i in 7:
			if j%2 and i%2:continue
			var a=j*8+i
			mesh.add_polygon(PackedInt32Array([a,a+1,a+9,a+8]))
	region.navigation_mesh=mesh
	add_child(region)

func streetscape():
	# Cast-iron hydrants and service covers
	for p in [[-9.2,-4.38],[5.1,-4.38],[-21.,29.42],[25.35,10],[13.81,4.43],[-25.51,-12]]:
		module(p[0],p[1])
		cyl(0,.36,0,.25,.72,red)
		for y in [.09,.61]:cyl(0,y,0,.331,.076,dark)
		ball(0,.679,0,.336,.282,.336,red)
		cyl(0,.81,0,.108,.11,red)
		cyl(0,.46,0,.17,.48,red,Vector3(0,0,PI/2))
		for s in [-1,1]:cyl(.245*s,.46,0,.21,.06,cream,Vector3(0,0,PI/2))
		collide(origin.translated_local(Vector3(0,.39,0)),Vector3(.39,.82,.33))
		cyl(0,-.007,1.29,.71,.018,ink)
		cyl(0,.004,1.29,.617,.014,steel)
		for j in 5:box(0,.013,1.12+j*.086,.44,.01,.035,ink)
	for p in [[-3.7,4.44],[10.52,4.44],[-7.61,20.56],[7.19,20.56],[-25.44,9.],[25.44,16.]]:
		module(p[0],p[1])
		if p[1]==4.44:
			street_pool(Vector3(0.,4.914,-1.69),Vector3(0.,-1.,-.52),8.6,4.65,"ffd09a",46.)
		else:
			lantern(0,4.914,-1.69,7.97,3.95,"ffcf91")
		cyl(0,2.4,0,.119,4.8,ink)
		cyl(0,.341,0,.232,.682,ink)
		beam(Vector3(0,4.58,0),Vector3(0,5.12,-1.48),.122,ink)
		box(0,5.111,-1.67,.477,.176,1.14,ink)
		box(0,5.016,-1.67,.381,.085,.947,chalk,false,4)
		collide(origin.translated_local(Vector3(0,1.2,0)),Vector3(.22,2.4,.22))
	for p in [[-3.011,-6.47,0.],[-14.76,-6.51,.0],[14.96,-6.4,0.],[-29.5,-5.93,PI/2],[11.88,7.3,PI]]:
		module(p[0],p[1],p[2])
		var c=[blue,red,teal].pick_random()
		box(0,.237,0,.66,.441,.489,ink,true)
		box(0,.849,0,.832,.898,.606,c,true)
		box(0,.79,.31,.715,.613,.046,ink)
		box(0,.782,.34,.571,.48,.027,chalk)
		box(0,.906,.361,.46,.104,.021,pane)
		for j in 4:box(0,.593+j*.055,.363,.461,.029,.023,steel)
		signboard(0,1.187,.325,"THE POST",.094)
		box(0,1.304,0,.903,.063,.678,c)
	for p in [[-14.56,-6.75,red,"LIME PIE"],[3.47,-6.77,teal,"FRESH DAILY"],[9.05,-6.77,blue,"STUDIO"]]:
		module(p[0],p[1])
		box(0,1.86,0,1.334,.546,.058,chalk)
		box(0,1.86,.046,1.25,.467,.05,p[2])
		signboard(0,1.86,.087,p[3],.164)
		for s in [-1,1]:box(s*.41,2.279,0,.021,.291,.02,ink)
	# Wires over Grove Road and road repairs
	module(0,0)
	for i in 3:
		var x=-24+16*i
		for j in 10:
			beam(Vector3(x+1.6*j,7.22-.84*sin(j*PI/10),29.21),Vector3(x+1.6*(j+1),7.22-.84*sin((j+1)*PI/10),29.21),.044,ink)
		pole(x,29.21)
	pole(24,29.21)
	for x in [-12.5,-3.5,3.5,12.5]:
		for s in [-1,1]:
			box(x,-.003,3.77*s,1.02,.012,.37,ink)
			for j in 10:box(x-.455+j*.101,.004,3.77*s,.038,.014,.34,steel)
	# Bunting above the picnic lawn
	for x in [-14.36,-.51]:cyl(x,1.89,8.24,.11,3.78,wood)
	for i in 20:
		var y=3.71-.61*sin(i*PI/20.)
		beam(Vector3(-14.36+i*.6925,y,8.24),Vector3(-14.36+(i+1)*.6925,3.71-.61*sin((i+1)*PI/20.),8.24),.027,ink)
		put(3,Vector3(-14.36+i*.6925,y-.17,8.24),Vector3(.359,.371,.052),[red,chalk,gold,teal][i%4],Vector3(PI,0,0))
	for p in [[-9.02,31.67],[5.36,31.73],[18.32,31.91],[-27.94,9.53],[-28.74,16.76]]:
		module(p[0],p[1],PI/2 if p[0]<-20 else PI)
		box(0,.58,0,.134,1.16,.139,wood,true)
		box(0,1.24,0,.397,.306,.644,teal)
		cyl(0,1.39,0,.396,.651,teal,Vector3(PI/2,0,0))
		box(.21,1.525,0,.051,.353,.042,red)
		box(.211,1.682,.075,.049,.11,.174,red)
		box(0,1.318,.33,.28,.069,.037,ink)
	module(0,0)
	for i in 45:
		var x=randf_range(-15.,1.)
		var z=randf_range(7.5,17.8)
		if abs(x+7)<1.42 or abs(z-12.49)<1.35:continue
		for j in 6:
			put(3,Vector3(x+randf()*.49,.068,z+randf()*.38),Vector3(.062,randf_range(.17,.36),.065),["96ae46","689245","acba59"].pick_random(),Vector3(.28,j,0),2)

var palm_bases=[]
func palm(x,z,s=1.):
	palm_bases.append(origin*Vector3(x,0,z))
	var bend=sin(x+z)*.68
	var top=Vector3(x+bend*s,s*(5.1+.64*sin(x)),z)
	for i in 10:
		var a=Vector3(x,0,z).lerp(top,i*.1)
		var b=Vector3(x,0,z).lerp(top,(i+1)*.1)
		beam(a,b,s*(.36-i*.013),["ab7450","865538","956440"][i%3])
		cyl(a.x,a.y,a.z,s*(.49-i*.017),.07*s,"674935")
	collide(origin.translated_local(Vector3(x+bend*.15,1.25,z)),Vector3(.48*s,2.5,.48*s))
	shade(x,z,2.,2.)
	for i in 12:
		var phi=i*2.4+x
		var dir=Vector3(sin(phi),0,cos(phi))
		var color=["328352","4b9946","92b840","357348"][i%4]
		var lift=1.4 if i<5 else .61
		# Each frond has a folded midrib and cuts between the leaflets.
		if frond_mesh<0:make_frond()
		var scale_z=s*(.89+.145*cos(i*1.721+x))
		put(frond_mesh,top,Vector3(s,scale_z,scale_z),color,Vector3(.13-lift*.403,phi,.17*sin(phi)),2)
		if i<4:
			var q=top+dir*.24*s-Vector3.UP*.18*s
			ball(q.x,q.y,q.z,.34*s,.43*s,.34*s,"b78030")

var frond_mesh=-1

func make_frond():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		for i in 11:
			var u=i/11.
			var v=(i+1)/11.
			var a=Vector3(0.,u*2.29-3.58*u*u,u*3.)
			var b=Vector3(0.,v*2.29-3.58*v*v,v*3.)
			var mid=(u+v)*.5
			var w=.055+.382*pow(sin(PI*mid),.84)
			var c=a+Vector3(side*w,-w*.54,.207+w*.16)
			var d=b+Vector3(side*w*.94,-w*.51,.146+w*.16)
			for vertex in [a,b,c,b,d,c,a,c,b,b,c,d]:st.add_vertex(vertex)
	st.generate_normals()
	frond_mesh=shapes.size()
	shapes.append(st.commit())
