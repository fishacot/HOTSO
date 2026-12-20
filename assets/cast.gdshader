shader_type spatial;

uniform vec4 swatch[13];
varying flat float slot;
varying flat vec3 dye;
varying vec3 cast_form;

void vertex(){
	int i=clamp(int(floor(UV2.x*16.)),0,12);
	slot=float(i);
	dye=swatch[i].rgb;
	// Imported meshes share the original cast coordinate scale. Broad form
	// masks use model coordinates; the palette stays driven solely by UV2.
	cast_form=VERTEX;
}

// One cycle in fewer than two pixels is unresolved. Fade before that limit.
// Footprints use the unwrapped phase; using fract here would alias at seams.
float resolved(float cycles_per_pixel){
	return 1.0-smoothstep(0.22,0.48,cycles_per_pixel);
}

float thread(float phase,float footprint){
	return sin(6.2831853*phase)*resolved(footprint);
}

float edge_band(float v,float footprint,float lo,float hi){
	float aa=0.65*footprint;
	return (smoothstep(lo-aa,lo+0.012+aa,v)-smoothstep(hi-0.012-aa,hi+aa,v))
		* (1.0-smoothstep(0.045,0.14,aa));
}

void fragment(){
	// Capture derivatives once on all fragments before choosing a finish.
	vec2 uv=UV;
	vec2 px=fwidth(uv);
	float end_dist=min(uv.y,1.0-uv.y);
	float facing=clamp(abs(dot(normalize(VIEW),normalize(NORMAL))),0.0,1.0);
	float peak=max(dye.r,max(dye.g,dye.b));
	float dark_fabric=1.0-smoothstep(0.10,0.28,peak);
	vec3 pigment=dye;
	float matte=0.76;
	float reflectance=0.19;
	float metal=0.0;

	if(slot==0.0 || slot==9.0){
		// Skin: keep the low-amplitude existing pose envelope; matte soft finish,
		// no new cranial or jaw masks that would shift under a seated bend.
		// Front is +Z in the existing modular local mesh. Lips and ear inlays
		// keep their existing swatches; this only models the skin under them.
		float cheek_x=smoothstep(0.047,0.090,abs(cast_form.x))*(1.0-smoothstep(0.143,0.199,abs(cast_form.x)));
		float cheek_y=smoothstep(1.455,1.506,cast_form.y)*(1.0-smoothstep(1.575,1.629,cast_form.y));
		float cheeks=cheek_x*cheek_y*smoothstep(0.120,0.190,cast_form.z)*(slot==0.0?1.0:0.0);
		float tonal_half=thread(0.73*uv.y+0.11,0.73*px.y);
		pigment*=1.0+0.016*tonal_half+0.058*cheeks+0.054*dark_fabric;
		pigment*=mix(vec3(1.0),vec3(1.015,0.990,0.980),cheeks);
		matte=0.849+0.015*tonal_half-0.025*cheeks;
		reflectance=slot==0.0?0.17:0.15;
	}else if(slot==1.0 || slot==11.0){
		// The sculpted shape supplies the clumps. Only hair carries a broad
		// combing rhythm, and the darkest options retain reflected colour.
		float lock=thread(3.0*uv.x+0.18*sin(6.2831853*uv.y),3.0*px.x+1.14*px.y);
		float grain=thread(13.0*uv.x+0.20*sin(6.2831853*uv.y),13.0*px.x+1.3*px.y);
		float hair=slot==1.0?1.0:0.0;
		pigment*=1.0+(0.057*lock+0.016*grain)*hair+0.094*dark_fabric*hair;
		matte=0.78-(0.029*lock+0.013*grain)*hair;
		reflectance=0.15;
	}else if(slot==2.0 || slot==3.0 || slot==4.0 || slot==10.0 || slot==12.0){
		// Cloth: knit for tops and bound edges, diagonal twill for denim;
		// avoid the old universal checker weave and face-on bright stitch.
		bool twill=slot==3.0 || slot==10.0;
		bool trim=slot==4.0;
		float fold=thread(1.35*uv.y+0.17*sin(6.2831853*uv.x),1.35*px.y+1.07*px.x);
		float diagonal=thread(18.0*uv.x+11.0*uv.y,18.0*px.x+11.0*px.y);
		float knit=thread(11.0*uv.x,11.0*px.x)*(0.77+0.23*thread(19.0*uv.y,19.0*px.y));
		float weave=twill?diagonal:knit;
		float binding=edge_band(end_dist,px.y,0.024,0.093);
		float strand=thread(23.0*uv.x,23.0*px.x);
		float stitch=binding*(0.33+0.20*strand);
		float hem=twill?0.058:(trim?0.049:0.075);
		// Material-scale drape and wear remain after microscopic stitches fade:
		// cotton reads broad at the shoulder, denim lightens only at worn knees.
		float knee=smoothstep(0.27,0.43,cast_form.y)*(1.0-smoothstep(0.55,0.74,cast_form.y));
		float knee_front=0.37+0.63*smoothstep(0.015,0.08,cast_form.z);
		float shoulder=smoothstep(1.09,1.235,cast_form.y)*(1.0-smoothstep(1.285,1.373,cast_form.y));
		float gathered=smoothstep(0.856,0.946,cast_form.y)*(1.0-smoothstep(0.999,1.145,cast_form.y));
		float top=slot==2.0 || slot==12.0?1.0:0.0;
		float broad=twill ? (0.13*knee*knee_front) : top*(0.077*shoulder-0.070*gathered);
		float threads=twill?0.018:0.012;
		pigment*=1.0-hem*binding+(twill?0.038:0.028)*fold+threads*weave+broad+0.193*dark_fabric;
		pigment+=pigment*(trim?0.041:0.047)*stitch;
		matte=(twill?0.945:0.911)+(trim?0.034:0.018)*binding+0.014*weave;
		reflectance=twill?0.13:0.145;
	}else if(slot==5.0){ // Pupil/frames retain their finish; shoe upper is coated fabric.
		float shoe=1.0-smoothstep(0.285,0.43,cast_form.y);
		float finish=thread(9.0*uv.x+4.0*uv.y,9.0*px.x+4.0*px.y);
		float panel=thread(1.15*uv.y+0.12*sin(6.2831853*uv.x),1.15*px.y+0.76*px.x);
		float join=edge_band(end_dist,px.y,0.02,0.075);
		pigment*=1.0+(0.168+0.024*finish+0.043*panel-0.043*join)*shoe;
		matte=mix(0.75-0.043*facing,0.81+0.025*finish,shoe);
		reflectance=mix(0.18,0.175,shoe);
	}else if(slot==6.0){ // Laces need a diffuse finish, sclera stay optically softer.
		float shoe=1.0-smoothstep(0.285,0.43,cast_form.y);
		matte=mix(0.56,0.87,shoe);
		reflectance=mix(0.20,0.14,shoe);
	}else if(slot==7.0){ // Keep the owner-selected outsole colour, deepen the molded join.
		float molding=edge_band(end_dist,px.y,0.014,0.116);
		float rubber=thread(uv.y*1.25,px.y*1.25);
		pigment*=1.0-0.109*molding+0.015*rubber;
		matte=0.957+0.021*molding;
		reflectance=0.13;
	}else if(slot==8.0){ // Earring, clasp and zip: satin brass, not a neon spark.
		float brush=thread(12.0*uv.x+uv.y*2.0,12.0*px.x+2.0*px.y);
		pigment*=1.0+0.011*brush;
		metal=0.46;
		matte=0.49+0.018*brush;
		reflectance=0.39;
	}

	ALBEDO=pigment;
	ROUGHNESS=matte;
	SPECULAR=reflectance;
	METALLIC=metal;
}
