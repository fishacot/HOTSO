extends CharacterBody3D
var type=0
var speed=0.
var kit=preload("res://src/streets.gd").new()
var start
var facing
var hull
var wheels=[]
var wheel_angle=0.
var steering=0.
var lamps=[]
var braking=false
# Seat anchors relative to hull. Existing Sit places the seat at y=0.48.
const SEATS=[Vector3(-.42,.417,.233),Vector3(0,.86,-.365),Vector3(-.45,1.01,-.63),Vector3(-.711,1.395,-1.02)]
const FIT=[.94,1.,1.,1.]
const PADS=[Vector3(26.68,0,-11),Vector3(26.68,0,-6.4),Vector3(-52,-.81,-5.25),Vector3(-52,-.81,5.45)]

# Vehicle IDs live only in this kit instance; parked street batches keep the
# world material shader. All finishes use metric coordinates tied to the mesh,
# independent of vehicle pose, wheel rotation, and frame time.
const RUBBER=20
const VINYL=21
const LEATHER=22
const DECK=23
const GELCOAT=24
const NONSLIP=25
const TIRE=26
const SURFACE_SHADER="""
shader_type spatial;
uniform float evening;
uniform float wet;
uniform sampler2D masks : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 local_m;
varying vec3 local_n;
varying flat float finish_id;
varying flat vec3 tint;

float line_mask(float x,float half_width){
	float footprint=fwidth(x);
	float aa=max(footprint*.5,.002);
	return (1.-smoothstep(max(half_width-aa,0.),half_width+aa,abs(fract(x+.5)-.5))) *
			(1.-smoothstep(.105,.32,footprint));
}

void vertex(){
	vec3 scale_m=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	local_m=VERTEX*scale_m;
	local_n=NORMAL;
	finish_id=INSTANCE_CUSTOM.a;
	tint=INSTANCE_CUSTOM.rgb;
}

void fragment(){
	vec3 n=abs(normalize(local_n));
	vec2 p=n.y>.64?local_m.xz:vec2(n.x>n.z?local_m.z:local_m.x,local_m.y);
	vec4 coarse=texture(masks,p*.68+vec2(.19,.39));
	vec4 fine=texture(masks,p*2.91);
	float grain=fine.r-.5;
	float coarse_shift=coarse.r-.5;
	float distance_m=length(VERTEX);
	float detail=1.-smoothstep(3.5,17.,distance_m);
	float micro=detail*(1.-smoothstep(.09,.28,max(fwidth(p.x),fwidth(p.y))));
	float body_wear=1.-smoothstep(11.,37.,distance_m);
	float rough=.61;
	float metal=0.;
	float coat=0.;
	float coat_rough=.32;
	float relief=0.;
	float film=0.;
	float emission=0.;
	float value=1.+.10*coarse_shift;
	vec3 color=tint;
	float face=clamp(abs(dot(VIEW,NORMAL)),0.,1.);
	float edge=pow(1.-face,3.);
	if(finish_id==4. || finish_id==7.){
		// Light optics preserve the original signal colors and emissive strength.
		float ribs=line_mask(p.x*62.,.16)*detail;
		value=.985+.092*ribs+.053*coarse_shift;
		rough=.24+.12*ribs;
		coat=.24;
		// A clear optic still reflects daylight, but shouldn't look powered
		// at midday. Keep every dusk/night signal and actual lamp unchanged.
		float daylight_lens=.43+.57*smoothstep(.017,.31,evening);
		emission=finish_id==4.?(.69+evening*1.89)*daylight_lens:.015+evening*1.28;
	}else if(finish_id==8. || finish_id==13.){
		// Mirror glass and gauge covers, distinct from transparent glazing.
		color=mix(color,vec3(.36,.46,.55),.20+.19*edge);
		rough=.23+.075*coarse.r;
		metal=.31;
		coat=.36;
	}else if(finish_id==11.){
		// Directional satin machining, with a soft edge reflection for small fittings.
		float brush=texture(masks,p*vec2(1.8,.22)).g-.5;
		color=mix(color,vec3(.43,.47,.50),.30);
		value=.98+.102*coarse_shift+.12*brush*micro+.076*edge;
		rough=.31+.14*coarse.r+.10*brush*micro;
		metal=.58;
		relief=.00020*brush*micro;
	}else if(finish_id==16. || finish_id==24.){
		bool marine=finish_id==24.;
		// Enamel is smoother and glossier than fiberglass gelcoat; both hold hue.
		float deposit=(1.-smoothstep(.27,.84,local_m.y))*(.25+.75*coarse.g)*body_wear;
		value=1.+.082*coarse_shift+.045*grain*micro+.073*edge;
		rough=(marine?.39:.31)+.08*coarse_shift+.041*grain*micro+.075*deposit;
		metal=marine?.015:.105;
		coat=(marine?.27:.44)*(1.-.18*deposit);
		coat_rough=marine?.41:.32;
		// Break up dampness gently at panel scale instead of a mirror coat.
		film=wet*(.24+.31*smoothstep(.19,.77,coarse.g))*(.77+.23*n.y);
		relief=.000085*grain*micro;
		if(!marine){
			color=mix(color,vec3(.255,.223,.184),deposit*(.077-.031*wet));
			value-=deposit*.049;
		}
		if(marine){
			float waterline=1.-smoothstep(.23,.57,local_m.y+coarse_shift*.065);
			color=mix(color,vec3(.22,.25,.208),.143*waterline*(.46+.63*coarse.g));
			rough+=.085*waterline;
			value-=.092*waterline;
		}
	}else if(finish_id==20. || finish_id==26.){
		bool tire=finish_id==26.;
		// Cylinders use their own axle coordinates: tread turns with the wheel.
		float radius=length(local_m.xz);
		float angle=atan(local_m.z,local_m.x+.000001)/6.2831853;
		vec2 tread_uv=vec2(angle*32.+abs(local_m.y)*24.,local_m.y*25.);
		float grooves=line_mask(tread_uv.x,.090)*step(.65,1.-n.y);
		float shoulder=line_mask(tread_uv.y+.32,.067)*(1.-n.y)*step(.06,abs(local_m.y));
		float molded=tire?max(grooves,shoulder):line_mask(local_m.y*84.,.080)*(1.-n.y)*.55;
		float sidewall=tire?line_mask(radius*29.+.12,.059)*n.y*step(.26,radius):0.;
		float shoulder_dust=tire?smoothstep(.24,.365,radius)*(.35+.65*coarse.g)*body_wear:0.;
		value=.99+.14*coarse_shift+.15*grain*micro-.27*molded*detail+.145*sidewall*detail;
		rough=.85+.075*coarse.g-.10*molded*detail+.026*wet*shoulder_dust;
		color=mix(color,vec3(.086,.077,.067),shoulder_dust*(.16-.09*wet));
		relief=-.00063*molded*detail+.00020*grain*micro;
	}else if(finish_id==10. || finish_id==21. || finish_id==22. || finish_id==25.){
		bool leather=finish_id==10. || finish_id==22.;
		bool nonslip=finish_id==25.;
		float dots=smoothstep(.51,.80,fine.b);
		float seat_edge=(1.-n.y)*.08;
		float diamond=0.;
		if(nonslip){
			float q=line_mask((p.x+p.y)*51.,.08);
			float r=line_mask((p.x-p.y)*51.,.08);
			diamond=max(q,r)*detail;
		}
		value=.97+.19*coarse_shift+(.125*grain+.12*dots)*micro+diamond*.16;
		value-=leather?seat_edge:0.;
		rough=(leather?.58:.76)+.17*coarse.g-.10*diamond;
		relief=.00077*diamond*detail+(.00035*dots+.00019*grain)*micro;
	}else if(finish_id==5. || finish_id==23.){
		float deck_seam=line_mask(p.x*9.5,.034);
		vec3 wood=texture(masks,p*vec2(2.10,.37)).rgb;
		float run=floor(p.x*9.5+.5);
		float strip=sin(run*2.39+1.12)*.068*(1.-smoothstep(.035,.13,fwidth(p.x)));
		value=1.+strip+.24*(wood.r-.5)+.104*(wood.g-.5)-.29*deck_seam;
		rough=.62+.16*wood.g;
		film=wet*.29;
		relief=(.0011*(wood.r-.5)-.0017*deck_seam)*detail;
	}
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 a=cross(dy,NORMAL),b=cross(NORMAL,dx);
	float det=dot(dx,a);
	vec3 bend=(a*dFdx(relief)+b*dFdy(relief))*sign(det)/max(.000001,abs(det));
	NORMAL=normalize(NORMAL-clamp(bend,vec3(-.17),vec3(.17))*(1.-film*.53));
	ALBEDO=color*clamp(value,.62,1.3)*(1.-.15*film);
	METALLIC=metal;
	ROUGHNESS=mix(clamp(rough,.18,.96),.26,film);
	CLEARCOAT=coat;
	CLEARCOAT_ROUGHNESS=coat_rough;
	EMISSION=tint*emission;
}
"""
const GLAZING_SHADER="""
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never;
uniform float evening;
uniform sampler2D masks : repeat_enable, filter_linear_mipmap;
varying vec2 pane_uv;

void vertex(){
	vec3 metres=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	pane_uv=vec2(metres.x>metres.z?VERTEX.x*metres.x:VERTEX.z*metres.z,VERTEX.y*metres.y);
}

void fragment(){
	vec3 n=faceforward(NORMAL,-VIEW,NORMAL);
	vec3 reflected=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,n);
	float incidence=clamp(abs(dot(VIEW,n)),0.,1.);
	float edge=pow(1.-incidence,3.4);
	float grazing=smoothstep(.12,.72,edge);
	float sky=smoothstep(-.13,.45,reflected.y);
	float day=1.-clamp(evening,0.,1.);
	// The broad traces are attached to the pane, not to the street; keep their
	// blend too low to look like dirt or glare from face-on.
	vec3 haze=texture(masks,pane_uv*vec2(.98,.34)+vec2(.19,.37)).rgb;
	float trace=smoothstep(.52,.83,haze.r+.12*haze.g)*(1.-smoothstep(3.5,13.,length(VERTEX)));
	vec3 reflected_tone=mix(vec3(.022,.040,.052),vec3(.166,.235,.295),sky);
	float horizon=(1.-smoothstep(.063,.218,abs(reflected.y-.064)))*grazing;
	ALBEDO=mix(vec3(.044,.072,.085),vec3(.083,.110,.121),trace*.42);
	EMISSION=reflected_tone*(.21+.68*day)*mix(.34,1.,grazing)+vec3(.031,.046,.055)*horizon*day;
	ROUGHNESS=.187+.14*trace+.030*haze.b;
	SPECULAR=.32+.08*grazing;
	// Normal-incidence transparency keeps the driver and dashboard readable;
	// cool reflections remain at oblique angles, and recede at night.
	ALPHA=.053+.205*edge+.029*trace+.043*sky*day*(.37+.63*grazing)+.017*horizon*day;
}
"""
static var vehicle_surface:Shader
static var vehicle_glazing:Shader


