extends "res://src/streets.gd"

# Test in lot space so palms on the perimeter do not grow through houses.
func overlaps_site(world):
	for site in sites:
		var p=site[2].affine_inverse()*world
		if absf(p.x)<site[3]*.5+.945 and p.z<1.31 and p.z>-site[4]-1.:
			return true
	for p in [[-34,-20,11],[-17,-31,9],[22,-31,11],[12,36,10],[26,35,9],[188,34,7.5]]:
		if absf(world.x-p[0])<p[2]*.5+.91 and absf(world.z-p[1])<p[2]*.5+.91:return true
	return false

func districts():
	square()
	boardwalk()
	commons()
	roadsides()
	public_links()
	module(0,0)

func bed(x,z,length,angle,style):
	module(x,z,angle)
	component("Bullnose",0,.281,0,length,.544,1.16,cream if style else "b56445",9)
	component("Bullnose",0,.538,0,length-.154,.124,1.027,ink,1)
	collide(origin.translated_local(Vector3(0,.276,0)),Vector3(length,.55,1.076))
	for j in int(length/.667):
		var u=-length*.5+.452+j*.654
		var s=.741+.229*sin(j*2.+x)
		component("Rosette",u,.604,.027,s,s,s,["5a8847","719f41","2f7964"][j%3],2,x+j*1.46)
		if j%2==0:
			for k in 3:
				var p=Vector3(u+.117*k,.599,.16)
				var bloom=p+Vector3(.124*sin(j+k),.677+.114*cos(j+k),.146)
				beam(p,bloom,.024,leaf)
				ball(bloom.x,bloom.y,bloom.z,.133,.238,.109,"ee7151" if style else "ffb844",2,Vector3(.4,j,.37))

func square():
	# The split sail marks the walk from the crossing to Azure Hall.
	module(146,13.74,-.24)
	cyl(0,.12,0,5.522,.214,stone,Vector3.ZERO,1)
	cyl(0,.346,0,5.023,.319,"236570",Vector3.ZERO,13)
	cyl(0,.531,0,5.107,.141,cream)
	cyl(0,.618,0,4.597,.066,"28929d",Vector3.ZERO,13)
	var shape=CollisionShape3D.new()
	shape.shape=CylinderShape3D.new()
	shape.shape.radius=2.57
	shape.shape.height=.638
	shape.transform=origin.translated_local(Vector3.UP*.313)
	solid.add_child(shape)
	for j in 18:
		var a=TAU*j/18
		cyl(2.381*sin(a),.609,2.381*cos(a),.086,.033,"ffe0a7",Vector3.ZERO,4)
	cyl(0,.754,0,3.094,.291,ink)
	cyl(0,.933,0,3.008,.097,gold,Vector3.ZERO,11)
	component("Sail",-.595,.978,-.249,.947,6.424,1.251,"fce2b4",16,-.131)
	component("Sail",.472,.978,.486,.971,4.434,1.431,"d67a33",11,PI+.094)
	for s in [-1,1]:
		lantern(s*1.545,.87,0,5.6,3.15,"ffca89")
	for x in [142.,149.73]:
		bed(x,13.71,4.41,PI/2,true)
	for x in [155.762,159.483]:
		bed(x,19.285,3.341,0.,true)
	for x in [153.83,157.518,161.206]:
		module(x,13.477)
		for z in [-1.33,1.33]:
			component("Spindle",0,.033,z,1.722,2.489,1.722,teal,11)
			collide(origin.translated_local(Vector3(0,1.237,z)),Vector3(.279,2.49,.279))
			box(0,2.592,z,.325,.111,.354,gold,false,11)
		box(0,2.768,0,.147,.319,3.398,wood,false,5)
		box(0,2.57,0,.094,.031,2.542,cream,false,4)
	module(157.52,13.477)
	for s in [-1,1]:box(0,2.921,s*1.373,8.011,.153,.177,wood,false,5)
	for j in 23:box(-3.944+j*.358,3.059,0,.182,.161,3.512,cream)
	# Broaden the existing arcade pool to the outer seats, not the entire plaza.
	lantern(0,2.39,0,6.27,2.55,"ffdbab")
	bench(155.612,14.302,PI)
	bench(159.307,14.302,PI)
	module(150,14)
	for s in [-1,1]:
		for j in 10:box(1.04+s*1.615,.023,-5.15+j*1.31,.124,.011,1.24,"b19463",false,11)
		for j in 8:box(s*6.945,.024,-5.84+j*1.778,12.844,.009,.028,"927e71",false,1)
	# Kite's threshold and protected walk from the pavement.
	module(127,10)
	box(0,-.031,0,13.12,.089,4.132,"d6c8b2",false,1)
	for j in 9:box(-5.7+j*1.444,.017,0,.024,.011,4.118,stone)
	for x in [122.172,131.838]:bed(x,9.248,2.634,0.,true)

