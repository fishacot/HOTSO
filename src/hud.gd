extends Control
const BusinessPage=preload("res://src/business_ui.gd")
const navy=Color("19242d")
const paper=Color("fff1d5")
const sun=Color("ffbf49")
const mint=Color("75deb3")
const coral=Color("fd6844")
const dim=Color("a4bab6")
const back=Color("12212bee")
# Player-facing vocabulary only; the existing look array remains the save format.
const LOOK_LABELS=["Skin tone","Shirt","Hair color","Trousers","Hairstyle","Face","Outerwear","Sneaker soles"]
const LOOK_FINISHES=[
	["Warm ochre","Umber","Deep umber","Peach","Copper"],
	["Persimmon","Harbor teal","Marigold","Plum","Bay blue","Charcoal","Rose"],
	["Espresso","Soft black","Auburn","Honey","Silver"],
	["Slate blue","Cocoa","Blue spruce","Olive","Ink"],
	["Ball cap","Coils","High bun","Side sweep","Knit beanie","Long layers"],
	["Freckles","Angled frames","Wide eyes","Moustache","Soft frames"],
	["Shirt only","Denim jacket"],
	["Chalk","Coral","Seafoam","Gold"],
]
# The shader's displayed swatches (not a duplicate palette) for color-backed rows.
const LOOK_SLOTS=[0,2,1,3,-1,-1,-1,7]
var game
var strong=SystemFont.new()
var plain=SystemFont.new()
var mid
func _ready():
	strong.font_names=["Arial","Verdana"]
	strong.font_weight=900
	plain.font_names=["Segoe UI","Verdana"]
	plain.font_weight=600

func panel(x,y,w,h,c=back,r=13):
	var b=StyleBoxFlat.new()
	b.bg_color=c
	b.set_corner_radius_all(r)
	draw_style_box(b,Rect2(x,y,w,h))

