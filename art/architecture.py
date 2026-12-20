"""Original HOTSO modules. Run from project root with Blender in background.
Godot metres, local +Z toward the street. Each named mesh has a shared origin.
"""
from pathlib import Path
from math import cos, sin, pi, tau
import bpy
import bmesh

root=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
verts,faces=[],[]

def vertex(p):
    x,y,z=p
    verts.append((x,-z,y))
    return len(verts)-1

def solid(rows, caps=True):
    rings=[[vertex(v) for v in row] for row in rows]
    for a,b in zip(rings,rings[1:]):
        for i in range(len(a)):
            faces.append((a[i-1],a[i],b[i],b[i-1]))
    if caps:
        faces.extend([tuple(reversed(rings[0])),tuple(rings[-1])])

def sweep(profile,z0,z1):
    solid([[(x,y,z) for x,y in profile] for z in (z0,z1)])

def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.validate()
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    ob=bpy.data.objects.new(name,mesh)
    bpy.context.scene.collection.objects.link(ob)
    print(name,len(mesh.polygons),'triangles')
    verts.clear()
    faces.clear()

# An arch band with a recessed inner lip and a flared keystone.
for r,w,d in [(.40,.086,.12),(.467,.033,.175)]:
    solid([[(s*cos(t),s*sin(t),z) for s,z in [(r,0),(r+w,0),(r+w,d),(r,d)]]
           for t in [pi*i/24 for i in range(25)]])
sweep([(-.026,.388),(.026,.388),(.043,.522),(-.043,.522)],.08,.212)
finish('Archivolt')
sweep([(-.5,0),(.5,0),(0,1)],-1,0)
finish('Gable')
# Quarter-round shop canopy. The open underside has its own return edge.
solid([[(-.5,s*cos(t),s*sin(t)),(.5,s*cos(t),s*sin(t)),(.5,(s-.055)*cos(t),(s-.055)*sin(t)),(-.5,(s-.055)*cos(t),(s-.055)*sin(t))]
       for s in [1.] for t in [i*pi/24 for i in range(13)]])
finish('Hood')
# Deep bullnose, scaled in plan and used as balcony slabs and seats.
def rounded(rx,rz,r,y):
    return [(sx*(rx-r)+r*cos(t),y,sz*(rz-r)+r*sin(t))
            for i,(sx,sz) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)])
            for t in [(i+j/4)*pi/2 for j in range(5)]]
solid([rounded(.5-k,.5-k,.13,y) for y,k in [(-.5,.034),(-.31,0),(.31,0),(.5,.02)]])
finish('Bullnose')
# Louver assembly with chamfered folded fins.
for j in range(10):
    y=.098*j
    solid([[(x,y,z) for y,z in [(y,.01),(y+.024,0),(y+.093,.071),(y+.07,.087)]] for x in [-.5,.5]])
finish('Louvers')
# Glazed transom with clipped upper corners.
sweep([(-.5,0),(.5,0),(.5,.77),(.38,1),(-.38,1),(-.5,.77)],-.5,.5)
finish('Transom')
# Turned iron pedestal, fluted at the lower collar.
def turned(profile,n=16):
    solid([[(r*cos(i*tau/n),y,r*sin(i*tau/n)) for i in range(n)] for y,r in profile])
turned([(0,.15),(.07,.15),(.09,.12),(.15,.12),(.22,.074),(.52,.062),(.56,.077),(.6,.067),(.88,.047),(.92,.09),(.97,.09),(1,.123)],12)
finish('Spindle')
turned([(0,.14),(.062,.144),(.09,.214),(.16,.245),(.51,.22),(.54,.26),(.585,.26),(.6,.22),(.58,.18)],12)
finish('Urn')
# Profiled factory ventilator with rain cowl.
turned([(0,.5),(.055,.5),(.09,.36),(.56,.36),(.59,.43),(.7,.43),(.73,.34),(.84,.34),(.86,.5),(.93,.48),(1,.14)])
finish('Cowl')
# Hand-folded leaves arranged in three whorls, without billboards.
for i in range(15):
    a=i*2.4
    h=.42+.52*(i/15)+.06*sin(3*i)
    r=.55-.31*(i/15)
    def leaf(t,side,fold):
        u=.122*sin(t*pi)**.64*side
        v=r*t**1.29
        return (cos(a)*v-sin(a)*u, h*(1.68*t-.68*t*t)+fold*sin(t*pi),sin(a)*v+cos(a)*u)
    solid([[leaf(t,s,f) for s,f in [(0,.054),(1,0),(0,.039),(-1,0)]]
           for t in [.025,.28,.52,.78,.995]])
finish('Rosette')
# The two district markers use this curved, tapered sail in opposing pairs.
solid([[(t*t*.55+u*(1-t)*.85,t,.26*sin(pi*t)*(1-u*u)+v)
         for u,v in [(-1,0),(-.5,0),(0,0),(.5,0),(1,0),(1,-.035),(.5,-.035),(0,-.035),(-.5,-.035),(-1,-.035)]]
       for t in [i/12.15 for i in range(13)]])
finish('Sail')
# Industrial roof tooth with a shallow pitch and a steep north light.
sweep([(-.5,0),(.5,0),(.361,1)],-1,0)
finish('Sawtooth')
# Lay the catalogue out for editing. Godot takes each mesh in local space.
for i,ob in enumerate(bpy.context.scene.objects):
    ob.location=((i%4)*2.25,(i//4)*2.45,0)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art/architecture.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'assets/architecture.glb'),export_animations=False,export_materials='NONE')