func boardwalk():
	module(-44.8,0,PI/2)
	for s in [-1,1]:
		box(s*3.16,.639,0,.544,1.288,.531,"25465c",true)
		for j in 3:box(s*3.16,1.252+j*.114,0,.447,.05,.433,cream)
		place(SCONCE,s*3.16,2.021,.173)
		box(s*3.116,3.646,0,.45,.438,.45,ink)
		ball(s*3.116,3.973,0,.358,.371,.355,cream,4)
		beam(Vector3(s*3.136,2.058,0),Vector3(s*2.254,2.858,0),.116,wood)
		for t in [-1,1]:
			beam(Vector3(s*3.151,3.852,t*.038),Vector3(s*1.22,3.458,t*.038),.033,steel)
	box(0,3.531,0,6.996,.155,.679,cream)
	lantern(0,3.018,1.046,6.88,2.53,"ffcb9a")
	# Paired tidal depth markers sit over the pier edge, clear of both berths.
	for s in [-1,1]:
		module(-56.782,2.806*s,PI/2)
		box(0,.831,0,.157,1.728,.195,cream,true)
		for i in 6:box(0,.186+i*.243,0,.172,.118,.208,red)
		cyl(0,1.75,0,.26,.147,steel)
		ball(0,1.942,0,.24,.331,.24,red if s==1 else green,4)
		module(-46.962,2.447*s,PI/2)
		box(0,.669,0,.613,1.348,.425,teal,true)
		box(0,1.328,0,.65,.109,.481,cream)
		box(0,1.023,.224,.528,.462,.043,ink)
		signboard(0,1.129,.252,"SHORE",.079)
		for j in 3:disc((j-1)*.135,.954,.263,.111,.057,cream)
		component("Louvers",0,.218,.234,.406,.421,.392,steel,11)
		lantern(0,1.517,.089,3.344,1.01)
		for i in 3:
			module(-48.441-i*3.247,s*3.159)
			cyl(0,-.45,0,.265,1.153,ink)
			cyl(0,-.066,0,.284,.096,cream)
	for z in [-4.668,4.665]:bed(-43.717,z,2.336,PI/2,false)
	for s in [-1,1]:
		for j in 4:
			module(50.363+j*16.561,s*5.913)
			box(0,.923,0,1.614,.178,.153,"ffbf58",false,7)
			for k in [-1,1]:box(.751*k,.921,0,.119,.195,.177,ink)

