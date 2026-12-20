extends "res://src/facade.gd"
func window(x,w,low,hi,house):
	var h=hi-low
	var y=(hi+low)/2
	var ob=panel(self,Vector3.ZERO,Vector3(w,h,.025),glass)
	ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ob.transform=origin.translated_local(Vector3(x,y,0))
	collide(ob.transform,Vector3(w,h,.16))
	for s in [-1,1]:
		box(x+s*w*.5,y,0,.125,h+.1,.29,chalk)
		box(x,y+s*h*.5,0,w+.17,.126,.33,chalk)
		if house:
			box(x+s*(w/2+.28),y,.17,.415,h+.17,.109,teal)
			for i in 8:box(x+s*(w/2+.28),low+.06+i*h/8,.245,.355,.059,.065,ink)
	box(x,y,0,.067,h,.15,cream if house else ink)
	box(x,hi-.38,0,w,.06,.14,cream if house else ink)
	for s in [-1,1]:
		box(x+s*(w*.5-.1),y,.061,.042,h,.063,ink)
		box(x,y+s*(h*.5-.102),.071,w-.19,.037,.072,ink)
		if house:
			box(x+s*(w*.5-.168),y,-.133,.265,h,.134,"f2cd90",false,9)
			for j in 3:box(x+s*(w*.5-.243)+j*.076,y,-.063,.029,h,.025,"d6ab74")
	box(x,low-.08,.103,w+.32,.12,.51,stone)

func high_window(x,y,z,w):
	box(x,y,z,w+.31,1.99,.12,cream)
	var lit=posmod(int(absf(x*10+y*3+origin.origin.z)),3)!=0
	box(x,y,z+.086,w,1.76,.11,"344456",false,8 if lit else 0)
	box(x,y+.47,z+.161,w,.69,.045,"526879",false,8 if lit else 0)
	small=true
	for i in (4 if lit else 7):box(x,y+.82-i*.074,z+.204,w-.075,.046,.036,stone)
	box(x,y+1.05,z+.096,w+.456,.207,.286,cream)
	small=false
	box(x,y+.146,z+.181,w,.067,.066,chalk)
	box(x,y,z+.18,.091,1.79,.086,chalk)
	box(x,y-.976,z+.109,w+.52,.168,.34,stone)