func vehicle_materials():
	if vehicle_surface==null:
		vehicle_surface=Shader.new()
		vehicle_surface.code=SURFACE_SHADER
		vehicle_glazing=Shader.new()
		vehicle_glazing.code=GLAZING_SHADER
	kit.shader.shader=vehicle_surface
	kit.glass.shader=vehicle_glazing
	for material in [kit.shader,kit.glass]:
		material.set_shader_parameter("masks",preload("res://assets/surface_masks.png"))

func tag_car_surfaces(paint_code):
	# Reuse the shared car's geometry, with vehicle-only surface IDs. Identify
	# the existing recipe by its color, shape and mounting position.
	var enamel=Color(paint_code).srgb_to_linear()
	for batch in kit.sets:
		if batch.y%kit.DETAIL==4:continue
		for piece in kit.sets[batch]:
			var tr:Transform3D=piece[0]
			var color:Color=piece[1]
			var x=absf(tr.origin.x)
			var z=tr.origin.z
			if Color(color.r,color.g,color.b).is_equal_approx(enamel):
				color.a=16.
			elif absf(tr.origin.y-1.018)<.001 and absf(z-1.008)<.001:
				color.a=VINYL
			elif color.a==10.:
				color.a=LEATHER
			elif color.a==0. and (tr.origin.y<.62 or x>.78):
				color.a=RUBBER if tr.origin.y<.62 else VINYL
			piece[1]=color

