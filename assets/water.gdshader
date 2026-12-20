shader_type spatial;
uniform float dusk;
uniform float rain_amount=0.;
uniform vec4 wake;
uniform float power=0.;
uniform float beam=1.;
// x/z center, then x/z half extents in metres. Keep deep-water appearance
// for custom coasts by turning off the shelf tint until these are authored.
uniform vec4 shore_sol=vec4(0.,1.,46.,45.);
uniform vec4 shore_azure=vec4(150.,1.,46.,45.);
uniform bool shore_shelf_enabled=true;
varying vec3 pos;

void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	// Unchanged surface displacement: only the visible finish below is reworked.
	VERTEX.y+=.055*sin(pos.z*1.5+TIME*1.8)+.035*sin(pos.x*1.25+pos.z*.73-TIME);
}

float ripple_visibility(float phase_per_pixel){
	// Attenuate before a periodic ripple becomes subpixel and sparkles.
	return 1.-smoothstep(.85,2.65,phase_per_pixel);
}

// Integral of the symmetric crest profile, used to retain coverage instead
// of broadening the wake when a foamy edge becomes smaller than a pixel.
float wake_profile_integral(float x,float inner,float outer){
	float u=clamp((abs(x)-inner)/(outer-inner),0.,1.);
	float area=min(abs(x),inner)+(outer-inner)*(u-u*u*u*(1.-.5*u));
	return sign(x)*area;
}

float wake_profile(float x,float inner,float outer,float footprint){
	if(footprint<.075){
		return 1.-smoothstep(inner,outer,abs(x));
	}
	float h=footprint*.5;
	return clamp((wake_profile_integral(x+h,inner,outer)-wake_profile_integral(x-h,inner,outer))/footprint,0.,1.);
}

// Shelf tint follows the authored island boundaries, not the position of
// the camera. Only color changes here; water height and navigable bounds do not.
float shoreline_distance(vec2 q){
	// The shipped aligned islands use the original expression and metric.
	if(shore_sol.y==shore_azure.y && all(equal(shore_sol.zw,shore_azure.zw))){
		vec2 nearest=vec2(min(abs(q.x-shore_sol.x),abs(q.x-shore_azure.x)),abs(q.y-shore_sol.y));
		return length(max(nearest-shore_sol.zw,vec2(0.)));
	}
	vec2 sol_delta=max(abs(q-shore_sol.xy)-shore_sol.zw,vec2(0.));
	vec2 azure_delta=max(abs(q-shore_azure.xy)-shore_azure.zw,vec2(0.));
	return sqrt(min(dot(sol_delta,sol_delta),dot(azure_delta,azure_delta)));
}

vec2 ripple_cell(vec2 q){
	vec2 cell=floor(q);
	return fract(sin(vec2(dot(cell,vec2(233.1,27.9)),dot(cell,vec2(17.7,216.4))))*23351.451);
}

vec2 rain_ring(vec2 world_xz,float fade){
	vec2 tile=world_xz*1.78;
	vec2 seed=ripple_cell(tile);
	float life=fract(TIME*(.62+.31*seed.y)+seed.x);
	vec2 local=fract(tile)-mix(vec2(.30),vec2(.70),seed);
	float radius=length(local);
	float delta=radius-mix(.014,.246,life);
	float visibility=1.-smoothstep(.021,.094,max(fwidth(tile.x),fwidth(tile.y)));
	float weight=sin(life*3.14159265)*(1.-smoothstep(.013,.049,abs(delta)))*fade*visibility;
	return local/max(radius,.014)*(sin(delta*117.)*weight*.020);
}

