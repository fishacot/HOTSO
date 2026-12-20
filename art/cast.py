"""Build HOTSO's weighted modular cast. Run in Blender 4.3.2 or compatible newer Blender from project root."""
import bpy, math, os
from math import sin, cos, pi
from mathutils import Euler, Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.fps=30
def link(obj):
    scene.collection.objects.link(obj)
    return obj
rig=link(bpy.data.objects.new('Cast',bpy.data.armatures.new('Skeleton')))
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
def bone(name,head,tail,parent=None):
    b=rig.data.edit_bones.new(name)
    b.head,b.tail=head,tail
    if parent:b.parent=rig.data.edit_bones[parent]
bone('hips',(0,0,.84),(0,0,1.01))
bone('spine',(0,0,1.01),(0,0,1.36),'hips')
bone('head',(0,0,1.36),(0,0,1.79),'spine')
bone('eyes',(0,-.19,1.619),(0,-.19,1.679),'head')
for s,k in [(-1,'L'),(1,'R')]:
    bone('thigh'+k,(s*.107,0,.85),(s*.12,-.022,.48),'hips')
    bone('shin'+k,(s*.12,-.022,.48),(s*.13,0,.125),'thigh'+k)
    bone('foot'+k,(s*.13,0,.125),(s*.13,-.19,.09),'shin'+k)
    bone('arm'+k,(s*.232,0,1.274),(s*.29,.01,1.01),'spine')
    bone('elbow'+k,(s*.29,.01,1.01),(s*.32,-.055,.795),'arm'+k)
    bone('hand'+k,(s*.32,-.055,.795),(s*.32,-.08,.68),'elbow'+k)