func build(i,traffic=false):
	type=i
	add_child(kit)
	kit.init_kit()
	kit.moving=true
	vehicle_materials()
	if i==0:
		var paint_code=kit.blue if traffic else "f46d42"
		kit.car(0.,0.,0.,paint_code)
		tag_car_surfaces(paint_code)
	elif i==1:bike()
	else:boat(i==3)
	kit.solid.collision_layer=0
	kit.bake()
	if i<2:
		build_wheels()
		build_lamps()
	motion_mode=MOTION_MODE_FLOATING
	collision_layer=4
	collision_mask=5
	hull=CollisionShape3D.new()
	hull.shape=BoxShape3D.new()
	hull.shape.size=[Vector3(1.94,1.35,4.43),Vector3(.77,1.19,2.1),Vector3(1.83,1.25,4.96),Vector3(2.96,2.43,7.85)][i]
	hull.position.y=.18+hull.shape.size.y*.5
	add_child(hull)
	start=PADS[i]
	facing=[PI,0.,-PI/2,-PI/2][i]
	reset_pad()

func reset_pad():
	position=start
	rotation.y=facing
	speed=0.
	braking=false
	roll(0.,0.,1.)

func build_wheels():
	for end in [-1,1]:
		for side in ([-1,1] if type==0 else [0]):
			var wheel=Node3D.new()
			add_child(wheel)
			if type==0:
				wheel.position=Vector3(.912*side,.36,1.416*end)
				kit.wheel_parts(side)
				# The largest cylinder is the tyre; poles and hub keep their own finish.
				for batch in kit.sets:
					if batch.y%kit.DETAIL!=1:continue
					for piece in kit.sets[batch]:
						var tr:Transform3D=piece[0]
						if tr.basis.x.length()>.70:
							var tint:Color=piece[1]
							tint.a=TIRE
							piece[1]=tint
			else:
				wheel.position=Vector3(0,.35,.739*end)
				for a in [[.69,.188,kit.ink,TIRE],[.49,.199,kit.steel,11],[.31,.21,kit.dark,11]]:
					kit.cyl(0,0,0,a[0],a[1],a[2],Vector3(0,0,PI/2),a[3])
				for k in [-1,1]:
					for j in 10:
						var a=TAU*j/10.
						kit.box(k*.112,.155*sin(a),.155*cos(a),.026,.016,.216,"cbc4ae",false,11,Vector3(-a,0,0))
			kit.bake_parts(wheel)
			wheels.append(wheel)

