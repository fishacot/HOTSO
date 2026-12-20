shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
varying float density;

void vertex(){
	density=INSTANCE_CUSTOM.a;
}

void fragment(){
	// Compact radial contact with no uniform square middle. The existing
	// authored footprint and weight remain in charge, including moving actors.
	vec2 p=(UV-.5)*2.;
	float r2=dot(p,p);
	float r=sqrt(r2);
	float edge=max(abs(p.x),abs(p.y));
	float penumbra=(1.-smoothstep(.57,.99,r))*(1.-smoothstep(.70,1.,edge));
	float near_contact=.56*exp2(-4.1*r2);
	float soft_contact=.37*exp2(-2.2*r2);
	ALBEDO=vec3(.031,.031,.033);
	ALPHA=clamp(density,0.,1.)*(near_contact+soft_contact)*penumbra;
}