func txt(x,y,s,sz=19,c=paper,bold=false,center=false):
	var f=strong if bold else plain
	var off=f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x/2 if center else 0.
	draw_string(f,Vector2(x-off,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)


var hitboxes=[]
var business_view=""
var business_tab=0
var business_targets=[]

func _gui_input(event):
	if not game or game.mode=="play" or game.editing!="":return
	if event is InputEventMouseMotion or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
		if _business_active() and event is InputEventMouseButton:
			_business_sync()
			for item in business_targets:
				if not item[0].has_point(event.position):continue
				if item[1]=="tab":business_tab=item[2]
				else:_business_move_page(item[2])
				queue_redraw()
				accept_event()
				return
		for item in hitboxes:
			if item[0].has_point(event.position):
				game.cursor=item[1]
				if event is InputEventMouseButton:game.choose(item[1])
				return

func _draw():
	if !game:return
	var g=game
	var m=g.m
	var l=g.ledger
	var w=size.x
	var h=size.y
	mid=size*.5
	hitboxes.clear()
	business_targets.clear()
	if g.mode=="play":
		business_view=""
		panel(25,23,333,82)
		draw_circle(Vector2(62,63),22,coral)
		for j in 3:draw_line(Vector2(38,65+j*6),Vector2(85,65+j*6),navy,2.6)
		txt(98,61,"HOTSO",26,paper,true)
		txt(98,85,"SOL BAY" if g.body.position.x<46 else ("AZURE" if g.body.position.x>104 else "THE CROSSING"),14,mint,true)
		txt(203,59,"DAY %d    %02d:%02d"%[m.day,int(m.minute/60),int(m.minute%60+m.clock*5.)],16,paper,true)
		txt(203,84,["Sunshine","Clouds","Rain"][m.weather],16,dim)
		panel(w-256,23,230,82)
		txt(w-235,62,"$"+str(m.cash),31,mint,true)
		txt(w-234,86,"%d OPEN     /     %d REP"%[l.count(),m.rep],15,paper,true)
		if g.guide>=0:
			var i=g.guide
			var pos=g.town.sites[i][2].origin if i<16 else Vector3(-51,0,0)
			var dist=pos.distance_to(g.body.position)
			var label=("West Marina" if i==16 else l.catalog[i][0])+"   "+str(ceili(dist))+" m"
			var d=pos-g.body.position
			var angle=atan2(d.dot(g.cam.basis.x),-d.dot(g.cam.basis.z))
			panel(mid.x-135,26,270,43)
			var a=Vector2(mid.x-109,47)
			var dir=Vector2.UP.rotated(angle)
			draw_colored_polygon([a+dir*12,a+dir.rotated(2.52)*10,a+dir.rotated(-2.52)*10],sun)
			txt(mid.x-86,54,label,18,paper,true)
			if dist<24 and dist>3.6 and !g.cam.is_position_behind(pos):
				var pin=g.cam.unproject_position(pos+Vector3.UP*2.91)
				if pin.y>110:
					draw_circle(pin,13,navy)
					draw_circle(pin,7,sun)
		if g.driving>=0:
			var speed=g.rides[g.driving].speed
			var gear="R" if speed<-.05 else ("D" if speed>.05 else "P")
			panel(25,h-115,227,89)
			txt(45,h-85,l.RIDES[g.driving].to_upper(),16,mint,true)
			txt(45,h-47,"%02d"%roundi(absf(speed)*3.6),34,paper,true)
			txt(107,h-48,"km/h",16,dim,true)
			panel(194,h-76,36,35,sun if gear!="R" else coral,8)
			txt(212,h-52,gear,20,navy,true,true)
		elif g.boot>0:
			panel(25,h-141,449,115)
			txt(46,h-109,"FIRST SHIFT" if m.jobs==0 else "BAY GUIDE",16,sun,true)
			txt(46,h-79,"Collect a parcel at Pier Cargo. Earn $165." if m.job<0 and m.jobs==0 else ("Take the parcel to "+l.catalog[m.job][0]+"." if m.job>=0 else "Two open shops + 20 rep unlock Azure."),18,paper)
			txt(46,h-46,"WASD   Move      Shift   Run      E   Interact",16,dim)
		panel(w-395,h-70,369,44)
		var tips="W / S   Drive    A / D   Steer    M   Map" if g.driving>=0 else "M  Map     B  Brand     C  Look     H  Help"
		txt(w-376,h-42,tips,15,paper,true)
		if g.prompt!="":
			var width=maxf(245.,plain.get_string_size(g.prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+96.)
			panel(mid.x-width/2,h-128,width,57)
			panel(mid.x-width/2+13,h-117,36,34,sun,8)
			txt(mid.x-width/2+31,h-93,"E",20,navy,true,true)
			txt(mid.x-width/2+65,h-93,g.prompt,19)
		if g.driving<0 and g.guide<0 and !m.permits and g.boot<=0:
			panel(25,h-70,344,44)
			txt(46,h-42,"AZURE    /    2 open shops + 20 rep",16,sun,true)
	elif _business_active():
		_business_draw()
	else:
		business_view=""
		var map=g.mode=="map"
		var closet=g.mode=="closet"
		draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,.04,.21 if closet else .47))
		var pw=1140 if map else 485
		var x=mid.x-pw/2 if map else 38.
		var y=mid.y-355
		panel(x,y,pw,710,Color("112534fa"),23)
		var title={"pause":"Take a break","map":"Bay directory","site":"Location","portfolio":"Your network","closet":"Wardrobe"}[g.mode]
		if g.mode=="site":title=l.catalog[g.focus_id][0]
		txt(x+28,y+43,"H O T S O     /     "+m.name.to_upper(),15,mint,true)
		txt(x+pw-103,y+43,"$"+str(m.cash),17,sun,true)
		txt(x+28,y+89,title,32,paper,true)
		var summary=[]
		if g.mode=="site":
			var i=g.focus_id
			if i==3:summary=["Cars and bikes park outside.","Find watercraft at West Marina.","WASD to steer. E to board or leave."]
			elif i==5:summary=["Age 18    /    Living with your parents" if m.base==5 else "Family home","Pier Cargo pays $165 per parcel.","Rent Mango and buy stock with your first pay."]
			elif i==10:summary=["Headquarters   /   Level "+str(m.hq),"Buy to manage your businesses remotely."]
			elif i==4:summary=["A parcel is already in your hands."]
			elif i==9:summary=["Local warehouse    /    Freight district"]
			else:summary=["Waterfront property" if i>=14 else "Sol Bay residential","Your home" if i==m.base else ("Owned" if str(i) in m.homes else "Available to buy")]
		if closet:summary=["A / D   Previous or next     •     Click to cycle"]
		if g.mode=="pause":summary=["WASD   Move      Shift   Run      Space   Jump","V   First person      Wheel   Zoom      F11   Fullscreen","E   Use      M   Map      B   Brand      C   Wardrobe","Progress saves automatically. Time is paused."]
		for j in summary.size():
			var sz=16 if plain.get_string_size(summary[j],HORIZONTAL_ALIGNMENT_LEFT,-1,17).x>428 else 17
			txt(x+29,y+124+j*25,summary[j],sz,dim)
		var top=112 if map else (135+summary.size()*25)
		var step=minf(47.,(656.-top)/g.actions.size())
		var swatches=g.model.paint.get_shader_parameter("swatch") if closet else null
		for j in g.actions.size():
			var a=g.actions[j]
			var active=j==g.cursor
			var yy=y+top+j*step
			var width=300 if map else pw-54
			panel(x+26,yy,width,step-4,mint if active else Color("203948"),7)
			hitboxes.append([Rect2(x+26,yy,width,step-4),j])
			if closet and a[1]=="look" and j<LOOK_LABELS.size() and j<g.look.size():
				var choice=int(g.look[j])
				if choice>=0 and choice<LOOK_FINISHES[j].size():
					var ink=navy if active else paper
					var baseline=yy+step*.5+4
					txt(x+42,baseline,LOOK_LABELS[j],17,ink,true)
					var slot=int(LOOK_SLOTS[j])
					if slot>=0 and swatches!=null and slot<swatches.size():
						var center=Vector2(x+185,baseline-6)
						draw_circle(center,8,ink,true,-1,true)
						draw_circle(center,6,swatches[slot],true,-1,true)
					txt(x+202,baseline,LOOK_FINISHES[j][choice],17,ink)
					txt(x+pw-70,baseline,"%d/%d"%[choice+1,LOOK_FINISHES[j].size()],14,navy if active else dim,true)
					continue
			var prefix=("%02d    "%[j+1]) if map and j<17 else ""
			txt(x+42,yy+step*.5+4,prefix+a[0],16 if map else 18,navy if active else paper,active)
		txt(x+28,y+685,"W / S   Select      Enter   Confirm      Esc   Back",15,dim)
		if map:city_map(x+349,y+118)
		if g.editing!="":
			panel(x+16,y+223,pw-32,151,navy)
			txt(x+40,y+270,"NEW "+g.editing.to_upper()+"   /   ENTER TO SAVE",16,sun,true)
			txt(x+40,y+332,g.buffer+"_",32,paper,true)
	if g.note_time>0:
		panel(mid.x-245,121,490,49,navy)
		txt(mid.x,153,g.note,18,mint,true,true)