func roll(distance,steer,dt):
	if type>=2:return
	wheel_angle=fposmod(wheel_angle+distance/(.369 if type==0 else .345),TAU)
	steering=move_toward(steering,clampf(steer,-1.,1.)*.31,dt*2.8)
	for w in wheels:
		w.basis=Basis(Vector3.UP,steering if w.position.z>0 else 0.)*Basis(Vector3.RIGHT,wheel_angle)

func build_lamps():
	var lamp=SpotLight3D.new()
	lamp.position=Vector3(0,.81,2.27) if type==0 else Vector3(0,.98,.73)
	lamp.rotation=Vector3(-.155,PI,0.)
	lamp.spot_range=17.
	lamp.spot_angle=29.
	lamp.spot_attenuation=1.2
	lamp.light_color=Color("ffdfa1")
	lamp.distance_fade_enabled=true
	lamp.distance_fade_begin=24.
	lamp.distance_fade_length=7.
	add_child(lamp)
	lamps.append(lamp)
	var brake=OmniLight3D.new()
	brake.position=Vector3(0,.64,-2.36 if type==0 else -.99)
	brake.omni_range=2.12 if type==0 else 1.41
	brake.light_color=Color("ff2918")
	add_child(brake)
	lamps.append(brake)
	lighting(0.,false)

func lighting(dusk,on):
	kit.lighting(dusk)
	if lamps.is_empty():return
	lamps[0].visible=on and dusk>.02
	lamps[0].light_energy=dusk*5.6
	lamps[1].visible=on and (dusk>.02 or braking)
	lamps[1].light_energy=2.1 if braking else .41*dusk