bpy.ops.object.mode_set(mode='OBJECT')
colors=dict(Skin='da926b',Hair='402933',Top='e36138',Pants='35455b',Trim='ffe5a1',Ink='231f2a',White='fff4e2',Sole='eee1ca',Gold='ffa52a',Blush='b9503c',Denim='3d6676',Brow='382f2a',Shade='a93226')
mats={}
for n,c in colors.items():
    mat=bpy.data.materials.new(n)
    mat.diffuse_color=[(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
    mat.roughness=.86
    mats[n]=mat
v=[];fs=[];weights=[];ids=[];uv=[]
def loft(rows,mat,b='head',n=16,rot=0):
    # rows: x,y,z, radius x,y and optional weighted joint map
    base=len(v)
    for j,(x,y,z,w,d,*custom) in enumerate(rows):
        for i in range(n):
            a=2*pi*i/n
            v.append((x+w*sin(a),y-d*cos(a),z+w*sin(a)*rot))
            weights.append(custom[0] if custom else {b:1})
            uv.append((i/n,j/(len(rows)-1)))
            if j:
                p=base+j*n+i;q=base+j*n+(i+1)%n
                fs.append((p-n,q-n,q,p));ids.append(mat)
    fs.extend([tuple(range(base,base+n))[::-1],tuple(range(len(v)-n,len(v)))])
    ids.extend([mat,mat])
def oval(m,x,y,z,w,d,h,b='head',tilt=0,n=12):
    loft([(x,y,z+h*sin(a),w*cos(a),d*cos(a)) for a in [-1.48,-1.05,-.52,0,.52,1.05,1.48]],m,b,n,tilt)
def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(v,[],fs)
    ob=link(bpy.data.objects.new(name,mesh))
    ob.parent=rig
    labels=sorted(set(ids))
    for m in labels:mesh.materials.append(mats[m])
    layer=mesh.uv_layers.new()
    for p,m in zip(mesh.polygons,ids):
        p.material_index=labels.index(m)
        p.use_smooth=len(p.vertices)==4
        for i in p.loop_indices:
            layer.data[i].uv=uv[mesh.loops[i].vertex_index]
    groups={b.name:ob.vertex_groups.new(name=b.name) for b in rig.data.bones}
    for i,ws in enumerate(weights):
        for b,f in ws.items():groups[b].add([i],f,'REPLACE')
    ob.modifiers.new('Deform','ARMATURE').object=rig
    v.clear();weights.clear();fs.clear();ids.clear();uv.clear()
# Each wardrobe face owns its own fitted cranial shell. The glasses, eyes,
# temples and hair have common sockets; variation happens below the eye line.
# Paired frontal orbit and nose landmarks stay fixed. No blend shape overhead.
skull=[(-.011,1.383,.072,.083),(-.024,1.414,.132,.141),(-.021,1.473,.168,.174),(-.017,1.507,.184,.181),(-.009,1.544,.201,.193),(0,1.615,.211,.203),(0,1.739,.221,.201),(0,1.817,.207,.194),(0,1.875,.145,.133),(0,1.904,.061,.058)]
# Skull, jawline and chin sculpt: (jaw width by row, chin-height offset,
# forward chin, exponent for the superellipse around the first four rings).
profiles=[
    (( 0,.004,.004,.001,0),-.003, .002,.94),
    ((.024,.037,.025,.014,.006),-.015, .012,.76),  # broad, square jaw
    ((-.016,-.018,-.016,-.001,.008), .012,-.003,1.12), # high cheeks, tapered chin
    ((.003,.012,.01,.005,-.003),-.022, .016,.85), # long, projecting chin
    ((.011,.018,.013,.01,.006), .017,-.003,1.04) # short, round lower face
]
profile_rows=[]
for ident,(width,height,forward,corner) in enumerate(profiles):
    start=len(v)
    rows=[]
    for j,(y,z,w,d) in enumerate(skull):
        chin=(1,.70,.18,0,0)[j] if j<5 else 0
        rows.append((0,y-forward*chin,z+height*chin,w+(width[j] if j<5 else 0),d))
    profile_rows.append(rows)
    loft(rows,'Skin',n=32)
    for j,(x,y,z,w,d) in enumerate(rows[:5]):
        # A jaw is angled at its corners, not an elliptical balloon. Preserve
        # its frontmost point so lips stay exactly on the skin.
        exponent=1.+(corner-1.)*(1.,1.,.75,.42,.1)[j]
        for i in range(32):
            a=2*pi*i/32
            def signed(u):return math.copysign(abs(u)**exponent,u)
            v[start+j*32+i]=(w*signed(sin(a)),y-d*signed(cos(a)),z)
    finish('Profile'+str(ident))
oval('Skin',0,0,1.345,.097,.09,.126,'spine')
oval('Pants',0,0,.868,.206,.147,.134,'hips')
loft([(0,0,z,w,d,{'hips':1-t,'spine':t}) for z,w,d,t in [(.835,.213,.166,0),(.87,.219,.168,0),(.899,.217,.163,.08),(.916,.211,.16,.13),(.95,.215,.163,.28),(1.03,.202,.157,.6),(1.18,.217,.163,1),(1.275,.249,.146,1),(1.31,.204,.126,1),(1.345,.102,.105,1)]],'Top')
for z,w,d,m in [(1.322,.164,.137,'Trim'),(.849,.222,.173,'Trim')]:
    loft([(0,0,z,w,d),(0,0,z+.019,w-.001,d-.001)],m,'hips' if z<1 else 'spine')
for s,k in [(-1,'L'),(1,'R')]:
    a,e,h,t,l,f=[j+k for j in ['arm','elbow','hand','thigh','shin','foot']]
    oval('Skin',s*.209,0,1.581,.038,.03,.055)
    oval('Blush',s*.224,-.022,1.587,.016,.009,.027)
    if s<0:oval('Gold',s*.222,-.021,1.545,.012,.012,.012)
    loft([(s*x,y,z,w,w*1.08,{t:k,l:1-k}) for x,y,z,w,k in [(.13,0,.12,.076,0),(.13,0,.165,.093,0),(.13,0,.202,.084,0),(.124,0,.34,.09,0),(.12,-.017,.444,.086,.18),(.12,-.022,.463,.09,.28),(.12,-.024,.485,.092,.52),(.118,-.019,.51,.093,.76),(.116,-.012,.535,.093,.88),(.105,0,.74,.106,1),(.101,0,.802,.107,1),(.098,0,.873,.101,1)]],'Pants',n=12)
    shoe_start=len(v)
    for m,rows in [('Sole',[(.014,-.069,.097,.174),(.04,-.076,.104,.183),(.073,-.077,.102,.18)]),('Ink',[(.067,-.076,.1,.18),(.115,-.073,.095,.172),(.146,-.034,.09,.128),(.179,0,.084,.093)])]:
        loft([(s*.13,y,z,x,d) for z,y,x,d in rows],m,f)
    oval('Trim',s*.216,-.058,.102,.016,.069,.017,f)
    oval('Trim',s*.13,.083,.123,.061,.019,.026,f)
    for j in range(4):oval('White',s*.13,-.106-j*.024,.156-j*.006,.056,.007,.006,f,tilt=(-1)**j*.07)
    loft([(s*.13,-.078,z,.104,.182) for z in [.048,.058]],'Shade',f)
    # Outsole rocker: the pedestrian sneaker has a flat midfoot, a curved toe
    # and a small heel bevel. The old flat end caps cut through ground during
    # toe-off (up to 26 mm). Same footprint, ankle height and joint bindings.
    for i in range(shoe_start,len(v)):
        x,y,z=v[i]
        toe=max(0.,min(1.,(-y-.095)/.148))
        heel=max(0.,min(1.,(y-.012)/.093))
        # Fade into the toe box, rather than altering the cuff or the joint.
        amount=min(1.,max(0.,(.145-z)/.062))
        v[i]=(x,y,z+amount*(.034*toe**1.65+.018*heel**1.65))
    loft([(s*.13,0,z,w,w*1.06) for z,w in [(.16,.092),(.182,.099),(.217,.098),(.224,.091)]],'Denim',l)
    loft([(s*x,y,z,w,w,{a:k,e:1-k}) for x,y,z,w,k in [(.32,-.056,.76,.046,0),(.31,-.04,.864,.059,0),(.30,-.008,.956,.067,.1),(.294,.005,.988,.068,.23),(.29,.011,1.01,.065,.5),(.285,.01,1.038,.068,.78),(.279,.006,1.063,.07,.93),(.256,0,1.21,.074,1)]],'Skin',n=12)
    loft([(s*x,0,z,w,w*1.15) for x,z,w in [(.276,1.093,.086),(.262,1.17,.089),(.229,1.266,.101),(.215,1.307,.083),(.195,1.322,.049)]],'Top',a)
    loft([(s*.276,0,z,.088,.102) for z in [1.092,1.117]],'Trim',a)
    loft([(s*.316,-.07,.682,.035,.046),(s*.318,-.07,.729,.042,.062),(s*.32,-.065,.755,.046,.059),(s*.32,-.058,.79,.044,.046),(s*.32,-.056,.818,.042,.043)],'Skin',h,n=12)
    for j in range(4):
        y=-.113+j*.029
        end=.622+[.012,0,.009,.026][j]
        loft([(s*.293,y,end,.009,.009),(s*.298,y,end+.008,.017,.014),(s*.31,y,.664,.018,.014),(s*.317,y,.681,.02,.015),(s*.323,y,.714,.021,.017)],'Skin',h,n=8)
    loft([(s*.278,-.116,.691,.014,.014),(s*.276,-.124,.717,.023,.021),(s*.289,-.109,.757,.026,.022),(s*.31,-.091,.77,.022,.016)],'Skin',h,n=9)
    if s==1:
        loft([(s*.317,-.05,z,.059,.057) for z in [.788,.824]],'Ink',e)
        oval('Gold',.368,-.063,.806,.014,.029,.028,e)
finish('Body')
# Jacket with knit cuffs, hood, zip and contrast piping
loft([(0,.149,1.129,.041,.036),(0,.171,1.169,.126,.065),(0,.168,1.255,.218,.084),(0,.138,1.319,.208,.082),(0,.114,1.347,.153,.071)],'Top','spine',n=20)
loft([(0,.148,1.286,.218,.083),(0,.143,1.299,.218,.085)],'Shade','spine',n=20)
for s,k in [(-1,'L'),(1,'R')]:
    a,e='arm'+k,'elbow'+k
    loft([(s*x,y,z,w,w*1.04,{a:t,e:1-t}) for x,y,z,w,t in [(.318,-.05,.814,.059,0),(.317,-.041,.87,.073,0),(.303,-.012,.97,.079,.19),(.29,.012,1.02,.08,.55),(.274,.006,1.12,.082,1),(.269,0,1.16,.079,1)]],'Top',n=12)
    loft([(s*.318,-.052,z,.067,.069) for z in [.81,.847]],'Trim',e)
    loft([(s*.071,-.172,1.159,.005,.006),(s*.069,-.166,1.231,.006,.006),(s*.076,-.127,1.323,.006,.006)],'Trim','spine',n=8)
    oval('Gold',s*.071,-.172,1.16,.008,.009,.017,'spine',n=8)
loft([(0,-d,z,.007,.008,{'hips':1-t,'spine':t}) for z,d,t in [(.857,.174,0),(.918,.163,.13),(.95,.165,.28),(1.03,.16,.6),(1.18,.166,1),(1.275,.15,1),(1.321,.133,1)]],'Ink',n=8)
oval('Gold',0,-.157,1.28,.012,.012,.023,'spine')
# Paired folded storm-collar panels: raised rear neck travels over shoulders
# and folds down into two lapel tips. The dark facing is visible at the open
# neck; the outer panels take the player's real top colour.
for side in (-1,1):
    seam=[(.041,-.078,1.359),(.080,-.075,1.373),(.116,-.046,1.365),(.125,.004,1.356),(.109,.075,1.350),(.049,.113,1.348),(0,.126,1.346)]
    outside=[(.057,-.164,1.235),(.122,-.149,1.282),(.167,-.102,1.308),(.181,.001,1.315),(.161,.102,1.310),(.074,.156,1.312),(0,.165,1.313)]
    def panel(rings,mat):
        first=len(v)
        for j,row in enumerate(rings):
            for i,(x,y,z) in enumerate(row):
                v.append((side*x,y,z)); weights.append({'spine':1}); uv.append((i/(len(row)-1),j/(len(rings)-1)))
                if i and j:
                    q=first+j*len(row)+i
                    face=(q-len(row)-1,q-len(row),q,q-1)
                    fs.append(face if side<0 else face[::-1]);ids.append(mat)
    inner=[(x*.83,y*.81,z-.006) for x,y,z in seam]
    # Top, return-facing, and narrow bound outer lip close both sides of the fold.
    panel([inner,seam],'Shade')
    panel([seam,outside],'Top')
    panel([outside,[(x*.993,y*.993,z-.004) for x,y,z in outside]],'Trim')
    panel([[(x*.993,y*.993,z-.004) for x,y,z in outside],inner],'Shade')
finish('Jacket')
# Two ankle-height canvas uppers for the warm shoe swatches. The original
# outsole/contact patch is unchanged; each heel pull, tongue and facing is
# weighted to its own foot and never reshapes the foot's ground-contact sole.
for side,suffix in [(-1,'L'),(1,'R')]:
    f='foot'+suffix
    loft([(side*.13,y,z,w,d) for y,z,w,d in [(-.020,.128,.096,.122),(-.006,.151,.094,.108),(0,.176,.092,.099),(0,.207,.099,.105),(0,.218,.095,.100)]],'Sole',f,n=20)
    loft([(side*.13,y,z,w,d) for y,z,w,d in [(.001,.200,.100,.104),(.001,.212,.099,.104)]],'Ink',f,n=20)
    loft([(side*.13,-d,z,w,t) for z,d,w,t in [(.126,.171,.058,.020),(.15,.145,.058,.021),(.17,.103,.055,.018),(.219,.091,.052,.017),(.229,.085,.040,.014)]],'Denim',f,n=12)
    loft([(side*.13,.094,z,w,d) for z,w,d in [(.168,.022,.014),(.218,.022,.018),(.237,.021,.014)]],'Trim',f,n=10)
    for j in range(3):
        oval('Trim',side*.13,-(.160-.022*j),.149+.019*j,.048,.008,.005,f,tilt=.12*side*(-1)**j,n=10)
finish('HighTops')

# Tapered tube following a line on the face or garment.
def piping(points,radius,mat,b='head',loop=False,n=7):
    base=len(v)
    for j,point in enumerate(points):
        p=Vector(point[:3])
        u=Vector(points[(j+1)%len(points) if loop else min(j+1,len(points)-1)][:3])-Vector(points[j-1 if loop else max(0,j-1)][:3])
        u.normalize()
        a=Vector((0,-1,0)) if abs(u.y)<.9 else Vector((1,0,0))
        q=u.cross(a).normalized()
        a=q.cross(u)
        for i in range(n):
            theta=i*2*pi/n
            v.append(tuple(p+radius*(point[3] if len(point)>3 else 1.)*(a*cos(theta)+q*sin(theta))))
            weights.append({b:1});uv.append((i/n,j/len(points)))
            if j or loop:
                x=base+n*j+i;y=base+n*j+(i+1)%n
                ofs=-n if j else (len(points)-1)*n
                fs.append((x+ofs,y+ofs,y,x));ids.append(mat)
    if not loop:
        fs.extend([tuple(range(base,base+n))[::-1],tuple(range(len(v)-n,len(v)))])
        ids.extend([mat,mat])

def rims(x,z,rx,rz):
    def rounded(a):return math.copysign(abs(a)**.68,a)
    return [(x+rx*rounded(cos(t*pi/12)),-.246+.009*abs(cos(t*pi/12)),z+rz*rounded(sin(t*pi/12))) for t in range(24)]

# Yoke, seams, chest badge and trouser pockets.
for s,k in [(-1,'L'),(1,'R')]:
    piping([(s*.199,-.031,1.614),(s*.224,-.031,1.63),(s*.24,-.023,1.6),(s*.234,-.026,1.567)],.006,'Skin')
    piping([(s*x,y,z) for x,y,z in [(.018,.152,1.23),(.089,.139,1.232),(.166,.108,1.247),(.202,.082,1.26)]],.004,'Shade','spine')
    piping([(s*x,y,z) for x,y,z in [(.115,-.11,.736),(.174,-.081,.779),(.194,-.058,.81)]],.005,'Denim','thigh'+k)
    piping([(s*.082,.113,.796),(s*.082,.115,.737),(s*.128,.11,.712),(s*.169,.093,.737),(s*.169,.093,.792)],.005,'Denim','thigh'+k)
    piping([(s*.212,-.05,.183),(s*.207,-.042,.251),(s*.208,-.029,.34),(s*.202,-.047,.438)],.004,'Denim','shin'+k)
    piping([(s*.21,-.025,.584),(s*.212,-.035,.69),(s*.209,-.034,.791)],.004,'Denim','thigh'+k)
oval('Shade',.102,-.147,1.216,.052,.012,.049,'spine',tilt=.15)
oval('Trim',.102,-.157,1.216,.038,.008,.035,'spine',tilt=.15)
piping([(.08,-.166,1.21),(.106,-.169,1.21),(.126,-.166,1.21)],.005,'Shade','spine')
finish('Tailoring')
for variant in range(5):
    for s in [-1,1]:
        x=s*[.089,.091,.083,.09,.09][variant]
        eye_h=[.045,.039,.05,.043,.046][variant]
        oval('White',x,-.182,1.619,.057,.031,eye_h,'eyes',n=20)
        oval('Brow',x*.944,-.209,1.618,.027,.008,.029,'eyes',n=16)
        oval('Hair',x*.944,-.214,1.618,.023,.005,.025,'eyes',n=16)
        oval('Ink',x*.94,-.218,1.617,.016,.005,.019,'eyes')
        oval('White',x*.94-.008,-.224,1.627,.006,.003,.006,'eyes',n=8)
        lid=[]
        for j in range(11):
            a=.04+(pi-.08)*j/10
            lid.append((x+.057*cos(a),-.191+.014*s*cos(a),1.615+eye_h*sin(a),.56+.49*sin(a)))
        piping(lid,.009,'Skin','eyes')
        piping([(u,v-.006,z-.005,r) for u,v,z,r in lid],.004,'Brow','eyes')
        if variant==0:
            for j in range(3):oval('Blush',s*(.098+.013*j),-.18+.008*j,1.557+.007*(j%2),.004,.003,.004,n=8)
        # Follow the forehead so the outer tip stays anchored as the head turns.
        z=1.715 if variant!=2 else 1.721
        slope=[-.13,-.27,.18,-.07,.04][variant]
        piping([(s*(.036+j*.0185),-.204+.003*j+.00097*j*j,z+slope*(3-j)*.0185-.001*(j-3)**2,1.04-.012*(j-2)**2) for j in range(7)],.015+variant*.0007,'Brow')
        if variant==2:
            for j in range(3):oval('Blush',s*(.104+.018*j),-.181+.011*j,1.545+.007*(j%2),.006,.006,.006,n=8)
        if variant==3:
            piping([(s*.002,-.208,1.516,.59),(s*.027,-.208,1.517,1.2),(s*.069,-.195,1.501,.8),(s*.084,-.183,1.488,.2)],.016,'Hair')
        if variant in (1,4):
            piping(rims(x,1.619,.073,.062),.0065,'Ink',loop=True)
            piping([(s*.162,-.231,1.646),(s*.205,-.177,1.646),(s*.224,.0,1.604)],.0054,'Ink')
    if variant in (1,4):
        piping([(-.017,-.243,1.631),(0,-.24,1.634),(.017,-.243,1.631)],.0055,'Ink')
    # Model a graduated bridge, tip, paired alae and their skin folds.
    # Width/depth change together for each profile; glasses clear the bridge.
    root_w,tip_w,projection,tip_z=[
        (.012,.030,.037,1.548),(.017,.038,.043,1.551),(.011,.026,.032,1.555),
        (.014,.034,.048,1.543),(.015,.041,.034,1.551)][variant]
    loft([(0,-.194,tip_z-.018,tip_w*.44,.018),
          (0,-.197,tip_z-.009,tip_w*.89,projection*.87),
          (0,-.198,tip_z+.004,tip_w,projection),
          (0,-.197,tip_z+.014,tip_w*.79,projection*.81),
          (0,-.195,1.587,root_w*1.12,projection*.53),
          (0,-.192,1.628,root_w,projection*.29)],'Skin',n=16)
    for side in (-1,1):
        oval('Skin',side*tip_w*.80,-.206,tip_z-.003,tip_w*.50,.016,.010,n=12)
        oval('Blush',side*tip_w*.81,-.219,tip_z-.0085,.005,.003,.0027,n=8)
    # Place the lips on the actual front plane for this jaw (including its
    # corner exponent). Reusing one mouth depth buries it on the square chin.
    def front(x,z):
        rows=profile_rows[variant]
        for j in range(len(rows)-1):
            a,c=rows[j:j+2]
            if not a[2]<=z<=c[2]:continue
            ys=[]
            for idx,(_,y,_,w,d) in [(j,a),(j+1,c)]:
                exp=1+(profiles[variant][3]-1)*(1.,1.,.75,.42,.1,0,0,0,0,0)[idx]
                ys.append(y-d*max(0,1-min(1,abs(x)/w)**(2/exp))**(exp*.5))
            t=(z-a[2])/(c[2]-a[2])
            return ys[0]*(1-t)+ys[1]*t
        return -.2
    mouth=[]
    for j in range(-6,7):
        u=j/6; x=u*.065
        z=1.482+[.009,-.004,.017,.006,.013][variant]*u*u+(.006*u if variant==0 else 0)
        mouth.append((x,front(x,z)-.003,z,1.-.39*u*u))
    piping([(x,y+.001,z-.006,r) for x,y,z,r in mouth],.008,'Blush')
    upper=[(x,y,z+.003+.0035*(1.-min(1.,abs(abs(x)-.014)/.019)),r*.82)
           for x,y,z,r in mouth[1:-1]]
    piping(upper,.0065,'Blush')
    piping([(x,y-.004,z,r) for x,y,z,r in mouth],.0046,'Brow')
    finish('Face'+str(variant))
for style in range(6):
    # Nape and sideburns, recessed behind the ear.
    inset=.019 if style in (0,4) else 0
    loft([(0,.102,1.533,.164,.102),(0,.085,1.582,.201,.142),(0,.062,1.69,.224,.171),(0,.047-inset,1.784,.229-inset,.181-inset),(0,.034-inset,1.851,.196-inset,.17-inset),(0,.012,1.918,.094,.09)],'Hair',n=20)
    for s in [-1,1]:
        oval('Hair',s*.205,-.049,1.709,.024,.056,.102)
        for i in range(4):
            oval('Hair',s*(.152+i*.012),.096-i*.034,1.555+i*.013,.032,.057,.05,tilt=.51*s)
    if style==0:
        loft([(0,0,1.763,.249,.229),(0,0,1.791,.25,.232),(0,0,1.893,.203,.19),(0,0,1.952,.093,.084),(0,0,1.962,.037,.045)],'Top',n=24)
        oval('Top',0,-.202,1.773,.212,.156,.017)
        oval('Trim',0,-.217,1.842,.051,.014,.05)
        oval('Ink',0,-.231,1.844,.025,.008,.025)
        oval('Trim',0,0,1.965,.024,.024,.013)
        for s in [-1,1]:
            piping([(s*.178,-.158,1.768),(s*.173,-.153,1.8),(s*.14,-.136,1.896),(s*.064,-.066,1.953),(0,0,1.961)],.0036,'Shade')
            piping([(s*.057,.224,1.81),(s*.052,.225,1.838),(s*.033,.221,1.862),(0,.215,1.873)],.004,'Trim')
        oval('Hair',0,.223,1.82,.054,.009,.047)
        oval('Trim',0,.233,1.801,.066,.008,.013)
    elif style==1:
        for i in range(17):
            a=i*2*pi/17
            oval('Hair',.185*sin(a),-.173*cos(a),1.783+.058*cos(a)+.017*sin(4*a),.079+.012*sin(6*a),.077,.084,n=10)
        for i in range(8):
            a=i*pi/4
            oval('Hair',.114*sin(a),-.102*cos(a),1.914+.013*sin(3*a),.109,.104,.098,n=10)
        oval('Hair',0,0,1.94,.13,.13,.102)
    elif style==2:
        oval('Hair',0,.161,1.912,.133,.128,.127)
        oval('Trim',0,.138,1.85,.112,.124,.026)
        for s in [-1,1]:
            oval('Hair',s*.201,.021,1.691,.051,.139,.164)
            oval('Hair',s*.102,-.121,1.827,.139,.096,.087,tilt=-s*.33)
    elif style==3:
        oval('Hair',0,0,1.834,.235,.217,.134)
        for i in range(5):oval('Hair',-.146+i*.072,-.151,1.787+.018*i,.078,.071,.068,tilt=.42)
    elif style==4:
        loft([(0,0,1.763,.243,.222),(0,0,1.875,.24,.217),(0,0,1.972,.159,.15),(0,0,1.986,.07,.06)],'Trim')
        loft([(0,0,1.759,.252,.232),(0,0,1.83,.252,.232)],'Trim')
        loft([(0,0,z,.253,.234) for z in [1.78,1.797]],'Top')
        oval('Trim',0,0,2.018,.071,.071,.065)
    else:
        oval('Hair',0,0,1.813,.232,.214,.136)
        for s in [-1,1]:
            loft([(s*.18,.06,1.378,.048,.09),(s*.21,.044,1.47,.078,.123),(s*.212,.038,1.651,.063,.13),(s*.19,.013,1.82,.046,.114)],'Hair')
            oval('Hair',s*.097,-.154,1.817,.124,.07,.073,tilt=s*.29)
    finish('Style'+str(style))
rig.animation_data_create()
# Only use the existing six legacy clips when no corresponding Mixamo
# motion is staged. Never export the reference skeleton or another mesh.
import runpy
motion=runpy.run_path(os.path.abspath('art/retarget.py'))
for name,frames in [('Idle',100),('Walk',30),('Run',20),('Turn',24),('Sit',90),('Reach',24)]:
    source=os.path.abspath('art/mixamo/'+name+'.fbx')
    if os.path.isfile(source):
        motion['bake'](source,rig,name)
        continue
    action=bpy.data.actions.new(name)
    rig.animation_data.action=action
    for frame in range(0,frames+1,2):
        p=frame*2*pi/frames
        amp={'Walk':1,'Run':1.52,'Turn':.32}.get(name,0)
        run=name=='Run';sit=name=='Sit';reach=sin(p*.5)**2 if name=='Reach' else 0
        def pose(b,x=0,y=0,z=0,dz=0):
            pb=rig.pose.bones[b]
            q=pb.bone.matrix_local.to_quaternion()
            pb.rotation_quaternion=q.inverted()@Euler((x,y,z)).to_quaternion()@q
            pb.location=q.inverted()@Vector((0,0,dz))
            pb.keyframe_insert('rotation_quaternion',frame=frame)
            pb.keyframe_insert('location',frame=frame)
        travel=frame/frames%.5
        drop=-.065-.022*cos(p*2)
        if run:drop=-.104+.038*sin(travel*pi/.27) if travel<.27 else -.104+.098*sin((travel-.27)*pi/.23)
        if name=='Turn':drop=-.023+.005*cos(p*2)
        pose('hips',z=.05*amp*sin(p),dz=-.286 if sit else drop if amp else -.012+.006*sin(p))
        pose('spine',.04+.01*sin(p)+.19*run+.145*reach,y=.035*amp*cos(p),z=-.17*amp*sin(p))
        pose('head',-.03-.128*run+.04*sin(p),z=.07*sin(p)+(.27*sin(p) if name=='Turn' else 0))
        for s,k in [(-1,'L'),(1,'R')]:
            bend=max(0,s*cos(p))
            hip,knee,ankle=(-1.55,1.57,0.) if sit else (0.,0.,0.)
            if amp:
                # Two-link sagittal solve. The sole runs at ground speed in stance.
                t=(frame/frames+(.5 if s<0 else 0))%1
                contact=.27 if run else .5
                stride={'Turn':.31,'Walk':1.38,'Run':2.69}[name]
                if t<contact:
                    f=(contact*.5-t)*stride
                    lift=0.
                else:
                    u=(t-contact)/(1-contact)
                    f=-contact*.5*stride*cos(pi*u)
                    lift=(.28 if run else .135)*sin(pi*u)**2
                d=.725+drop-lift
                r=min(.724,math.hypot(f,d))
                angle=math.atan2(-f,d)
                hip=angle-math.acos(max(-1,min(1,(.37**2+r*r-.355**2)/(.74*r))))+.059
                knee=pi-math.acos(max(-1,min(1,(.37**2+.355**2-r*r)/(.74*.355))))-.121
                ankle=-hip-knee+.27*lift
            pose('thigh'+k,hip)
            pose('shin'+k,knee)
            pose('foot'+k,ankle)
            pose('arm'+k,-.243 if sit else .41*s*amp*cos(p)-1.26*reach*(s==1)+.024*s*cos(p), .146*s if sit else -.032*s)
            pose('elbow'+k,-.91 if sit else -.12-.79*run-.2*amp*bend-.44*reach*(s==1))
            pose('hand'+k,-.07)
    rig.animation_data.action=None
    tr=rig.animation_data.nla_tracks.new()
    tr.name=name
    tr.strips.new(name,0,action)
scene.frame_set(0)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('art/locals.blend'),compress=True)
# One surface per modular piece at runtime. The second UV's horizontal
# coordinate indexes the palette. The editable .blend retains all materials.
for o in scene.objects:
    if o.type!='MESH':continue
    mesh=o.data
    lut=mesh.uv_layers.new(name='Palette')
    for poly in mesh.polygons:
        index=list(colors).index(mesh.materials[poly.material_index].name)
        for i in poly.loop_indices:lut.data[i].uv=((index+.5)/16,.5)
    mesh.materials.clear()
    mesh.materials.append(mats['White'])
bpy.ops.export_scene.gltf(filepath=os.path.abspath('assets/locals.glb'),export_animation_mode='NLA_TRACKS',export_force_sampling=True,export_optimize_animation_size=True)