void fragment(){
	vec2 q=pos.xz;
	float p1=dot(q,vec2(1.64,3.61))+.68*sin(q.x*.76+q.y*.29+TIME*.21)+TIME*1.35;
	float p2=dot(q,vec2(-4.11,1.52))+.59*sin(q.y*.79-q.x*.34-TIME*.19)-TIME*1.14;
	float p3=dot(q,vec2(.91,-7.37))+.51*sin(q.x*1.23+q.y*.17)+TIME*1.71;
	float f1=ripple_visibility(fwidth(p1));
	float f2=ripple_visibility(fwidth(p2));
	float f3=ripple_visibility(fwidth(p3));
	float a=sin(p1)*f1;
	float b=sin(p2)*f2;
	float c=sin(p3)*f3;
	float distance_m=length(VERTEX);
	float fade=1.-smoothstep(17.,77.,distance_m);
	float rain=clamp(rain_amount,0.,1.);
	// The long displacement stays authored. Filter its visual normal slopes
	// too; unfiltered long waves used to shimmer after the shorter swells faded.
	float mean_a=q.x*1.25+q.y*.73-TIME;
	float mean_b=q.y*1.5+TIME*1.8;
	float mean_fade_a=ripple_visibility(fwidth(mean_a));
	float mean_fade_b=ripple_visibility(fwidth(mean_b));
	vec2 mean=vec2(.013,.009)*cos(mean_a)*mean_fade_a
		+vec2(0.,.022)*cos(mean_b)*mean_fade_b;
	vec2 swell=vec2(.019,.049)*a+vec2(-.030,.013)*b+vec2(.004,-.014)*c;
	vec2 slope=mean+swell*fade*(1.-rain*.27);
	if(rain>.01 && distance_m<23.){
		slope+=rain_ring(q,1.-smoothstep(7.,22.,distance_m))*rain;
	}
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(slope.x,0.,slope.y));
	float horizon=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float shelf=shore_shelf_enabled?1.-smoothstep(2.1,24.,shoreline_distance(q)):0.;
	float currents=.48+.118*sin(dot(q,vec2(.107,.156)))+.086*sin(q.y*.231+q.x*.047-TIME*.096);
	// Modulate broken groups of small crests, not a repeating field of bright dots.
	float groups=.48+.52*smoothstep(-.63,.67,sin(dot(q,vec2(.37,.29)))+.48*sin(q.x*.43-q.y*.23));
	float crest=smoothstep(.76,1.28,.58*a+.46*b+.23*c)*groups*fade*(1.-rain*.48);
	float dark=clamp(dusk,0.,1.);
	vec3 near_tint=mix(vec3(.026,.145,.125),vec3(.034,.132,.127),dark);
	vec3 open_tint=mix(vec3(.014,.061,.092),vec3(.017,.050,.080),dark);
	vec3 base=mix(open_tint,near_tint,shelf*(.74-.48*horizon));
	base*=.94+.13*currents;
	base=mix(base,vec3(.037,.087,.108),rain*(.24+.17*horizon));
	ALBEDO=base+vec3(.032,.063,.064)*crest*(1.-.53*dark);
	// Unresolvable microfacets become a soft reflection, not a row of sparks.
	float unresolved=.46*(1.-mean_fade_a)+.54*(1.-mean_fade_b);
	ROUGHNESS=.238+.077*currents+.049*(1.-fade)+.105*rain+.027*unresolved;
	SPECULAR=.43-.14*rain;
	METALLIC=0.;
	EMISSION=vec3(.014,.037,.052)*(.15+.21*horizon)*(1.-.61*dark);
	// Aerial transfer at genuinely low viewing angles, independent of ripple
	// normals. Keep near water, the energized wake and true night unchanged.
	if(!OUTPUT_IS_SRGB){
		float view_slope=abs((mat3(INV_VIEW_MATRIX)*VIEW).y);
		float aerial=smoothstep(42.,135.,distance_m)*(1.-smoothstep(.014,.079,view_slope));
		aerial*=1.-smoothstep(.26,.90,dark);
		if(power>.01){
			float wake_distance=length(q-wake.xy)/max(beam,.001);
			aerial*=smoothstep(15.,24.,wake_distance);
		}
		vec3 maritime_light=mix(vec3(.115,.151,.187),vec3(.145,.173,.200),rain);
		EMISSION+=maritime_light*aerial;
	}
	if(power>.01){
		vec2 delta=(q-wake.xy)/max(beam,.001);
		float aft=-dot(delta,wake.zw);
		float lateral=abs(dot(delta,vec2(-wake.w,wake.z)));
		float track=lateral-.68-.238*aft;
		float wave=.10*a+.08*b+.06*c;
		float width=.30+max(aft,0.)*.036;
		float crest_track=track+wave;
		float ridge=wake_profile(crest_track,.055,width+.04,fwidth(crest_track));
		float fray=smoothstep(-.54,.53,.45*a+.4*b+.33*c);
		float foam=ridge*(.43+.28*fray)*smoothstep(-1.7,.37,aft);
		float signed_lateral=dot(delta,vec2(-wake.w,wake.z));
		float strip=wake_profile(signed_lateral,.14,1.30,fwidth(signed_lateral));
		foam+=smoothstep(1.84,3.18,aft)*strip*(.26+.23*fray);
		foam=clamp(foam*power*(1.-smoothstep(3.,13.,aft)),0.,1.);
		vec3 foam_tint=mix(vec3(.50,.63,.62),vec3(.32,.41,.47),dark);
		foam_tint=mix(foam_tint,vec3(.38,.46,.49),rain*.37);
		ALBEDO=mix(ALBEDO,foam_tint,foam);
		// Tiny night scattering preserves the edge of the churning wake without
		// a daylight-white strip or relying on sunset exposure.
		EMISSION+=foam*dark*vec3(.006,.013,.019);
		ROUGHNESS=mix(ROUGHNESS,.71,foam);
	}
}