func bike():
	for s in [-1,1]:
		kit.beam(Vector3(.115*s,.35,.74),Vector3(.115*s,1.15,.4),.072,kit.steel)
		kit.beam(Vector3(.115*s,.35,-.74),Vector3(.115*s,.48,.27),.092,kit.ink)
		kit.cyl(.21*s,.38,-.39,.102,.92,kit.steel,Vector3(PI/2,0,0))
		kit.beam(Vector3(.4*s,1.12,.37),Vector3(.45*s,1.36,.43),.021,kit.ink)
		kit.ball(.45*s,1.36,.43,.19,.13,.082,kit.steel,13)
		for j in 7:
			var a=.23+j*.45
			kit.box(0,.35+.384*sin(a),s*.739+.384*cos(a),.244,.051,.19,kit.gold,false,16,Vector3(PI/2-a,0,0))
		kit.beam(Vector3(.139*s,.5,-.646),Vector3(.146*s,.765,-.344),.084,kit.red)
		kit.box(.17*s,.459,.061,.204,.053,.173,kit.ink,false,NONSLIP)
		kit.cyl(.218*s,.377,-.875,.078,.08,kit.dark,Vector3(PI/2,0,0))
		kit.ball(.167*s,.831,.193,.183,.167,.28,kit.red,16)
		kit.ball(.223*s,.829,.198,.081,.093,.157,kit.cream,7)
		kit.beam(Vector3(.37*s,1.12,.39),Vector3(.36*s,1.048,.0),.04,kit.steel)
		kit.cyl(.278*s,1.048,.0,.052,.192,kit.dark,Vector3(0,0,PI/2),RUBBER)
		kit.cyl(.375*s,1.048,.0,.066,.028,kit.steel,Vector3(0,0,PI/2))
	kit.disc(0,.966,.557,.339,.196,kit.ink)
	kit.disc(0,.966,.633,.314,.082,kit.steel)
	kit.cyl(0,1.08,.15,.1,.03,kit.steel)
	kit.ball(0,.88,.17,.5,.41,.65,kit.gold,16)
	kit.box(0,.76,-.38,.411,.18,.69,kit.ink,false,LEATHER)
	kit.box(0,.57,-.048,.38,.4,.53,kit.steel)
	for i in 5:kit.box(0,.46+i*.059,.041,.418,.025,.43,kit.dark)
	kit.box(0,1.12,.39,.86,.061,.067,kit.ink)
	kit.ball(0,.967,.61,.28,.28,.19,kit.chalk,4)
	kit.box(0,.752,-.757,.27,.12,.081,kit.red,7)