func _business_active():
	if game==null:return false
	return game.mode in ["portfolio","properties","expansion","report"] or (game.mode=="site" and game.focus_id in game.ledger.SHOPS)

func _business_sync():
	var suffix=str(game.focus_id) if game.mode in ["site","report"] else ""
	var next=game.mode+":"+suffix
	if business_view!=next:
		business_view=next
		business_tab=5 if game.mode=="expansion" else (1 if game.mode=="report" else 0)
		business_targets.clear()

func _business_move_page(step):
	if game.actions.is_empty():return
	var count=BusinessPage.ACTIONS_PER_PAGE
	var selected=clampi(game.cursor,0,game.actions.size()-1)
	var page=floori(float(selected)/count)
	var last=floori(float(game.actions.size()-1)/count)
	game.cursor=clampi(page+int(step),0,last)*count
	queue_redraw()

func business_key(key,shift=false):
	# Main calls this after in-field typing, before ordinary W/S/Enter input.
	if not _business_active() or game.editing!="":return false
	_business_sync()
	match key:
		KEY_TAB:
			business_tab=posmod(business_tab+(-1 if shift else 1),BusinessPage.TABS.size())
			queue_redraw()
		KEY_PAGEUP:_business_move_page(-1)
		KEY_PAGEDOWN:_business_move_page(1)
		_:return false
	return true