func building(id,label,kind,x,z,yaw,w,d,h,c,trim,upper=false):
	module(x,z,yaw)
	var home=kind=="house"
	var modern=id in [6,8,14,15]
	var works=kind in ["garage","freight","depot"]
	var a=w/2.
	var top=3.21
	sites.append([label,kind,origin,w,d])
	var wallfx=9 if home or works or id in [11,12,13] else 3
	box(0,h/2,-d,w,h,.34,c,true,wallfx)
	for s in [-1,1]:
		box(s*a,h/2,-d/2,.29,h,d,c,true,wallfx)
		box(s*(a-.04),h/2,.019,.31,h,.39,cream if !works else trim)
		box(s*(a+.18),.26,-d/2,.14,.51,d,stone)
		cyl(s*(a+.223),h*.48,-.38,.143,h*.96,steel)
		for j in 3:cyl(s*(a+.223),.42+j*1.23,-.38,.173,.092,ink)
		for j in 2:
			origin=base.translated_local(Vector3(s*a,0,-d*(.33+.36*j)))*Transform3D(Basis(Vector3.UP,s*PI/2),Vector3.ZERO)
			high_window(0,1.89,.115,1.74)
			if upper:high_window(0,4.99,.115,1.74)
		origin=base
	box(0,top+.1,-d/2,w,.15,d,chalk)
	box(0,(h+2.39)/2,0,w,h-2.39,.31,c,true,wallfx)
	var low=.925 if home else .51
	for s in [-1,1]:
		var mid=(a+.92)/2
		var span=(a-.94)*(.5 if home and !modern else .84)
		if works and s==1:
			box(mid,1.21,.04,a-.9,2.42,.34,steel,true)
			for i in 12:box(mid,.1+.21*i,.23,a-1.08,.049,.069,stone)
			for j in 3:box(mid+(j-1)*(a-1.35)*.31,1.89,.281,(a-1.44)*.27,.326,.04,pane)
		else:
			box(mid*s,low*.5,0,a-.91,low,.317,c,true,wallfx)
			var fill=(a-.91-span)/2
			for edge in [-1,1]:
				box(mid*s+edge*(span+fill)*.5,(low+2.4)/2,0,fill,2.4-low,.319,c,true,wallfx)
			window(mid*s,span,low,2.41,home and !modern)
			box(mid*s,.18,.14,a-.88,.36,.23,stone)
		if home and !modern:
			for i in 16:
				var y=.12+i*.19
				if y>low and y<2.48:
					for edge in [-1,1]:box(mid*s+edge*(a-.91+span)*.25,y,.16,(a-.91-span)/2,.026,.035,cream)
				else:box(mid*s,y,.16,a-.91,.027,.038,cream)
			for j in 16:box(s*(a+.15),.12+j*.19,-d/2,.031,.029,d,cream)
	entry(0,trim,home)
	for s in [-1,1]:box(s*.891,1.22,0,.062,2.44,.3,trim)
	if modern:
		residence(id,a,h,d,c,trim)
	elif home:
		if id==7:
			box(0,h+1.392,-d*.5,w,2.79,d,c,false,9)
			box(0,h,-d*.5,w+.33,.195,d+.27,chalk)
			for s in [-1,1]:
				screen_window(s*2.991,h+1.404,.087,1.505,1.761,teal,s==1)
				box(s*(a-.046),h+1.391,.039,.233,2.815,.266,cream)
			screen_window(0,h+1.298,.087,2.445,2.181,teal,true)
			terrace(0,h+.124,.276,3.69,teal)
			for s in [-1,1]:
				box(1.48*s,2.97,1.69,.201,.822,.21,chalk)
				box(1.48*s,3.236,1.07,.285,.23,1.68,teal)
			box(0,3.274,1.69,3.674,.231,.345,cream)
			box(0,3.432,1.581,3.711,.124,.72,stone)
			for s in [-1,1]:pot(1.411*s,h+.126,.868,.613)
			h+=2.79
		var rise=1.75+id%3*.31
		var ang=atan(rise/a)
		porch(id,a,h,d,rise,trim)
		for s in [-1,1]:
			var len=(a+.59)/cos(ang)
			box(s*(a-.59)/2,h+rise*.5-.295*tan(ang),-d*.5,len,.215,d+1,trim,false,6,Vector3(0,0,-s*ang))
			beam(Vector3(0,h+rise,-d-.47),Vector3(s*(a+.57),h-.57*tan(ang),-d-.47),.217,chalk)
			beam(Vector3(0,h+rise,.47),Vector3(s*(a+.57),h-.57*tan(ang),.47),.217,chalk)
			box(s*(a+.56),h-.31,-d/2,.18,.189,d+.99,steel)
			box(s*1.48,1.345,1.69,.158,2.69,.158,chalk,true)
			box(s*1.48,.36,1.69,.33,.72,.33,stone)
			if id%2:plant(s*1.11,.01,1.49,.78)
		component("Gable",0,h-.016,.145,w,rise,d+.29,c,9)
		box(0,h+rise*.39,.279,1.04,.689,.172,chalk)
		for i in 4:box(0,h+rise*.39-.196+.129*i,.381,.793,.075,.047,trim)
		if id==5:box(0,2.855,.91,3.69,.17,2.42,trim,false,5,Vector3(.16,0,0))
		if id==5:box(0,2.666,2.05,3.72,.14,.13,chalk)
		box(a*.59,h+1.28,-d*.67,.81,2.29,.763,"a45340",false,3)
		box(a*.59,h+2.464,-d*.67,.99,.16,.913,dark)
		box(-1.18,1.67,.24,.45,.26,.109,ink)
		signboard(-1.18,1.67,.307,str(101+id*2),.132)
		box(0,-.012,3.01,2.52,.048,5.96,"c7b697",false,1)
	else:
		box(0,h,-d/2,w+.38,.31,d+.63,trim)
		box(0,h+.23,-d/2,w+.52,.17,d+.69,cream)
		box(0,h+.32,-d/2,w-.2,.08,d-.13,steel)
		for j in (2 if upper else 1):
			box(a*.51-j*a,h+.83,-d*.56,1.93,.97,1.74,stone)
			for k in 5:box(a*.51-j*a,h+.51+.125*k,-d*.56+.89,1.52,.061,.069,ink)
		if upper and id!=12:
			for j in 4:high_window((j-1.5)*w*.238,5.41,.174,1.37)
			box(0,4.18,.139,w+.23,.23,.43,cream)
			for j in 14:box((j-6.5)*w*.07,h-.27,.161,.22,.38,.24,cream)
		if works:
			for s in [-1,1]:
				for j in 27:box(s*(a+.152),h/2,-.31-j*(d-.6)/26,.091,h,.071,steel)
			for i in 6:box((i-2.5)*w*.158,h-.82,.185,w*.141,.64,.14,pane)
		var sy=3.47 if !works else 3.81
		var sw=min(w-.42,1.57+label.length()*.66)
		box(0,sy,.266,sw+.19,1.18,.29,ink)
		box(0,sy,.42,sw+.11,1.09,.12,chalk)
		box(0,sy,.5,sw,.964,.071,trim,false,7)
		var shop_sign=signboard(0,sy,.56,label,min(.675,(sw-.3)/label.length()),chalk)
		sites[id].append(shop_sign)
		if id not in [11,12]:frontage(kind,a,h,trim)
		commercial(id,kind,a,h,d,trim)
		if id in [2,4,12]:business_portal(id,a,trim)
		if id==1:
			for i in 21:
				var stripe=chalk if i%2 and kind in ["diner","market"] else trim
				var u=(i-10)*(w+.16)/21
				box(u,2.759,.687,(w+.16)/21,.1,1.29,stripe,false,0,Vector3(.276,0,0))
				box(u,2.504,1.286,(w+.16)/21,.209,.12,stripe)
		elif !works and kind!="diner" and id!=12:
			box(0,2.778,.625,w+.314,.321,1.428,trim)
			for j in 2:box(0,2.692+.152*j,1.362,w+.401,.047,.062,chalk if j else "67b4ba",false,7)
			for s in [-1,1]:bracket(s*(a-.367),2.621,.241,1.041,ink)
		elif works:
			for s in [-1,1]:
				cyl(s*(a-.38),.493,.74,.21,.986,gold)
				cyl(s*(a-.38),.687,.74,.22,.144,ink)
		if kind=="radio":
			for i in 3:
				var v=Vector3(cos(i*TAU/3),0,sin(i*TAU/3))
				beam(Vector3(0,h,-4)+v,Vector3(0,h+7,-4),.11,red)
				for j in 6:
					var v2=v.rotated(Vector3.UP,TAU/3)
					beam(Vector3(0,h+j,-4)+v*(7.-j)/7,Vector3(0,h+j+1,-4)+v2*(6.-j)/7,.072,chalk)
			cyl(0,h+7.41,-4,.11,2.,ink)
			ball(0,h+8.5,-4,.35,.35,.35,red,4)
	for s in [-1,1]:
		box(1.015*s,2.04,.251,.18,.37,.21,ink)
		box(1.015*s,2.04,.349,.145,.26,.13,"ffca7d",false,4)
	room(kind,w,d,trim,id)
	origin=base
	if !modern:district_detail(id,kind,a,h,trim,d)
	rear_detail(id,kind,a,h,d,trim)
	origin=base

