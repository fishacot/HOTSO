extends WorldEnvironment
var sun=DirectionalLight3D.new()
var clouds=0.
var phase=0.
var night=0.
var district
const PERIODS=["Afternoon","Golden hour","Night"]
# The districts are 150 m apart. Gradual marine perspective should separate
# their silhouettes without whitening storefronts, interiors or plaza routes.
const BAY_AIR_END=196.0

func _ready():
	var env=Environment.new()
	environment=env
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.radiance_size=Sky.RADIANCE_SIZE_32
	env.sky.sky_material=ShaderMaterial.new()
	env.sky.sky_material.shader=preload("res://assets/sky.gdshader")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.84
	env.ssao_enabled=true
	env.ssao_radius=.57
	env.ssao_intensity=1.59
	env.ssao_power=1.48
	env.ssao_light_affect=.49
	env.ssao_detail=.61
	env.ssao_sharpness=.55
	env.fog_enabled=true
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_end=BAY_AIR_END
	env.fog_depth_curve=1.13
	env.fog_sky_affect=.045
	env.glow_enabled=true
	env.glow_intensity=.248
	env.glow_bloom=.012
	env.glow_hdr_threshold=1.17
	add_child(sun)
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1=.32
	sun.directional_shadow_max_distance=44
	# Receiver offset suppresses self-shadow speckle on the coastal paving.
	# Keep the fitted cascades, penumbra, map size and shadow modes unchanged.
	sun.shadow_bias=.057
	sun.shadow_normal_bias=1.04
	sun.shadow_blur=1.28
	grade()

func grade():
	var dusk=smoothstep(0.,1.,phase)
	night=smoothstep(1.,2.,phase)
	var fire=dusk*(1.-night)
	var weather=clampf(clouds,0.,1.)
	# The established storm palette is a matched sky/sea pair. Keep it
	# unchanged once the cloud deck closes; refine the fair-weather key.
	var fair=1.-smoothstep(0.,.68,weather)
	var env=environment
	var sky=env.sky.sky_material
	sky.set_shader_parameter("night",night)
	sky.set_shader_parameter("sunset",fire)
	sky.set_shader_parameter("overcast",weather)

	# Low-angle golden light throws the long shadow; moonlight is cooler and
	# local practicals, not higher global exposure, pick out doors and kiosks.
	sun.rotation_degrees=Vector3(-43.+29.*dusk-29.*night,36.+22.*dusk,0.)
	var beam_base=Color("fff2df").lerp(Color("ffc18d"),dusk).lerp(Color("92aedb"),night)
	var beam_fair=Color("fff1dd").lerp(Color("ffc18a"),dusk).lerp(Color("95adda"),night)
	var beam=beam_base.lerp(beam_fair,fair)
	sun.light_color=beam.lerp(Color("d7e0ec"),.28*weather*(1.-.55*night))
	var key_base=lerpf(lerpf(1.72,1.49,dusk),.393,night)
	var key_fair=lerpf(lerpf(1.80,1.55,dusk),.344,night)
	sun.light_energy=lerpf(key_base,key_fair,fair)*(1.-weather*(.66-.13*night))
	var bounce_base=Color("b5c5d4").lerp(Color("a1adc6"),dusk).lerp(Color("879cbc"),night)
	var bounce_fair=Color("b5c6d8").lerp(Color("9faccc"),dusk).lerp(Color("8b9cba"),night)
	var bounce=bounce_base.lerp(bounce_fair,fair)
	env.ambient_light_color=bounce.lerp(Color("c3cad1"),.29*weather*(1.-.6*night))
	# Diffuse cloud bounce protects navigation without preserving hard sun rims.
	# Split cloud fill from the clear-sky key: dry shadows retain volume,
	# without trading away the brighter diffuse floor in wet weather.
	var fill_base=lerpf(lerpf(.414,.333,dusk),.248,night)
	var fill_fair=lerpf(lerpf(.380,.315,dusk),.218,night)
	env.ambient_light_energy=lerpf(fill_base,fill_fair,fair)+weather*(.051-.027*night)
	env.fog_depth_begin=lerpf(18.,12.,weather)
	# In depth mode this is a bounded alpha, not exponential density.
	env.fog_density=lerpf(lerpf(.188,.213,dusk),.168,night)+.087*weather
	var scatter_base=Color("acd2e3").lerp(Color("d0a896"),dusk).lerp(Color("43577a"),night)
	var scatter_fair=Color("b0cce0").lerp(Color("d6ab96"),dusk).lerp(Color("3b4d69"),night)
	env.fog_light_color=scatter_base.lerp(scatter_fair,fair).lerp(Color("9fabb9"),.43*weather*(1.-.7*night))
	env.fog_light_energy=lerpf(lerpf(lerpf(.71,.60,dusk),.41,night),lerpf(lerpf(.68,.59,dusk),.37,night),fair)
	env.fog_sky_affect=.045+.025*weather
	env.tonemap_exposure=1.+.015*fire+lerpf(.062,.047,fair)*night

	if district:
		district.lighting(lerpf(.55*dusk,1.,night))