func _tight(x,y,value,width,start=17,c=paper,bold=false):
	var f=strong if bold else plain
	var s=str(value)
	var sz=int(start)
	while sz>13 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:
		sz-=1
	if f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:
		while s.length()>1 and f.get_string_size(s+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:
			s=s.left(s.length()-1)
		s+="…"
	txt(x,y,s,sz,c,bold)

func _target(x,y,w,h,label,action,value,active=false):
	panel(x,y,w,h,mint if active else Color("243e4d"),6)
	_tight(x+8,y+h*.66,label,w-14,14,navy if active else paper,true)
	business_targets.append([Rect2(x,y,w,h),action,value])

func _business_draw():
	_business_sync()
	var g=game
	var l=g.ledger
	var site=g.focus_id if g.mode in ["site","report"] else -1
	var property_summary=g.PORTFOLIO.summary(g) if g.mode=="properties" else []
	var payload=BusinessPage.data(l,site,business_tab,g.mode,property_summary)
	var w=minf(1180.,size.x-48.)
	var h=minf(710.,size.y-42.)
	var x=(size.x-w)*.5
	var y=(size.y-h)*.5
	var lw=clampf(w*.395,270.,460.)
	var rx=x+lw+14.
	var rw=w-lw-14.
	var content_x=rx+20.
	var content_w=rw-40.
	var section="SHOP MANAGEMENT" if g.mode=="site" else ("BRANCH REPORT · READ ONLY" if g.mode=="report" else ("PROPERTY & VEHICLES" if g.mode=="properties" else ("EXPANSION DIRECTORY" if g.mode=="expansion" else "COMPANY NETWORK")))
	draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,.04,.51))
	panel(x,y,lw,h,Color("112534fa"),16)
	panel(rx,y,rw,h,Color("112534fa"),16)
	_tight(x+19,y+31,"HOTSO  /  "+str(g.m.brand).to_upper(),lw-143,15,mint,true)
	_tight(x+lw-117,y+31,BusinessPage.money(g.m.cash),103,16,sun,true)
	_tight(x+19,y+69,section,lw-(79 if g.mode=="portfolio" else 37),23,paper,true)
	if g.mode=="portfolio":
		draw_texture_rect(g.town.brand_mark,Rect2(x+lw-63,y+47,34,34),false)
	txt(x+20,y+93,"Actions",14,dim,true)
	var count=BusinessPage.ACTIONS_PER_PAGE
	var selected=clampi(g.cursor,0,maxi(0,g.actions.size()-1))
	var start=floori(float(selected)/count)*count
	var page_max=maxi(1,ceili(float(g.actions.size())/count))
	var yrow=y+106.
	var row_h=minf(47.,(h-166.)/count)
	for j in range(start,mini(start+count,g.actions.size())):
		var yy=yrow+(j-start)*row_h
		var active=j==g.cursor
		panel(x+16,yy,lw-32,row_h-4,mint if active else Color("203948"),7)
		_tight(x+27,yy+row_h*.61,g.actions[j][0],lw-55,17,navy if active else paper,active)
		hitboxes.append([Rect2(x+16,yy,lw-32,row_h-4),j])
	if page_max>1:
		var yy=y+h-56.
		var page=floori(float(start)/count)
		if page>0:_target(x+17,yy,73,25,"‹ Back","page",-1)
		if page<page_max-1:_target(x+lw-88,yy,71,25,"Next ›","page",1)
		txt(x+lw*.5,yy+18,"%d / %d    (PgUp / PgDn)"%[page+1,page_max],14,dim,false,true)
	_tight(x+19,y+h-13.,"W/S Select    Enter Confirm    Esc Back",lw-35,14,dim)

	_tight(content_x,y+31,"BUSINESS DESK   /   "+("SOL BAY  +  AZURE" if g.m.permits else "SOL BAY"),content_w,14,mint,true)
	_tight(content_x,y+69,payload.name,content_w,28,paper,true)
	var tw=(content_w-5.*(BusinessPage.TABS.size()-1))/BusinessPage.TABS.size()
	for j in BusinessPage.TABS.size():
		_target(content_x+j*(tw+5.),y+83.,tw,27.,BusinessPage.TABS[j],"tab",j,business_tab==j)
	var top=y+129.
	if not payload.cards.is_empty():
		var card_w=(content_w-8.*(payload.cards.size()-1))/payload.cards.size()
		for j in payload.cards.size():
			var card=payload.cards[j]
			var xx=content_x+j*(card_w+8.)
			panel(xx,top,card_w,54,Color("1c3847"),8)
			_tight(xx+9,top+19,card[0],card_w-17,13,dim,true)
			var color=coral if str(card[1]).begins_with("-$") else paper
			_tight(xx+9,top+43,card[1],card_w-17,20,color,true)
		top+=68.
	if not payload.history.is_empty():
		_business_history(content_x,top,content_w,minf(30.,(y+h-66.-top)/8.),payload.history)
	else:
		var detail_h=minf(34.,(y+h-66.-top)/maxi(1,payload.rows.size()))
		for j in payload.rows.size():
			var entry=payload.rows[j]
			var yy=top+j*detail_h
			if j%2==0:panel(content_x,yy,content_w,detail_h-2.,Color("193241"),5)
			_tight(content_x+8,yy+detail_h*.67,entry[0],content_w*.43-16.,16,dim,true)
			var item_col=coral if str(entry[1]).begins_with("-$") else paper
			_tight(content_x+content_w*.43,yy+detail_h*.67,entry[1],content_w*.57-9.,16,item_col)
	_tight(content_x,y+h-37.,payload.hint,content_w,14,dim)
	_tight(content_x,y+h-13.,"Tab / Shift+Tab  Change detail",content_w,14,dim)

	if g.editing!="":
		panel(x+16,y+157.,lw-32,129,navy)
		if g.editing=="monogram":
			_tight(x+32,y+188.,"CUSTOM LOGO INITIALS",lw-63,17,sun,true)
			_tight(x+32,y+220.,"1–3 characters: A–Z or 0–9. Empty resets.",lw-64,14,dim)
			_tight(x+32,y+253.,g.buffer+"_",lw-64,24,paper,true)
			_tight(x+32,y+275.,"Enter Save    Esc Cancel",lw-64,13,dim)
		else:
			_tight(x+32,y+190.,"RENAME "+g.editing.to_upper()+"  /  ENTER TO SAVE",lw-63,16,sun,true)
			_tight(x+32,y+252.,g.buffer+"_",lw-64,24,paper,true)

