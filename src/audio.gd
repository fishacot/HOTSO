extends Node
# Eight beats, all six loops begin on the same mix buffer.
const RATE=16000
const notes=[329.63,392.,440.,493.88,587.33,659.26,783.99,880.]
var stems=[]
var sources=[]
var ambience=[]
var birds=[]
var crickets=[]
var click
var step
var active=[true,true,true,true,true,true]

func render_voice(id):
	var wav=AudioStreamWAV.new()
	var data=PackedByteArray()
	var frames=RATE*4 if id<6 else int(RATE*.37)
	data.resize(frames*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=93933
	var prev=0.
	for i in frames:
		var t=i/float(RATE)
		var n=int(t*4.)
		var u=fmod(t,.25)
		var v=0.
		var rnd=rng.randf_range(-1.,1.)
		match id:
			0:
				var f=notes[[1,3,5,3,2,1,0,3,4,6,3,2,1,2,0,1][n]]
				v=(sin(TAU*u*f)+.36*sin(TAU*u*f*2.003))*exp(-u*17.)*.42
				if n%4==1:v*=.12
			1:
				u=fmod(t,.5)
				var f=[82.41,82.41,98.,123.47,73.42,73.42,65.41,98.][n>>1]
				v=.59*(sin(TAU*u*f)+.21*sin(TAU*u*f*2))*exp(-u*5.)
			2:
				v=(rnd-prev)*exp(-u*48.)*(.31 if n%2 else .16)
			3:
				u=fmod(t,.5)
				v=.87*sin(TAU*(52*u+1.55*(1-exp(-u*35))))*exp(-u*12.)
			4:
				if n%4==2:v=(rnd*.52+.26*sin(TAU*191*u))*exp(-u*20.)
			5:
				u=fmod(t,1.)
				for f in [[329.63,392.,493.88],[392.,493.88,587.33],[293.66,369.99,440.],[261.63,329.63,392.]][n>>2]:
					v+=.16*sin(TAU*f*u)*sin(PI*u)
			6:
				v=.62*exp(-t*9.)*sin(TAU*t*(659.26 if t<.115 else 987.77))
			7:
				v=(rnd*.24+sin(t*527)*.35)*exp(-t*35.)
		prev=rnd
		data.encode_s16(2*i,int(v*28000*min(1.,u*600.)*min(1.,(frames-i)*.01)))
	wav.data=data
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=RATE
	if id<6:
		wav.loop_end=frames
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	return wav

func sound(id,db):
	var a=AudioStreamPlayer.new()
	a.stream=render_voice(id)
	a.volume_db=db
	add_child(a)
	return a

func prepare():
	click=sound(6,-11)
	step=sound(7,-15)
	
	for p in [Vector3(-11,3,10),Vector3(14,3,27),Vector3(22,2,-12),Vector3(-27,3,-8),Vector3(149,3,8),Vector3(116,3,0),Vector3(-42,3,2)]:
		emitter("leaves",p,-21,25)
		birds.append(emitter("sparrows",p,-23,27))
		crickets.append(emitter("crickets",p-Vector3.UP,-70,23))
	for p in [Vector3(1,5,-7),Vector3(12,2,-13),Vector3(31,3,-7),Vector3(32,3,13)]:
		emitter("fan",p,-23,11)

func emitter(label,pos,db,radius):
	var stream=load("res://assets/ambience/"+label+".wav")
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=int(stream.get_length()*stream.mix_rate)
	var source=AudioStreamPlayer3D.new()
	add_child(source)
	source.stream=stream
	source.position=pos
	source.unit_size=4.
	source.max_distance=radius
	source.volume_db=db
	source.pitch_scale=randf_range(.87,1.09)
	source.play(randf()*stream.get_length())
	ambience.append(source)
	return source

func outdoor(gain):
	for a in birds:a.volume_db=linear_to_db(maxf(.0001,.083*(1.-gain)))
	for a in crickets:a.volume_db=linear_to_db(maxf(.0001,.052*gain))

func silence():
	for a in stems+sources+ambience+[click,step]:
		a.stop()
		a.stream=null