func district_detail(id,kind,a,h,trim,d):
	if kind=="house":
		for s in [-1,1]:
			var length=a-2.35
			var middle=s*(2.35+length*.5)
			for v in [.24,.67]:box(middle,v,1.84,length,.09,.112,trim)
			for j in int(length/.213):
				var x=s*(2.42+.213*j)
				box(x,.411,1.856,.129,.8,.093,chalk)
				put(3,Vector3(x,.851,1.856),Vector3(.169,.115,.116),chalk)
			collide(origin.translated_local(Vector3(middle,.44,1.84)),Vector3(length,.9,.167))
			for j in 4:plant(s*(2.47+j*length*.216),.014,1.282,.68+.28*sin(id+j))
			if id in [8,14,15]:
				for j in 6:
					box(middle,2.71,1.512-.24*j,length,.088,.15,trim)
				box(s*(a-.174),1.338,1.6,.134,2.68,.152,chalk,true)
				box(middle,2.56,1.6,length,.159,.152,wood)
		if id in [6,7,14]:
			disc(0,h+.764,.419,1.19,.206,trim)
			disc(0,h+.764,.539,.967,.109,pane,13)
			for j in 3:box(0,h+.764,.606,.065,.984,.061,chalk,false,0,Vector3(0,0,j*PI/3))
		return
	for s in [-1,1]:
		box(s*(a-.202),1.238,.224,.244,2.476,.206,trim)
		for y in [.153,.393,2.32]:
			box(s*(a-.202),y,.274,.337,.126,.214,cream)
	if id==2:
		blade(a-.42,3.43,"TAILOR",trim)
		# Roof fins and an oversized tailor's spool.
		for j in 13:
			var x=(j-6)*.326
			box(x,h+.338,-.2,.191,.831+.35*cos(x),.583,trim)
		signboard(0,h+.41,.143,"M A D E   I N   S O L",.235)
		for s in [-1,1]:
			var x=s*(a-.92)
			disc(x,3.438,.347,.947,.211,ink)
			disc(x,3.438,.479,.812,.063,cream,7)
			for j in 7:box(x,3.252+j*.066,.532,.51 if j%6==0 else .358,.054,.053,trim if j%6==0 else red)
			box(s*3.25,2.43,.507,3.39,.132,.075,gold,false,7)
			for j in 14:box(s*3.25+1.52-j*.231,2.44,.549,.028,.068,.016,dark)
	if id==1:
		# Juliet balconies on alternate windows. Keep the compressors clear.
		for s in [-1,1]:
			var x=(s*2+1)*a*.238
			box(x,4.477,.623,2.123,.151,1.051,cream)
			box(x,5.26,1.087,2.138,.071,.078,ink)
			for j in 10:box(x-.957+j*.211,4.85,1.088,.039,.796,.051,ink)
			for k in [-1,1]:
				box(x+k,5.26,.682,.061,.079,.919,ink)
				box(x+k*.87,4.397,.623,.101,.129,.774,steel)
			plant(x+.36,4.55,.689,.796)
			plant(x-.36,4.55,.689,.53)
		for i in 21:
			var u=(i-10)*(a*2+.16)/21.
			disc(u,2.476,1.291,(a*2+.16)/21.,.102,chalk if i%2 else trim,10)
	if kind=="office":
		for s in [-1,1]:
			for j in 3:
				var x=s*(a-1.13-.36*j)
				box(x,3.946,.538,.246,7.869,.617,"1e4b60")
				box(x,3.946,.867,.053,7.763,.066,gold,false,7)
			for j in 2:
				var x=s*(2.43+.409*j)
				cyl(x,1.39,2.097,.289,2.781,trim)
				cyl(x,.162,2.097,.41,.321,cream)
				collide(origin.translated_local(Vector3(x,1.39,2.097)),Vector3(.289,2.78,.289))
		box(0,2.773,1.911,6.673,.25,2.131,trim)
		box(0,2.771,2.993,6.623,.068,.052,gold,false,7)
		for i in 6:box(0,2.618,1.523+i*.215,6.258,.06,.074,wood)
		bulb(0,2.18,1.81,4.,1.1)
	if kind in ["garage","depot","freight"]:
		var label={3:"SERVICE",4:"DISPATCH",9:"WHOLESALE"}[id]
		box(0,h-.795,.437,3.913,.715,.185,ink)
		signboard(0,h-.795,.541,label,.367,gold)
		for s in [-1,1]:
			for j in 4:box(s*(a-.73),.501+j*.409,.388,.325,.124,.07,cream,false,0,Vector3(0,0,.36*s))

