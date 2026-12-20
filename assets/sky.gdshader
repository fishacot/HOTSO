shader_type sky;
uniform float overcast;
uniform float night=0.;
uniform float sunset=0.;
// Reduce the night background only. Directional moonlight and practicals
// are independent, and the additive moon disc, halo and stars stay unchanged.
const float NIGHT_SKY_BACKDROP=.88;

float hash(vec2 p){
	vec3 v=fract(p.xyx*.1031);
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float cloud_field(vec2 p){
	vec2 i=floor(p),a=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),a.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),a.x),a.y);
}
void sky(){
	float h=max(0.,EYEDIR.y);
	float weather=clamp(overcast,0.,1.);
	float fair=1.-smoothstep(0.,.68,weather);
	vec2 uv=EYEDIR.xz/(h+.172)*vec2(.94,1.22)+vec2(TIME*.0038,-TIME*.0013);
	float warp=cloud_field(uv*.63+vec2(4.,7.))-.5;
	vec2 cloud_uv=uv+warp*vec2(.76,-.58);
	float field=.71*cloud_field(cloud_uv)+.248*cloud_field(cloud_uv*2.19+2.4)
		+.042*cloud_field(cloud_uv*4.52-4.2);
	vec3 zenith=mix(mix(vec3(.042,.222,.485),vec3(.031,.186,.456),fair),mix(vec3(.137,.151,.345),vec3(.122,.146,.328),fair),sunset);
	// Peach concentrates toward the sun, not a uniform orange ring at dusk.
	vec2 light_az=LIGHT0_DIRECTION.xz/max(.001,length(LIGHT0_DIRECTION.xz));
	vec2 view_az=EYEDIR.xz/max(.001,length(EYEDIR.xz));
	float facing=smoothstep(-.38,.87,dot(light_az,view_az));
	vec3 dusk_horizon=mix(mix(vec3(.497,.457,.557),vec3(.446,.434,.535),fair),mix(vec3(1.08,.566,.363),vec3(1.092,.537,.331),fair),facing);
	vec3 horizon=mix(mix(vec3(.515,.696,.826),vec3(.502,.682,.822),fair),dusk_horizon,sunset);
	vec3 col=mix(horizon,zenith,pow(h,.49));
	col=mix(col,mix(mix(vec3(.072,.100,.166),vec3(.065,.086,.148),fair),mix(vec3(.005,.011,.038),vec3(.004,.010,.035),fair),pow(h,.42))*NIGHT_SKY_BACKDROP,night);
	float solar=distance(EYEDIR,LIGHT0_DIRECTION);
	float warm=(1.-smoothstep(.02,.36,night))*(1.-.94*weather);
	col+=vec3(2.47,2.18,1.74)*(1.-smoothstep(.016,.023,solar))*warm;
	col+=vec3(.54,.302,.141)*exp(-solar*(7.7-2.1*sunset))*warm;
	vec2 grid=EYEDIR.xz/(h+.26)*92.;
	float star=hash(floor(grid));
	float star_radius=length(fract(grid)-.5);
	// Align the moon with the directional light providing actual night shade;
	// keep both discs subdued during the sky's transition.
	float moon=solar;
	float clear_night=smoothstep(.34,.92,night)*(1.-.91*weather);
	col+=clear_night*(vec3(.72,.82,.94)*(1.-smoothstep(.029,.037,moon))
		+vec3(.100,.132,.208)*exp(-moon*12.)+
		step(.989,star)*smoothstep(.22,.42,h)*(1.-smoothstep(.038,.125,star_radius))*.55);
	float rain=smoothstep(.68,1.,weather);
	float coverage=smoothstep(.515-.165*weather,.698-.072*weather,field);
	// Rain closes some openings in the cloud deck without another noise octave.
	coverage=mix(coverage,1.,rain*.50*smoothstep(.075,.37,h));
	float horizon_fade=smoothstep(.037,.215,h);
	float thickness=smoothstep(.5,.83,field);
	float flank=smoothstep(.04,.84,1.-min(solar,1.));
	vec3 under0=mix(vec3(.504,.565,.624),mix(vec3(.386,.402,.49),vec3(.544,.362,.306),facing),sunset);
	vec3 under1=mix(vec3(.464,.535,.622),mix(vec3(.370,.395,.493),vec3(.534,.350,.300),facing),sunset);
	vec3 under=mix(under0,under1,fair);
	vec3 fleece0=mix(vec3(.857,.878,.841),mix(vec3(.660,.636,.704),vec3(1.02,.665,.465),facing),sunset);
	vec3 fleece1=mix(vec3(.854,.885,.889),mix(vec3(.635,.626,.700),vec3(1.025,.636,.427),facing),sunset);
	vec3 fleece=mix(fleece0,fleece1,fair);
	vec3 cloud=mix(under,fleece,(.30+.51*thickness)*(.72+.28*flank)*(1.-.64*weather));
	cloud=mix(cloud,vec3(.425,.481,.562),rain*(.50+.16*thickness));
	cloud=mix(cloud,mix(mix(vec3(.059,.077,.12),vec3(.049,.067,.111),fair),mix(vec3(.026,.038,.076),vec3(.023,.035,.070),fair),thickness)*NIGHT_SKY_BACKDROP,night);
	vec3 rain_base=mix(vec3(.531,.590,.655),vec3(.416,.474,.558),rain);
	vec3 marine_veil=mix(rain_base,mix(vec3(.067,.088,.133),vec3(.061,.080,.125),fair)*NIGHT_SKY_BACKDROP,night);
	col=mix(col,marine_veil,weather*(.36+.26*exp(-h*3.5)));
	COLOR=mix(col,cloud,coverage*horizon_fade*(.80+.20*weather));
}