func boat(lux):
	var s=1.58 if lux else 1.
	kit.shell([[-.27,.56,-2.19,2.05,.14],[.14,.86,-2.33,2.37,.17],[.29,.918,-2.39,2.465,.155],[.592,.936,-2.402,2.501,.142]],kit.chalk,s,GELCOAT,true)
	kit.shell([[.15,.878,-2.35,2.39,.17],[.29,.929,-2.4,2.481,.159]],"244765" if lux else kit.red,s,GELCOAT,true)
	kit.shell([[.542,.954,-2.42,2.524,.142],[.6,.951,-2.42,2.524,.144]],kit.ink,s,RUBBER,true)
	kit.shell([[.598,.915,-2.39,2.48,.136],[.63,.915,-2.39,2.48,.136]],"c68e62",s,DECK,true)
	for k in [-1,1]:
		var last=Vector3.ZERO
		for p in [[.873,-2.26],[.873,-1.23],[.873,-.16],[.873,.868],[.621,1.838],[.15,2.412],[0.,2.412]]:
			var pos=Vector3(k*p[0],.701,p[1])*s
			if last!=Vector3.ZERO:
				kit.beam(last,pos,.119*s,kit.chalk)
				kit.beam(last+Vector3.UP*.418*s,pos+Vector3.UP*.418*s,.039*s,kit.steel)
			kit.cyl(pos.x,.884*s,pos.z,.044*s,.485*s,kit.steel)
			last=pos
		for j in 3:
			kit.ball(k*.924*s,.418*s,(-1.92+j*.46)*s,.073*s,.135*s,.257*s,kit.ink,RUBBER)
		var seat_y=1.35 if lux else .965
		kit.box(.45*k*s,seat_y,-.69*s,.529*s,.084,.576*s,kit.teal,false,LEATHER)
		kit.box(.45*k*s,(1.72 if lux else 1.17),-.852*s,.39*s,.17*s,.071*s,kit.cream,false,LEATHER)
		kit.box(.47*k*s,.705*s,-2.111*s,.72*s,.243*s,.418*s,kit.teal,false,LEATHER)
		kit.box(.47*k*s,.897*s,-2.288*s,.731*s,.22*s,.112*s,kit.chalk,false,LEATHER)
		kit.beam(Vector3(k*.737,.989,.302)*s,Vector3(k*.737,1.46,.596)*s,.061*s,kit.steel)
	kit.glazing(Vector3(0,1.21,.45)*s,Vector3(1.47,.48,.029)*s,Vector3(.33,0,0))
	kit.box(0,1.44*s,.531*s,1.51*s,.061,.061,kit.steel)
	# A split helm with side grips and a physical column back to the console.
	var helm=SEATS[type]+Vector3(0,.187,.355)
	kit.beam(Vector3(-.45*s,1.03*s,-.064*s),helm,.094,kit.steel)
	for side in [-1,1]:
		var grip=helm+Vector3(.273*side,0,0)
		kit.beam(helm,grip,.058,kit.steel)
		kit.cyl(grip.x,grip.y,grip.z,.061,.173,kit.ink,Vector3.ZERO,RUBBER)
		kit.cyl(grip.x,grip.y+.09,grip.z,.057,.022,kit.red)
	kit.disc(helm.x,helm.y,helm.z,.165,.08,kit.ink)
	kit.disc(helm.x,helm.y,helm.z-.045,.076,.02,kit.gold)
	kit.box(.274*s,1.14*s,-.103*s,.427*s,.221*s,.066,kit.ink)
	kit.box(.274*s,1.14*s,-.141*s,.369*s,.166*s,.017,kit.teal,false,7)
	kit.box(0,.864*s,.24*s,1.42*s,.51*s,.64*s,kit.chalk)
	kit.box(0,1.115*s,.18*s,1.44*s,.036,.516*s,kit.teal,false,NONSLIP)
	for k in [-1,1]:
		var base_height=.68 if lux else .63
		kit.box(.45*k*s,base_height*s+.147,-.68*s,.54*s,.31,.63*s,kit.cream)
		kit.box(.45*k*s,(1.52 if lux else 1.11),-.94*s,.55*s,.63*s,.13*s,kit.teal)
		kit.ball(.72*k*s,1.34*s,.48*s,.097,.092,.112,kit.red if k==1 else kit.green,4)
	kit.box(0,.45,-2.44*s,.59,.96,.42,kit.ink)
	if lux:
		kit.shell([[2.68,1.28,-2.35,1.24,.358],[2.753,1.296,-2.37,1.25,.337],[2.857,1.16,-2.24,1.15,.363]],kit.chalk,1.,GELCOAT)
		kit.box(0,2.66,-.46,2.38,.055,3.082,kit.teal,false,NONSLIP)
		for k in [-1,1]:
			kit.glazing(Vector3(1.116*k,2.09,-.527),Vector3(.027,1.078,2.69),Vector3.ZERO)
			kit.beam(Vector3(k*1.12,1.41,.426),Vector3(k*1.12,2.69,1.11),.106,kit.chalk)
			kit.box(1.268*k,1.433,-1.01,.128,.618,1.834,kit.chalk)
			kit.box(1.328*k,1.55,-1.01,.068,.082,1.841,kit.teal)
			kit.cyl(k*.747,2.614,-1.39,.232,.068,kit.cream,Vector3.ZERO,4)
		kit.box(0,3.078,-.83,1.09,.123,.206,kit.steel)
		kit.cyl(0,3.174,-.83,.308,.168,kit.chalk)
		for k in [-1,1]:
			for j in [-1,1]:kit.cyl(1.12*k,1.975,-.62+j*1.39,.087,1.489,kit.steel)
		kit.cyl(0,2.86,-.83,.54,.48,kit.cream)
		kit.cyl(.6,3.12,-1.4,.039,1.21,kit.ink)

func drive(dt,axis,unlocked):
	braking=axis.y*speed>.3
	var limits=[13.,15.,11.,9.]
	speed=move_toward(speed,-axis.y*limits[type],dt*(9. if axis.y else 5.5))
	var old=transform
	rotation.y-=axis.x*clampf(speed*.32,-1.,1.)*dt*(1.65 if type<2 else .93)
	velocity=basis.z*speed
	var hit=move_and_collide(velocity*dt)
	var p=position
	var legal=absf(p.z)<42.6 and (absf(p.x)<44. or (unlocked and (absf(p.x-150)<44. or absf(p.z)<4.)))
	if type>=2:
		legal=absf(p.z)<100 and p.x> -105 and p.x<245 and (unlocked or p.x<74)
		legal=legal and (absf(p.z)>50 or (absf(p.x)>49 and absf(p.x-150)>49 and (p.x<0 or p.x>150 or absf(p.z)>11)))
	if !legal or hit:
		transform=old
		speed=0.
	roll((position-old.origin).dot(basis.z),-axis.x,dt)