func residence(id,a,h,d,c,trim):
	var w=a*2.
	var stonework="ede3ce" if id!=15 else "75888d"
	box(0,.001,2.231,2.85,.037,4.5,stonework,false,1)
	for s in [-1,1]:
		place(SCONCE,1.236*s,1.756,.178)
		box((a-.14)*s,h*.5,.145,.4,h,.306,trim)
		box((a-.17)*s,.275,.184,.55,.51,.462,stonework)
		pot(s*1.56,.021,.71,1.08,trim)
	box(0,h-.063,-d*.5,w+.619,.246,d+.7,stonework)
	box(0,h+.117,-d*.5,w+.24,.126,d+.26,trim)
	var nameplate={6:"COVE    /    06",8:"CASA  CORAL",14:"MARLIN",15:"SKY   LOFT"}[id]
	box(0,2.649,.248,2.646,.429,.163,ink)
	signboard(0,2.653,.336,nameplate,.203,cream)
	if id==6:
		# Two rental storeys above a recessed studio.
		for j in 2:
			var y=h+j*2.836
			box(0,y+1.421,-d*.5,w,2.842,d,c,false,9)
			for i in 3:
				var x=(i-1)*3.18
				screen_window(x,y+1.316,.12,2.32,1.989,trim,(i+j)%2==1)
				terrace(x,y+.219,.162,2.81,trim)
				if (i+j)%2:pot(x+.81,y+.219,.777,.62)
			for s in [-1,1]:
				origin=base*Transform3D(Basis(Vector3.UP,s*PI/2),Vector3(a*s,0,-d*.5))
				for side in [-1,1]:screen_window(side*1.83,y+1.41,.085,1.93,1.723,trim,side==1)
			origin=base
			box(0,y+2.846,-d*.5,w+.53,.185,d+.642,chalk)
		box(0,h+5.983,-d*.5,w+.117,.54,d+.12,trim)
		for j in 3:box(0,h+5.79+j*.161,.126,w+.23,.051,.138,cream)
		box(0,2.968,1.011,3.34,.153,1.883,trim)
		for j in 4:
			box(-2.84+j*.236,.63,.218,.224,.314,.148,steel,false,11)
			box(-2.84+j*.236,.69,.295,.155,.032,.022,ink)
	elif id==8:
		# Clay tile caps, stucco arches and a raised lantern over the entrance.
		for j in 3:
			var x=(j-1)*3.82
			component("Archivolt",x,2.018,1.606,3.826,2.41,1.86,cream,9)
			box(x,3.311,.801,3.858,.168,2.515,"a8482f",false,6)
			for i in 14:cyl(x-1.77+i*.271,3.398,.931,.16,2.34,"bd593c",Vector3(PI/2,0,0),6)
		for s in [-1,1]:
			for pos in [1.91,5.73]:
				box(s*pos,1.04,1.766,.368,2.082,.369,cream,true,9)
				box(s*pos,.409,1.766,.451,.785,.469,trim)
				box(s*pos,2.012,1.766,.715,.211,.471,cream)
		box(0,h+.734,-1.11,3.69,1.57,4.5,c,false,9)
		component("Gable",0,h+1.51,1.151,3.72,.897,4.51,c,9)
		for s in [-1,1]:
			box(s*.99,h+1.956,-1.096,2.29,.172,5.152,"ae513c",false,6,Vector3(0,0,-s*.449))
		disc(0,h+.88,1.184,1.1,.151,cream)
		disc(0,h+.88,1.277,.85,.061,trim)
		for j in 4:box(0,h+.88,1.343,.052,.86,.057,cream,false,0,Vector3(0,0,j*PI/4))
	else:
		var loft=id==15
		var center=0. if loft else -1.69
		var width=10. if loft else 8.16
		var height=2.55 if loft else 3.18
		box(center,h+height*.5,-d*.5,width,height,d-.61,ink)
		for i in 4:
			var x=center+(i-1.5)*width*.246
			screen_window(x,h+height*.507,-.202,width*.222,height-.41,ink,i%3==1)
		terrace(center,h+.078,-.008,width+.33,trim,true)
		component("Bullnose",center,h+height,-d*.442,width+.991,.299,d+1.42,stonework)
		for s in [-1,1]:
			pot(center+s*(width*.5-.497),h+.079,.579,.86,trim)
			for j in 3:
				var x=s*(a-.14-j*.183)
				box(x,h*.5,.505,.114,h,.98,wood,false,5)
			box(s*2.71,h*.45,1.108,.2,h*.9,.21,trim,true)
		component("Bullnose",0,3.018,1.064,w+.336,.213,2.65,stonework)
		for i in 11:box(0,2.891,.224+i*.188,w-.438,.055,.102,wood,false,5)
		if !loft:
			box(3.915,h+1.177,-3.4,3.895,2.596,7.563,"b49d82",false,1)
			for i in 14:box(2.37+i*.239,h+1.328,.562,.129,2.882,.526,wood,false,5)
			box(3.99,h+2.817,-3.33,4.475,.264,8.413,stonework)
			for j in 8:box(-4.542+j*.63,h+3.573,-.288,.141,.639,2.671,trim)
			box(-2.338,h+3.66,1.017,5.11,.159,.182,wood)
		else:
			for s in [-1,1]:
				for j in 3:box(s*(5.586-j*.161),4.758,.321,.102,3.147,.468,trim if j!=1 else gold,false,7 if j==1 else 11)