func _business_history(x,y,w,h,entries):
	var offsets=[0.,.135,.312,.491,.666,.846]
	var label=["DAY","SALES","OP. COST","OP. PROFIT","CAPITAL","UNITS"]
	for col in 6:
		var step=(offsets[col+1] if col<5 else 1.)-offsets[col]
		_tight(x+offsets[col]*w+6,y+h*.62,label[col],step*w-9.,13,dim,true)
	for j in entries.size():
		var yy=y+(j+1)*h
		if j%2==0:panel(x,yy,w,h-2.,Color("193241"),5)
		for col in 6:
			var step=(offsets[col+1] if col<5 else 1.)-offsets[col]
			var val=entries[j][col]
			_tight(x+offsets[col]*w+6,yy+h*.67,val,step*w-10.,15,coral if str(val).begins_with("-$") else paper,col==0)

func point(x,y,v):
	return Vector2(x+153+3.04*v.x,y+235+3.04*v.z)
func city_map(x,y):
	panel(x,y,760,510,Color("124657"),15)
	for j in 16:
		draw_line(Vector2(x+12,y+14+j*31),Vector2(x+749,y+14+j*31),Color("1c5060"),1)
	for i in [0,150]:
		var a=point(x,y,Vector3(i,0,0))
		panel(a.x-140,a.y-134,280,274,Color("436964"),11)
		for k in [-1,1]:
			draw_line(a+Vector2(64*k,-132),a+Vector2(64*k,137),Color("263f48"),15)
		draw_line(a+Vector2(-137,76),a+Vector2(137,76),Color("263f48"),14)
		txt(a.x,y+64,"SOL BAY" if i==0 else "AZURE",21,paper,true,true)
	draw_line(Vector2(x+17,y+235),Vector2(x+744,y+235),Color("253d48"),18)
	draw_line(Vector2(x+293,y+235),Vector2(x+470,y+235),mint if game.m.permits else coral,5)
	txt(x+382,y+209,"OPEN" if game.m.permits else "LOCKED",15,paper,true,true)
	for i in 17:
		var v=game.town.sites[i][2].origin if i<16 else Vector3(-51,0,0)
		var a=point(x,y,v)
		if i==16:a.x=x+16
		var owned=!game.ledger.shop(i).is_empty() or str(i) in game.m.homes or (i==10 and game.m.hq)
		draw_circle(a,15 if i==game.cursor else 13,sun if game.cursor==i else (mint if owned else paper))
		txt(a.x,a.y+5,str(i+1),13,navy,true,true)
		hitboxes.append([Rect2(a-Vector2(14,14),Vector2(28,28)),i])
	var q=point(x,y,game.body.position)
	q.x=clampf(q.x,x+11,x+749)
	q.y=clampf(q.y,y+11,y+493)
	draw_circle(q,9,navy)
	draw_circle(q,6,coral)
	txt(x+30,y+423,"YOU",15,coral,true)
	txt(x+102,y+423,"OWNED",15,mint,true)
	txt(x+202,y+423,"SELECT A PIN TO TRACK IT",15,paper,true)
	txt(x+30,y+468,"Crossing permit    /    Two open shops and 20 reputation",19,dim)