func commons():
	# A tiled picnic pavilion placed clear of the crossing and bench approaches.
	module(-6.496,13.019)
	cyl(0,.004,0,4.756,.06,"e3ba89",Vector3.ZERO,1)
	for j in 8:
		var a=TAU*j/8.
		var x=2.134*sin(a)
		var z=2.134*cos(a)
		if j%2:
			component("Spindle",x,.018,z,1.644,2.563,1.644,teal,11)
			collide(origin.translated_local(Vector3(x,1.303,z)),Vector3(.237,2.61,.237))
		var b=a+PI/4
		beam(Vector3(x,2.611,z),Vector3(2.134*sin(b),2.611,2.134*cos(b)),.185,wood)
		beam(Vector3(x,2.711,z),Vector3(0,3.727,0),.137,cream)
	put(3,Vector3(0,3.245,0),Vector3(5.11,1.343,5.11),red,Vector3.ZERO,6)
	cyl(0,2.571,0,5.098,.139,cream)
	cyl(0,3.894,0,.322,.315,teal)
	ball(0,4.177,0,.286,.324,.286,gold)
	ball(0,2.332,0,.386,.361,.386,chalk,4)
	lantern(0,2.134,0,5.11,2.774)
	for p in [[-12.122,9.626],[-11.53,16.967],[-1.583,17.18]]:
		bed(p[0],p[1],2.742,.079*p[0],false)
	module(-13.732,14.391,.37)
	cyl(0,.82,0,1.581,.13,wood,Vector3.ZERO,5)
	cyl(0,.424,0,.214,.827,steel)
	collide(origin.translated_local(Vector3(0,.427,0)),Vector3(1.415,.859,1.415))
	for s in [-1,1]:
		box(0,.476,s*1.126,1.935,.138,.498,wood,true,5)
		for k in [-1,1]:box(.757*k,.242,s*1.126,.153,.46,.337,ink)
		cyl(.472*s,1.014,.164*s,.158,.256,teal if s==1 else red)
	pot(0,.893,0,.51)
	# Street parking for cycles.
	module(-2.363,7.127)
	for j in 4:
		var x=(j-1.5)*.781
		var last=Vector3(x,0,-.421)
		for i in 9:
			var a=i*PI/8
			var p=Vector3(x,.447+.422*sin(a),-.421*cos(a))
			beam(last,p,.078,steel)
			last=p
		beam(last,Vector3(x,0,.421),.078,steel)
	collide(origin.translated_local(Vector3(0,.432,0)),Vector3(2.391,.851,.921))

# Local curb infrastructure. The plates are visual overlays at existing ground
# height, not extra steps or guide walls. Keep the marked crossing lanes open.
func curb_inlet(x,z):
	module(x,z)
	# A repair collar around the existing curb line and an open-looking slot
	# pattern over its dark bed (no excavation/collision changes).
	box(-.016,-.007,0,.884,.015,.314,"555050",false,12)
	box(0,.000,0,.760,.013,.266,"282a30",false,11)
	box(0,.006,0,.658,.009,.192,"171d23")
	for s in [-1,1]:
		box(0,.015,s*.105,.697,.010,.025,"575856",false,11)
		box(s*.338,.015,0,.023,.010,.220,"575856",false,11)
		for t in [-1,1]:cyl(s*.345,.023,t*.103,.022,.006,"918b7b",Vector3.ZERO,11)
	for j in 9:box(-.286+j*.0715,.014,0,.035,.010,.184,"777269",false,11,Vector3(0,.14,0))

func pavement_hatch(x,z,grade,azure):
	module(x,z)
	var seal="605f56" if azure else "797264"
	var lid="687371" if azure else "7d796c"
	# A maintenance seam, low hinge tabs, and paired lifting holes.
	box(0,grade-.003,0,.486,.012,.339,seal,false,1)
	box(0,grade+.003,0,.435,.009,.295,lid,false,11)
	for s in [-1,1]:
		box(s*.197,grade+.009,0,.023,.007,.197,"34383b",false,11)
		box(s*.091,grade+.009,.072,.058,.004,.025,ink)
		for t in [-1,1]:cyl(s*.167,grade+.010,t*.121,.023,.006,"a2937b",Vector3.ZERO,11)
	for j in 4:box(-.139+j*.0927,grade+.009,-.051,.052,.004,.017,"938f80",false,11)

