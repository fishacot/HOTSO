extends Node3D
var route
var index=0
var direction=1
var actor
var nav=NavigationAgent3D.new()
var wait=0.
var age=0.
var talking=false
var pace=1.3
var title=""
var stopped=false
var seated=false
var start_point
var crowd
var steering=Vector3.ZERO
var decide=0.
var stride_delay=0.
var heading=Vector3.ZERO
func setup(town,i,model):
	route=town.route
	actor=model
	add_child(model)
	title=["Jules","Dot","Cleo","Sid","Mack","Fern","Kit","Sunny","Lou","Pip","Cal","Ash"][i]
	index=i%8
	position=route[index].lerp(route[(index+1)%8],.22 if i<8 else .73)
	if i%2==0:index=(index+1)%8
	else:direction=-1
	pace=1.13+.1*(i%5)
	add_child(nav)
	nav.path_desired_distance=.28
	nav.target_desired_distance=.3
	nav.radius=.31
	nav.path_postprocessing=NavigationPathQueryParameters3D.PATH_POSTPROCESSING_EDGECENTERED
	if i==10:
		position=Vector3(-10.4,0,-9.5)
		stopped=true
	if i==11:
		# Start in contact with the bench before the first visible frame.
		transform=town.seats[2]
		stopped=true
		seated=true
		actor.set_meta("hotso_seated_greeting",true)
		actor.anim.play("Sit",0.)
		actor.anim.advance(0.)
	start_point=position
	if i==0:position=Vector3(-2.2,0,-5.23)
	nav.target_position=route[index]

func walk(dt,p):
	# Hold a heading between navigation queries. Steer to the right when
	# another pedestrian approaches and brake for someone in the same lane.
	var far=position.distance_squared_to(p)>784.
	if actor.visible and position.distance_squared_to(p)>43.*43.:
		actor.visible=false
		actor.anim.active=false
	elif !actor.visible and position.distance_squared_to(p)<39.*39.:
		actor.visible=true
		actor.anim.active=true
	decide-=dt
	age+=dt
	wait-=dt
	var head=rotation.y
	var speed=0.
	if !seated and (talking or position.distance_to(p)<1.58):
		var diff=p-position
		head=atan2(diff.x,diff.z)
	elif !stopped and wait<=0 and age>.28:
		if nav.is_navigation_finished():
			index=posmod(index+direction,8)
			nav.target_position=route[index]
			wait=randf_range(.63,2.)
		else:
			if decide<=0. or heading.length_squared()<.02:
				decide=.135 if far else .064
				heading=nav.get_next_path_position()-position
				heading.y=0
				steering=Vector3.ZERO
				for other in crowd:
					if other==self:continue
					var sep=position-other.position
					var d=sep.length_squared()
					if d>1.94 or heading.dot(sep)>.01:continue
					var side=Vector3(heading.z,0,-heading.x).normalized()
					var amount=1.-smoothstep(.23,1.94,d)
					steering+=side*amount*.66+sep.normalized()*amount*.51
			var dir=(heading.normalized()+steering).limit_length(1.)
			head=atan2(dir.x,dir.z)
			var step=dir*pace*dt
			position+=step
			heading-=step
			speed=step.length()/dt
	var turn=absf(angle_difference(rotation.y,head))
	rotation.y=lerp_angle(rotation.y,head,min(1.,dt*7.))
	stride_delay+=dt
	if actor.visible and (!far or stride_delay>=.09):
		actor.motion(stride_delay,speed,turn,seated)
		stride_delay=0.