func rear_detail(id,kind,a,h,d,trim):
	origin=base*Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,-d))
	var industrial=kind in ["garage","freight","depot"]
	for s in [-1,1]:
		cyl((a-.233)*s,h*.487,.311,.097,h*.977,steel)
		for j in 3:cyl((a-.233)*s,.42+j*.962,.311,.154,.097,ink)
		screen_window(s*(a-.72)*.64,1.963,.238,a*.35,1.022,cream,s>0)
		if h>5.5 or id==6:screen_window(s*a*.54,4.931,.238,2.184,1.528,trim,s<0)
	box(0,1.13,.226,1.581,2.264,.158,ink)
	box(0,1.089,.329,1.38,2.178,.082,trim)
	component("Louvers",0,.291,.39,1.032,.491,.745,steel,11)
	box(.534,1.077,.421,.219,.064,.117,gold)
	box(0,2.437,.683,2.189,.132,1.268,ink)
	place(SCONCE,-1.042,1.803,.224)
	if kind!="house":
		box(0,1.712,.393,1.196,.397,.068,ink)
		signboard(0,1.711,.436,"RECEIVING" if industrial else "STAFF",.127,cream)
		compressor(a*.7,3.21,.559)
		for j in 2:
			var x=-a*.44-j*.499
			box(x,1.214,.29,.489,.67,.281,steel,false,11)
			cyl(x,.46,.343,.058,.955,ink)
			disc(x,1.292,.448,.298,.041,cream)
		if h>6.6:
			for s in [-1,1]:cyl(1.672+s*.373,h*.47,.532,.058,h*.957,ink)
			for j in int(h/.326):box(1.672,.44+.312*j,.532,.77,.054,.071,steel)
			box(0,h-.375,.249,a*1.76,.37,.124,trim)
	origin=base