func plaza_drain(x,z):
	module(x,z)
	# Slim drainage channel over the transition from walkway to plaza. Matching
	# limestone ends tie it to this paving instead of copying the street grate.
	for s in [-1,1]:
		box(s*.661,.019,0,.258,.014,.252,"b9aa97",false,1)
		box(0,.019,s*.119,1.288,.014,.030,"b6a894",false,1)
		box(0,.023,s*.075,1.16,.010,.028,"828378",false,11)
	box(0,.018,0,1.175,.012,.163,"343c3e",false,11)
	for j in 11:box(-.49+j*.098,.024,0,.063,.010,.136,"a19683",false,11)
	box(0,.026,0,1.105,.008,.025,"77796e",false,11)
	for s in [-1,1]:
		for t in [-1,1]:cyl(s*.549,.030,t*.071,.024,.004,"858473",Vector3.ZERO,11)

func public_links():
	# Sol Bay: occupy the outer curb between the zebra and corner sign;
	# locate the cable hatch off the streetward edge of the sidewalk.
	curb_inlet(16.57,-3.86)
	pavement_hatch(13.64,-4.68,.011,false)
	# Azure: frame the plaza approach and leave its crossing/through-line open.
	plaza_drain(152.70,6.14)
	plaza_drain(156.78,6.14)
	pavement_hatch(157.55,5.47,.008,true)

func roadsides():
	module(0,0)
	# Worn stop lines, crosswalks, a broken edge stripe and guide arrows.
	for x in [120.,150.,180.]:
		for s in [-1,1]:
			var cx=x+s*4.88
			for j in 9:box(cx,.009,-3.412+j*.848,1.447,.011,.373,"e9d8b7",false,15)
			box(cx+s*1.226,.009,-s*2.022,.223,.011,3.742,chalk,false,15)
	for s in [-1,1]:
		for x in [37.,73.,97.,135.,172.]:
			var u=x+s*1.271
			var z=s*1.821
			box(u,.012,z,2.364,.009,.129,cream,false,15)
			for k in [-1,1]:box(u+s*.791,.012,z+.214*k,.938,.009,.154,cream,false,15,Vector3(0,s*k*.523,0))
		for j in 14:
			box(48+j*4,.015,3.936*s,3.688,.012,.097,chalk,false,15)
	for j in 5:
		var x=165+j*2.81
		box(x,.121,14.643,1.586,.201,.199,stone,true,1)
		for k in [-1,1]:box(x+.622*k,.184,14.643,.197,.114,.213,gold,false,15)
		box(x,.024,8.924,1.857,.012,.087,cream,false,15)
	for j in 3:
		var x=22.47+j*2.786
		box(x,-.011,-10.991,.076,.039,5.113,cream,false,15)
	for j in 5:
		var x=-13.89+j*5.512
		box(x,.001,-16.46,1.72,.022,.228,stone)
		for k in [-1,1]:box(x+k*.548,.174,-16.49,.246,.046,.261,gold,false,15)
	# Distinct service zones along the workshop row.
	for j in 8:
		box(30.738,.007,8.032+j*.421,.799,.014,.136,"edb33e",false,15,Vector3(0,.458,0))
	for j in 4:
		box(30.748,.008,17.7+j*.972,1.65,.012,.137,cream,false,15)
	for x in [144.,156.]:
		for j in 3:
			component("Spindle",x+(j-1)*1.213,.025,-6.433,.991,.953,.991,ink,11)
			cyl(x+(j-1)*1.213,.976,-6.433,.211,.043,gold,Vector3.ZERO,7)
			collide(origin.translated_local(Vector3(x+(j-1)*1.213,.501,-6.433)),Vector3(.203,1.,.203))
	for s in [-1,1]:
		for j in 6:
			var x=22.1+j*.61
			box(x,.014,s*2.127,.318,.011,.101,cream,false,15)
