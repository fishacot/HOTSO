extends Node3D
const SKIN=["e8a47a","975642","633c35","f3be96","bc7552"]
const TOP=["e45032","167b79","d49b28","664583","4a7db4","353444","d77b86"]
const HAIR=["422b27","261e28","b05331","e6b360","c2b7a4"]
const LEG=["354860","543f42","466870","414038","262837"]
const ACC=["ffedba","eca731","f7dab0","f28b57","91ceb3"]
@onready var anim:AnimationPlayer=$Rig.find_child("AnimationPlayer",true,false)
var hold=0.0
var blink_clock=randf_range(.9,4.5)
@onready var rig:Skeleton3D=$Rig.find_child("Skeleton3D",true,false)
@onready var eyes=rig.find_bone("eyes")
var paint=ShaderMaterial.new()

func _ready():
	paint.shader=preload("res://assets/cast.gdshader")
	for key in anim.get_animation_list():
		if key!="Reach":
			anim.get_animation(key).loop_mode=Animation.LOOP_LINEAR
	dress([0,0,0,0,0,0])
	anim.play("Idle")
	anim.seek(randf()*anim.get_animation("Idle").length)

func dress(p):
	var colors=PackedColorArray()
	for hex in [SKIN[p[0]],HAIR[p[2]],TOP[p[1]],LEG[p[3]],ACC[p[3]],"1b1b23","fff9f0","ebe5d9","eab64e","b9503c","3d6676","382f2a","a93226"]:
		colors.append(Color(hex))
	if p.size()>7:colors[7]=Color(["fff8e9","ff6747","69ffe0","ffca4c"][p[7]])
	colors[9]=colors[0].lerp(Color("ad3929"),.45)
	colors[11]=colors[1].darkened(.55)
	colors[12]=colors[2].darkened(.4)
	paint.set_shader_parameter("swatch",colors)
	for part in $Rig.find_children("*","MeshInstance3D",true,false):
		if part.name.begins_with("Profile"):
			part.visible=part.name=="Profile"+str(p[5])
		if part.name=="HighTops":part.visible=p.size()>7 and p[7] in [1,3]
		if part.name=="Jacket":part.visible=p.size()>6 and p[6]==1
		if part.name.begins_with("Style"):
			part.visible=part.name=="Style"+str(p[4])
		if part.name.begins_with("Face"):
			part.visible=part.name=="Face"+str(p[5])
		if part.name=="Tailoring":
			part.visibility_range_end=12.
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif part.name.begins_with("Face"):
			part.visibility_range_end=24.
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.material_override=paint

func blink(dt):
	blink_clock-=dt
	if blink_clock<.21:
		var opening=clampf(absf(blink_clock-.105)*10.,.03,1.)
		rig.set_bone_pose_scale(eyes,Vector3(1.,opening,1.))
		if blink_clock<=0:blink_clock=randf_range(2.4,6.1)

func act():
	# A stationary seated greeting must not replace the bench-supported pose.
	if get_meta("hotso_seated_greeting",false):return
	hold=maxf(.1,anim.get_animation("Reach").length-.09)
	anim.speed_scale=1.
	anim.play("Reach",.12)

func motion(delta,speed,turn,sitting=false):
	blink(delta)
	hold-=delta
	if hold>0:return
	# Separate entry and exit speeds so small physics variations do not
	# repeatedly restart Walk/Run blends at a threshold.
	var moving=speed>(.10 if anim.current_animation in ["Walk","Run"] else .18)
	var running=speed>(3.40 if anim.current_animation=="Run" else 3.78)
	var clip="Sit" if sitting else ("Run" if running else ("Walk" if moving else ("Turn" if turn>.36 else "Idle")))
	if clip!=anim.current_animation:
		var prior=anim.current_animation
		var gait=prior in ["Walk","Run"] and clip in ["Walk","Run"]
		var phase=anim.current_animation_position/anim.current_animation_length if gait else 0.
		var blend=.36 if "Sit" in [clip,prior] else (.14 if gait else .21)
		anim.play(clip,blend)
		if gait:anim.seek(phase*anim.get_animation(clip).length)
	anim.speed_scale=clampf(speed/1.38,.67,1.83) if clip=="Walk" else (clampf(speed/(2.69*30./20.),.76,1.58) if clip=="Run" else 1.0)