func commercial(id,kind,a,h,d,trim):
	# Steel north lights on the working waterfront, with individual roof profiles.
	if kind in ["garage","depot","freight"]:
		var count=3 if id==9 else 2
		var step=(a*2.-.44)/count
		if id!=3:
			for i in count:
				var x=(i-(count-1)*.5)*step
				component("Sawtooth",x,h+.32,.12,step,1.646,d+.022,trim,11)
				component("Sawtooth",x,h+.352,.154,step-.693,1.32,.03,"396077",8)
				box(x-.07*step,h+1.23,-d*.5,step*.878,.15,d+.72,steel,false,11,Vector3(0,0,atan(1.65/(step*.86))))
				for j in 5:box(x+(j-2)*step*.117,h+.493+.106*j,.172,.064,.399+.215*j,.036,ink)
			for j in 2:component("Cowl",-a*.77+j*.99,h+.363,-d*.743,.86,1.719,.86,steel,11)
		else:
			for s in [-1,1]:
				for k in 3:
					box(s*(a-1.316),3.584+k*.196,.234,2.064,.107,.123,cream if k==1 else red,false,7)
			blade(-a+.48,3.81,"AUTO",gold)
		for s in [-1,1]:
			component("Louvers",s*(a-1.48),h-1.231,.295,1.726,.771,.899,steel,11)
			place(SCONCE,s*(a-.317),2.326,.271)
		for j in 3:
			box((j-1)*a*.621,2.651,1.595,.984,.079,.152,cream,false,4)
		for j in 10:
			box(a*.543+(j-4.5)*.321,.207,.254,.161,.309,.023,gold if j%2 else ink,false,0,Vector3(0,0,-.388))
		return
	if id==11:
		# Pearl's fan-shaped crest and scalloped shell canopy.
		for j in 9:
			var r=(j-4)*.268
			box(1.04*sin(r),h-.033+1.04*cos(r),.264,.31,1.803,.338,"c2754e",false,11,Vector3(0,0,-r))
			box(1.047*sin(r),h-.033+1.047*cos(r),.44,.218,1.734,.04,cream,false,7,Vector3(0,0,-r))
		disc(0,h+.31,.496,1.037,.21,trim)
		ball(0,h+.322,.631,.858,.858,.469,"ffe9c2",4)
		for s in [-1,1]:
			for j in 3:
				var u=(a-2.322-j*.156)*s
				box(u,3.254+.244*j,.245,3.775,.088,.129,gold,false,11)
			component("Hood",s*3.829,2.441,.195,4.947,.647,1.381,trim,10)
			for j in 7:
				component("Hood",s*3.829+(j-3)*.72,2.441,.195,.048,.657,1.398,cream,10)
			pot(s*(a-.664),.015,.869,1.3,"407c79")
		component("Bullnose",0,2.612,1.02,3.36,.23,2.12,trim)
		box(0,2.616,2.084,2.349,.054,.032,cream,false,4)
		blade(-a+.322,3.671,"OYSTERS",trim)
		lantern(0,2.414,1.656,4.7,1.63)
	elif id==12:
		# Three upper arcades above the resort shop.
		for j in [-1,0,1]:
			var x=j*4.18
			box(x,5.136,.21,3.439,1.652,.178,ink)
			for i in 4:box(x+(i-1.5)*.788,5.11,.318,.717,1.373,.041,"28536a",false,8 if (i+j)%3 else 13)
			component("Archivolt",x,5.406,.511,4.159,2.872,1.413,cream,9)
			terrace(x,4.249,.248,3.834,trim)
			for side in [-1,1]:
				box(x+side*1.889,5.219,.575,.326,2.213,.326,chalk)
				pot(x+side*1.396,4.25,.854,.728)
		box(0,h+.592,.267,a*2+.132,.468,.672,trim)
		box(0,h+.862,.262,a*2+.476,.119,.803,cream)
		component("Bullnose",0,2.684,.87,a*2+.29,.317,1.628,"b88846",11)
		for j in 27:box((j-13)*.477,2.476,.779,.14,.139,1.415,wood,false,5)
		for s in [-1,1]:
			pot(s*(a-.626),.026,.83,1.32,trim)
			place(SCONCE,s*(a-.256),1.717,.381)
		blade(-a+.392,3.341,"GIFTS",trim)
		lantern(0,2.415,1.277,4.664,1.317)
	elif id==13:
		# Glazed tile screen with a golden woven diamond.
		for s in [-1,1]:
			for j in 12:
				var x=s*(a-.304-j*.318)
				box(x,3.933,.265,.183,1.841+.411*cos(j*.42),.316,wood,false,5)
				box(x,3.941,.435,.044,1.549,.063,cream,false,7)
		for j in 3:
			var span=1.892-j*.392
			box(0,h-.185,.366+j*.064,span,span,.11,[gold,trim,cream][j],false,7,Vector3(0,0,PI/4))
		box(0,h-.185,.623,.62,.62,.079,trim,false,11,Vector3(0,0,PI/4))
		blade(a-.414,3.626,"LINEN",trim)
	elif id==1:
		for j in 3:component("Cowl",2.38+j*.967,h+.363,-1.772,.726,1.044,.726,"7e8080",11)
	elif id==10:
		for s in [-1,1]:
			for j in 3:place(SCONCE,s*(3.988+1.317*j),3.382,.173)
		for j in 5:box(0,.062,.46+j*.533,5.02,.029,.07,gold,false,11)
	elif id==0:
		blade(-a+.416,3.469,"BRUNCH",gold)
		for s in [-1,1]:
			box(4.842*s,2.474,.609,.097,.084,1.249,steel)
			component("Spindle",4.842*s,.009,1.113,.96,2.475,.96,"9e4145",11)
			collide(origin.translated_local(Vector3(4.842*s,1.244,1.113)),Vector3(.221,2.477,.221))
