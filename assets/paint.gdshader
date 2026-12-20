shader_type spatial;

uniform float evening;
uniform float wet;
uniform bool object_space = false;
// Existing versioned Sol Bay/Azure layout details remain on for old saves.
// Turn off when importing a deformed map or reauthored road network.
uniform bool legacy_layout_details = true;
// Packed linear channels: broad value, pitting, aggregate, inverse cracks.
uniform sampler2D masks : repeat_enable, filter_linear_mipmap_anisotropic;

varying vec3 wp;
varying vec3 local_m;
varying flat mat3 local_axes;
varying flat vec3 size_m;
varying flat float kind;
varying vec3 tint;

float hash(vec2 p) {
	vec3 v=fract(p.xyx*.1031);
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float luma(vec3 c) {
	return dot(c,vec3(.2126,.7152,.0722));
}

// Keep authored palette hue and store/property identity; soften only each
// finish's chroma around equal luminance. Do not alter illumination or grade.
vec3 soft_pigment(vec3 c,float amount) {
	return mix(c,vec3(luma(c)),amount);
}

// Construction direction from actual metric dimensions, not old district axes.
vec2 major_axis(vec2 metres,vec2 span) {
	return span.x>=span.y?metres:metres.yx;
}

// Cool high-chroma mineral paint can look like plastic under frontal sun.
// In luma space this rounds off extreme cyan/blue, not the warm local palette.
float cool_pigment(vec3 c) {
	float peak=max(c.r,max(c.g,c.b));
	float cool=(max(c.g,c.b)-c.r)/max(.052,peak);
	return smoothstep(.18,.62,cool)*smoothstep(.021,.14,luma(c));
}

float band(float x,float mid,float width) {
	return 1.-smoothstep(width*.52,width,abs(x-mid));
}

float resolve_broom(float foot,float eye) {
	// Finish remains a broad color cue when its individual bristles undersample.
	return (1.-smoothstep(.024,.113,foot))*(.39+.61*smoothstep(.14,.57,eye));
}

float joint(float d,float width,float aa) {
	float a=min(aa,.16);
	return (1.-smoothstep(width*.48,width+a,d))*(1.-smoothstep(.025,.17,aa));
}

void vertex() {
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 x=MODEL_MATRIX[0].xyz,y=MODEL_MATRIX[1].xyz,z=MODEL_MATRIX[2].xyz;
	local_axes=mat3(normalize(x),normalize(y),normalize(z));
	size_m=vec3(length(x),length(y),length(z));
	local_m=VERTEX*size_m;
	kind=INSTANCE_CUSTOM.a;
	tint=INSTANCE_CUSTOM.rgb;
	if(kind==2.) {
		float breeze=sin(wp.x*.78+wp.z*.74+TIME*1.83)+.37*sin(wp.z*2.+TIME*3.4);
		VERTEX+=inverse(mat3(MODEL_MATRIX))*(vec3(.043,.009,.026)*breeze*min(wp.y*.52,.99));
		tint*=.91+.18*VERTEX.y;
	}
}

void fragment() {
	vec3 facing=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	bool attached=object_space || kind==10. || kind==11. || kind==13. || kind==16.;
	vec3 n=abs(attached?transpose(local_axes)*facing:facing);
	vec3 surface=attached?local_m:wp;
	vec2 p=n.y>.65?surface.xz:vec2(n.x>n.z?surface.z:surface.x,surface.y);
	vec3 local_normal=abs(transpose(local_axes)*facing);
	vec2 face_metres=local_normal.y>.65?local_m.xz:vec2(local_normal.x>local_normal.z?local_m.z:local_m.x,local_m.y);
	vec2 face_span=local_normal.y>.65?size_m.xz:vec2(local_normal.x>local_normal.z?size_m.z:size_m.x,size_m.y);
	float face_alignment=max(local_normal.x,max(local_normal.y,local_normal.z));
	vec3 piece_center=wp-local_axes*local_m;
	float piece_seed=object_space?hash(floor(size_m.xz*7.)):hash(floor(piece_center.xz*.67)+floor(piece_center.y*.67));
	float dist=length(VERTEX);
	float footprint=max(length(dFdx(p)),length(dFdy(p)));
	float closeup=(1.-smoothstep(5.,22.,dist))*(1.-smoothstep(.019,.075,footprint));
	float small_detail=1.-smoothstep(11.,38.,dist);
	// Pixel footprint in projected metres. An oblique pixel averages many
	// grains; let broad color survive there, not a screen-door pattern.
	float cos_eye=clamp(abs(dot(normalize(VIEW),NORMAL)),0.,1.);
	float resolved=(1.-smoothstep(.013,.056,footprint))*(.24+.76*smoothstep(.15,.58,cos_eye));
	float joint_resolved=1.-smoothstep(.018,.121,footprint);
	float upward=smoothstep(.65,.91,facing.y);
	float foot_band=(1.-smoothstep(.08,.88,max(0.,wp.y)))*(1.-smoothstep(.12,.62,n.y));
	// 8.7 m pooling/runoff, ~2.7 m mottling and finer near-field aggregate.
	// Offset the samples so construction seams don't inherit the same noise.
	vec4 broad=texture(masks,p*.115+vec2(.19,.07));
	vec4 med=texture(masks,p*.365+vec2(.43,.31));
	vec4 fine=texture(masks,p*.97+vec2(.14,.63));
	float body=broad.r-.5;
	float cloud=med.r-.5;
	float micro=(fine.b-.23)*closeup;
	float pore=smoothstep(.051,.241,.5-fine.g)*closeup;
	float stain=smoothstep(.55,.8,med.r)*smoothstep(.39,.71,broad.r);
	vec3 color=tint;
	float value=1.;
	float height=0.;
	float rough=.79;
	float metal=0.;
	float spec=.35;
	float glow=0.;
	float water=0.;

	// 0 paint & manufactured housewares, 9 mineral plaster. Keep large calm areas;
	// use thin runoff only on upright, non-door surfaces, not everywhere at y=0.
	if(kind==0.) {
		float panel=smoothstep(.89,2.91,max(size_m.x,max(size_m.y,size_m.z)))*(1.-smoothstep(.27,.66,n.y));
		float drain=smoothstep(.51,.74,texture(masks,p*vec2(.53,.124)+vec2(.08,.29)).r);
		float chalking=smoothstep(.71,3.3,wp.y)*smoothstep(.25,.7,broad.r);
		if(attached) { panel=0.; }
		// A coat ages in broad films and dries along the direction of the
		// panel; don't add pores to every prop or turn enamel into plaster.
		vec2 roll_uv=major_axis(face_metres,face_span)*vec2(.088,.49)+vec2(.62,piece_seed*.73);
		float roller=(texture(masks,roll_uv).r-.5)*panel;
		float chalk_film=chalking*panel*smoothstep(-.18,.22,body+.58*roller);
		float mineral_soft=.127+.139*panel*cool_pigment(tint);
		color=mix(soft_pigment(tint,mineral_soft),soft_pigment(tint,.348+.074*cool_pigment(tint)),.67*chalk_film+.11*panel);
		value=1.+.19*body+.092*cloud+.037*micro+.213*roller+.111*chalk_film-panel*(.109*foot_band*stain+.055*drain);
		height=(.00037*micro-.00024*pore)*(.71+.29*resolved);
		rough=.668+.122*cloud+.048*pore+.117*chalk_film;
		spec=.344-.063*chalk_film;
		if(!attached) { water=wet*.19*upward; }
	} else if(kind==1.) {
		// Precast short sections already have physical joints. Only long/tall
		// pours receive additional saw cuts; no duplicate two-metre grid.
		// Azure Square has modeled stone/brass paving joints. Identify the
		// exact finance() pour by both its scale and its instance center;
		// do not project a second joint grid across those physical inlays.
		vec3 panel_center=piece_center;
		float cast_plaza=(legacy_layout_details && all(lessThan(abs(size_m-vec3(27.,.069,16.)),vec3(.025))) &&
			all(lessThan(abs(panel_center-vec3(150.,-.019,14.)),vec3(.025))))?1.:0.;
		vec2 grid=p*.5+.5;
		vec2 edge=abs(fract(grid+.5)-.5);
		vec2 seams=smoothstep(vec2(2.43),vec2(4.17),size_m.xz)*(1.-cast_plaza);
		float sx=joint(edge.x,.009,footprint*.25)*seams.x;
		float sz=joint(edge.y,.009,footprint*.25)*seams.y;
		float line=max(sx,sz)*upward*joint_resolved;
		float short_pour=(1.-min(seams.x,seams.y))*(1.-cast_plaza);
		vec2 panel_origin=panel_center.xz;
		float unit_tone=(hash(floor(panel_origin*5.+.5))-.5)*short_pour*upward;
		// The crevice is already real: a muted grime lip follows that edge,
		// not a second painted line. Per-slab cure is visible from across the street.
		float rim_depth=max(0.,min(size_m.x*.5-abs(local_m.x),size_m.z*.5-abs(local_m.z)));
		float rim=upward*short_pour*(1.-smoothstep(.026,.119,rim_depth))*small_detail*joint_resolved;
		float edge_wash=rim*smoothstep(.25,.74,broad.r+.13*cloud);
		vec2 slab_id=vec2(seams.x>.75?floor(grid.x+.5):.5,seams.y>.75?floor(grid.y+.5):.5);
		float slab=(hash(slab_id)-.5)*max(seams.x,seams.y)*upward;
		float curb=1.-smoothstep(.022,.078,rim_depth);
		curb*=upward*closeup*(1.-smoothstep(.12,.35,wp.y))*(1.-cast_plaza);
		float split=(1.-broad.a)*smoothstep(.50,.80,med.g)*small_detail*joint_resolved;
		float aggregate=texture(masks,p*.071+vec2(.13,.41)).r-.5;
		color=mix(soft_pigment(tint,.21),soft_pigment(tint,.32),stain*.5);
		// Mineral dust/acquisition is broad; pores are readable at arm's
		// reach without giving a white crawl under low-angle storefront light.
		float cure=aggregate*.58+body*.42;
		// A real broom finish on a top face, not pepper on every face.
		// Seeded phase stops adjacent physical slabs repeating the same stroke.
		vec2 broom_uv=major_axis(face_metres,face_span)*vec2(.14,.63)+vec2(piece_seed*.67,.17+piece_seed);
		float broom=(texture(masks,broom_uv).r-.5)*upward*resolve_broom(footprint,cos_eye);
		float silt=smoothstep(.37,.75,broad.r+.13*aggregate)*smoothstep(.25,.69,med.r);
		color=mix(color,tint*vec3(1.01,.992,.96),silt*.17);
		value=1.022+.321*cure+.174*body+.088*cloud+.061*slab+.055*micro*resolved+.167*unit_tone-.036*pore*resolved-.078*line-.080*split-.106*silt-.059*edge_wash+.04*curb*resolved+.185*broom;
		height=(.00125*micro-.00071*pore+.00042*curb)*resolved-.00145*line-.00069*split+.00060*broom;
		rough=.856+.09*cloud+.049*cure-.047*line+.074*broom;
		spec=.28+.041*silt;
		water=wet*upward*(.21+.34*stain);
	} else if(kind==2.) {
		// 2 waxy foliage, subdued channels with a narrow branching vein.
		float vein=joint(abs(fract((p.x*.46+p.y)*16.+.23*cloud)-.5),.058,footprint*16.)*closeup;
		color=soft_pigment(tint,.12)*vec3(.97,1.,.94);
		value=.99+.22*body+.17*cloud+.065*vein;
		height=.00066*vein;
		rough=.73+.09*cloud;
		water=wet*.29;
	} else if(kind==3. || kind==5. || kind==6.) {
		// 3 running-bond brick at ~.255 x .088 m, 5 oiled wood ~.16 m
		// plank widths with long grain, 6 clay roof courses ~.34 x .28 m.
		bool wood=kind==5.;
		bool tile=kind==6.;
		float narrow_wood=wood?(1.-smoothstep(.31,.59,min(face_span.x,face_span.y)))*smoothstep(.43,.74,max(face_span.x,face_span.y))*smoothstep(.77,.97,face_alignment):0.;
		vec2 timber=major_axis(face_metres,face_span);
		vec2 wood_uv=mix(p,timber,narrow_wood);
		vec2 uv=wood?wood_uv*vec2(.5,6.15):(tile?p*vec2(2.93,3.54):p*vec2(3.92,11.36));
		float aa=footprint*(wood?6.15:(tile?3.54:11.36));
		uv.x+=floor(uv.y)*(wood?.417:.5);
		vec2 cell=floor(uv);
		float plate=hash(cell);
		vec2 q=fract(uv);
		vec2 edge=min(q,1.-q)*vec2(wood?6.:(tile?1.25:2.8),1.);
		float d=min(edge.x,edge.y);
		float line=joint(d+micro*.021*resolved,wood?.026:(tile?.053:.065),aa)*(1.-narrow_wood);
		float lip=joint(d,tile?.087:.106,aa)*small_detail*joint_resolved;
		float panel_fade=(1.-smoothstep(.025,.153,aa))*(1.-smoothstep(13.,42.,dist));
		color=soft_pigment(tint,wood?.094:(tile?.153:.139+.112*cool_pigment(tint)));
		value=1.+.217*body+.096*cloud+(plate-.5)*(wood?.218:(tile?.34:.31))*panel_fade*(1.-narrow_wood);
		if(wood) {
			vec2 kp=(q-vec2(.15+.65*plate,.49))*vec2(6.,1.);
			float bend=exp(-dot(kp,kp)*6.)*step(.67,plate)*panel_fade*(1.-narrow_wood);
			// Slats, beams and trim already have actual edges. Use one piece
			// seed and align the rings to the manufactured length, without
			// stamping a second floorboard construction pattern on top.
			float board_seed=mix(plate,piece_seed,narrow_wood);
			vec2 fibre_base=wood_uv*vec2(.144,2.23);
			vec2 fibre=fibre_base+vec2(.18*board_seed,.12*cloud+.12*bend+board_seed);
			vec4 grain=textureGrad(masks,fibre,dFdx(fibre_base),dFdy(fibre_base));
			float streaks=(grain.r-.5)*.425;
			float fibre_detail=(grain.b-.23)*.063*resolved;
			float burnish=smoothstep(.28,.77,grain.r);
			value+=(streaks+fibre_detail)*(.69+.31*small_detail)-.32*line-.104*bend+.022*micro*resolved+.047*burnish;
			color*=vec3(1.013+.048*burnish,.96+.056*board_seed,.895+.075*board_seed+.045*burnish);
			height=.00118*streaks*resolved-.00179*line;
			rough=.744-.162*burnish+.055*board_seed+.037*cloud;
			spec=.305+.068*burnish;
			water=wet*.29*smoothstep(.79,.98,n.y);
		} else if(tile) {
			float curve=sin(q.x*3.1415927)*panel_fade;
			float wash=texture(masks,vec2(p.x*.181,p.y*.063)+vec2(.73,.37)).r-.5;
			float dry_ridge=(1.-smoothstep(.16,.88,q.y))*panel_fade;
			float kiln=(wash*.62+(plate-.5)*panel_fade*.38);
			value+=.097*curve-.167*line-.071*lip+.059*micro*resolved-.044*pore*resolved+.259*kiln+.067*dry_ridge;
			color=mix(color,soft_pigment(tint,.315),smoothstep(-.058,.36,wash)*.62);
			height=.00343*curve+.00236*q.y*panel_fade-.0044*line;
			rough=.805+.093*cloud+.05*dry_ridge;
			spec=.305;
			water=wet*.56*smoothstep(.13,.76,facing.y);
		} else {
			float mortar=line*.62;
			float mineral=smoothstep(.51,.78,broad.r+.16*cloud)*(.31+.69*foot_band);
			vec3 mortar_tint=mix(vec3(.251,.234,.204),vec3(luma(tint)),.245);
			color=mix(color,mortar_tint,mortar);
			color=mix(color,soft_pigment(tint,.37),mineral*.61);
			float clay=(plate-.5)*panel_fade;
			value+=.064*micro*resolved-.052*pore*resolved-.079*lip-.127*line-.098*foot_band*stain+.108*mineral+.071*clay;
			height=.00103*micro*resolved-.00291*lip-.00191*line;
			rough=.866+.058*pore*resolved-.047*line;
			spec=.272;
			water=wet*.27;
		}
	} else if(kind==4. || kind==7.) {
		// 4 luminaires, 7 readable sign/panel faces. Do not dirty away highlights.
		color=soft_pigment(tint,kind==4.?.015:.05);
		value=1.+.055*body+.021*cloud;
		height=.00012*micro;
		rough=kind==4.?.33+.04*cloud:.54+.08*cloud;
		glow=kind==4.?.69+evening*1.89:.015+evening*1.28;
	} else if(kind==8. || kind==13.) {
		// 8 illuminated and 13 tinted opaque facade/prop glazing.
		float fresnel=pow(clamp(1.-abs(dot(VIEW,NORMAL)),0.,1.),3.);
		float sky=smoothstep(-.23,.51,(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL)).y);
		float streak=smoothstep(.59,.84,texture(masks,p*vec2(.63,.073)+.71).r)*small_detail;
		color=mix(tint,vec3(.2,.34,.43),.11+.23*sky+.15*fresnel);
		value=1.+.078*body-.046*streak;
		rough=.24+.09*streak+.055*cloud;
		spec=.54;
		if(kind==8.) {
			color=mix(color,vec3(.99,.545,.243),evening);
			glow=evening*.77;
		}
	} else if(kind==9.) {
		float base_wear=foot_band*(.32+.68*smoothstep(.32,.69,med.r));
		float runoff=smoothstep(.45,.76,texture(masks,p*vec2(.67,.131)+vec2(.16,.49)).r);
		float mineral=texture(masks,p*.064+vec2(.31,.79)).r-.5;
		float bleached=smoothstep(.92,4.9,wp.y)*smoothstep(-.19,.35,body);
		float trowel=texture(masks,p*vec2(.154,.212)+vec2(.28,.67)).r-.5;
		float lime_dry=bleached*smoothstep(-.14,.3,mineral*.51+body*.49);
		float cool_coat=cool_pigment(tint)*(1.-smoothstep(.3,.87,n.y));
		color=mix(soft_pigment(tint,.171+.138*cool_coat),soft_pigment(tint,.355+.077*cool_coat),lime_dry*.84);
		value=1.013+.269*body+.075*cloud+.286*mineral+.15*trowel-.175*base_wear-.057*runoff-.049*pore*resolved+.034*micro*resolved+.145*lime_dry;
		height=(.00073*micro-.00083*pore)*resolved;
		rough=.895+.065*cloud-.043*lime_dry+.038*trowel;
		spec=.27;
	} else if(kind==10.) {
		// 10 canvas/upholstery. Weave is close-only, no high-contrast pixel grain.
		vec2 weave=p*92.;
		float yarn=sin(weave.x*6.2831853)*sin(weave.y*6.2831853)*closeup*(1.-smoothstep(.002,.008,footprint));
		color=soft_pigment(tint,.10);
		value=1.+.23*body+.129*cloud+.034*yarn+.037*micro;
		height=.00015*yarn;
		rough=.84+.09*cloud;
		spec=.26;
	} else if(kind==11.) {
		// 11 coated sheet vs brushed/galvanized steel. Raw gray finishes
		// keep a tight directional finish, pigment still reads as paint.
		float cmax=max(tint.r,max(tint.g,tint.b));
		float cmin=min(tint.r,min(tint.g,tint.b));
		float bare=(1.-smoothstep(.12,.63,(cmax-cmin)/max(.035,cmax)))*smoothstep(.012,.106,luma(tint));
		vec2 stroke_uv=major_axis(face_metres,face_span)*vec2(.184,1.64)+vec2(.38,.41+piece_seed);
		vec4 brush=textureGrad(masks,stroke_uv,dFdx(stroke_uv),dFdy(stroke_uv));
		float strokes=(brush.r-.5)*(.61+.39*small_detail);
		float oxide=stain*(.28+.72*foot_band);
		color=mix(soft_pigment(tint,.13),soft_pigment(tint,.26),bare*.66);
		value=.995+.143*body+.085*cloud+(.111+.102*bare)*strokes-.091*oxide;
		height=.00032*strokes*resolved;
		rough=mix(.609,.438,bare)+(.068+.065*bare)*strokes+.088*oxide;
		metal=mix(.235,.586,bare);
		spec=.385+.062*bare;
	} else if(kind==12.) {
		// The construction finish below is universal. Optional traffic wear
		// for the original city is separate from material and road paint.
		float wheel=0.;
		float shoulder=0.;
		float bridge=0.;
		if(legacy_layout_details) {
			float islands=abs(wp.z);
			float sol_full=min(abs(abs(wp.x)-21.),abs(wp.z-25.));
			float sol=1.-smoothstep(27.5,32.8,abs(wp.x));
			float az=smoothstep(103.5,111.,wp.x);
			float azure_side=abs(abs(wp.x-150.)-30.);
			float across=mix(islands,min(islands,sol_full),sol);
			across=mix(across,min(across,azure_side),az);
			// Minimum distance blends at junctions; side road cues fade off the
			// end of each route and never appear as an artificial strip in lots.
			float car_park=smoothstep(47.,50.,size_m.x)*smoothstep(8.7,9.9,size_m.z)*(1.-smoothstep(10.6,11.6,size_m.z));
			float yard=(1.-smoothstep(6.2,7.,size_m.x))*smoothstep(26.,28.,size_m.z)*(1.-smoothstep(32.,39.,size_m.z));
			float lanes=(1.-max(car_park,yard))*(1.-smoothstep(4.35,6.4,across));
			bridge=smoothstep(42.5,46.6,wp.x)*(1.-smoothstep(101.9,106.2,wp.x));
			float line_a=band(across,1.12,.54);
			float line_b=band(across,2.73,.51);
			float across_x=mix(islands,min(islands,abs(wp.z-25.)),sol);
			float across_z=mix(min(abs(abs(wp.x)-21.),13.),azure_side,az);
			float along_x=smoothstep(-1.2,1.2,across_z-across_x);
			vec2 grain_uv=mix(p*vec2(.26,.074),p*vec2(.074,.26),along_x);
			float tread_break=smoothstep(.27,.76,texture(masks,grain_uv+vec2(.61,.34)).r);
			wheel=(line_a+line_b)*lanes*(.44+.56*tread_break);
			shoulder=band(across,mix(3.71,5.33,bridge),mix(.64,.65,bridge))*lanes;
		}
		float aggregate=texture(masks,p*.054+vec2(.31,.09)).r-.5;
		float binder=texture(masks,p*vec2(.195,.157)+vec2(.23,.61)).r-.5;
		// A few cut-and-filled utility repairs break the travel direction.
		// Keep edges soft at a distance; their center is old asphalt, not paint.
		vec2 bay_uv=p*vec2(.262,.331);
		vec2 bay_cell=floor(bay_uv);
		float reuse=hash(bay_cell+vec2(17.,31.));
		vec2 bay_off=(fract(bay_uv)-vec2(.56,.48))*vec2(1.+.57*reuse,1.25);
		float seam_extent=max(abs(bay_off.x),abs(bay_off.y));
		float service_patch=(1.-smoothstep(.298,.337+min(.04,footprint*.3),seam_extent))*smoothstep(.79,.92,reuse);
		service_patch*=smoothstep(.34,.65,broad.r+.13*aggregate)*(1.-bridge*.68);
		float grounded_repair=smoothstep(.51,.69,broad.r+.11*aggregate)*smoothstep(.39,.71,med.r);
		float repair=max(grounded_repair*.58,service_patch);
		float crack=(1.-broad.a)*smoothstep(.38,.76,med.r)*small_detail*joint_resolved;
		float dry_binder=smoothstep(-.21,.31,binder+.29*aggregate);
		color=mix(soft_pigment(tint,.44),vec3(.129,.121,.107),.05+.111*shoulder+.049*dry_binder);
		value=.908+.301*body+.242*aggregate+.079*cloud+.172*binder+.049*micro*resolved-.129*wheel+.061*shoulder-.188*repair-.142*crack;
		height=.00129*micro*resolved-.00089*crack-.00069*repair*joint_resolved;
		rough=.882+.081*cloud-.073*wheel-.049*repair+.071*dry_binder;
		spec=.27+.077*wheel;
		water=wet*(.24+.33*stain+.101*wheel+.075*repair)*upward;
	} else if(kind==14.) {
		// Trimmed central green in Azure; mottled grass and dry sand in Sol Bay.
		float coastal=legacy_layout_details?1.-smoothstep(34.,72.,wp.x):.5;
		float dryness=texture(masks,p*.062+vec2(.39,.61)).r-.5;
		float earth=smoothstep(.43,.76,broad.r+.15*cloud+.18*dryness);
		color=mix(soft_pigment(tint,.18),vec3(.135,.115,.069),earth*(.27+.17*coastal));
		value=1.013+.32*body+.13*cloud+.132*dryness+.108*micro-.061*pore;
		height=.0025*micro-.0013*pore;
		rough=.94-.061*earth;
		water=wet*.21;
	} else if(kind==15.) {
		// 15 thermoplastic markings: keep navigational contrast; chip locally.
		float flakes=smoothstep(.056,.249,.5-fine.g-.17*cloud)*closeup;
		color=soft_pigment(tint,.07);
		value=1.015+.089*body+.046*cloud-.18*flakes;
		height=-.00082*flakes;
		rough=.71+.11*cloud;
		water=wet*.25;
	} else if(kind==16.) {
		// 16 vehicle clearcoat. Matte underlying color at face-on, wide rim lobe.
		float rim=pow(clamp(1.-abs(dot(VIEW,NORMAL)),0.,1.),3.);
		color=soft_pigment(tint,.085)+vec3(.065,.097,.127)*rim;
		value=1.+.14*body+.06*cloud;
		rough=.31+.08*cloud;
		metal=.18;
		spec=.48;
		water=wet*.42*smoothstep(.38,.87,n.y);
	}

	// Screen-space scalar height gradient. Derivative/slope limits and pixel
	// footprint safely attenuate close details on glancing/distant surfaces.
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 u=cross(dy,NORMAL),v=cross(NORMAL,dx);
	float det=dot(dx,u);
	vec3 slope=(u*dFdx(height)+v*dFdy(height))*sign(det)/max(.000001,abs(det));
	bool mineral_finish=kind==1. || kind==3. || kind==5. || kind==6. || kind==9. || kind==12.;
	vec3 detail_slope=clamp(slope,vec3(-.24),vec3(.24));
	if(mineral_finish) {
		// Bound the tangent vector rather than each screen component. This
		// can’t form a view-rotating spec spike at a seam viewed edge-on.
		float limit=(kind==6. || kind==5.)?.165:.121;
		detail_slope=slope*min(1.,limit/max(length(slope),.0001));
		detail_slope*=smoothstep(.07,.4,cos_eye)*joint_resolved;
	}
	NORMAL=normalize(NORMAL-detail_slope*small_detail*(1.-water*.63));
	ALBEDO=color*clamp(value,.56,1.34)*(1.-.27*water);
	EMISSION=color*glow;
	METALLIC=metal;
	SPECULAR=spec;
	ROUGHNESS=mix(clamp(rough,.19,.99),.21,water);
}
