shader_type spatial;
render_mode cull_back, blend_mix, depth_draw_never;
uniform float evening;
uniform sampler2D masks : repeat_enable, filter_linear_mipmap;
varying vec2 pane_metres;

void vertex(){
	// The existing panes are thin, closed boxes. Keep the marks in physical
	// pane metres, including the long Z axis used by boat/vehicle side panes.
	vec3 span=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	vec3 local=VERTEX*span;
	if(span.x<span.z && span.x<span.y){
		pane_metres=local.zy;
	}else if(span.y<span.z){
		pane_metres=local.xz;
	}else{
		pane_metres=local.xy;
	}
}

void fragment(){
	// A closed pane must contribute once to the view, not once from each face.
	// Back-face culling retains a face from both sides of the window.
	vec3 n=faceforward(NORMAL,-VIEW,NORMAL);
	vec3 r=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,n);
	float incidence=clamp(abs(dot(n,VIEW)),0.,1.);
	float edge=pow(1.-incidence,5.);
	float interface_reflection=.039+.961*edge;
	float horizon=smoothstep(-.14,.47,r.y);
	float pinlight=(1.-smoothstep(.025,.21,abs(r.y-.073)))*smoothstep(.18,.71,interface_reflection);
	// Broad cleaning variation only. No faux rain droplets on interior cases.
	vec3 wear=texture(masks,pane_metres*vec2(.57,.17)+vec2(.29,.13)).rgb;
	float trace=smoothstep(.48,.79,wear.r+.065*wear.g);
	float day=1.-clamp(evening,0.,1.);
	vec3 reflected=mix(vec3(.058,.071,.085),vec3(.285,.378,.442),horizon);
	ALBEDO=mix(vec3(.081,.109,.122),vec3(.100,.125,.133),trace);
	EMISSION=reflected*mix(.16,.69,day)*mix(.47,1.,smoothstep(.045,.68,interface_reflection))
		+vec3(.063,.081,.095)*pinlight*day;
	ROUGHNESS=.168+.113*trace+.021*wear.b;
	SPECULAR=.25;
	ALPHA=.100+.029*trace+.31*interface_reflection+.024*horizon*day+.023*pinlight*day;
}
