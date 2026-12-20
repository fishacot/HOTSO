"""Transfer in-place Mixamo FBX motion into the original HOTSO rig in Blender.
Called by cast.py in an empty authoring session. Never retain source meshes.
"""
import bpy
from mathutils import Matrix, Quaternion, Vector

def bake(path, target, clip):
    scene = bpy.context.scene
    current = set(scene.objects)
    bpy.ops.import_scene.fbx(filepath=path, use_anim=True, anim_offset=0,
                            ignore_leaf_bones=False, automatic_bone_orientation=False)
    imported = set(scene.objects) - current
    rigs = [o for o in imported if o.type == 'ARMATURE']
    if len(rigs) != 1 or any(o.type == 'MESH' for o in imported):
        raise ValueError('Use a single Mixamo FBX exported Without Skin')
    src = rigs[0]
    if not src.animation_data or not src.animation_data.action:
        raise ValueError('Missing motion in ' + path)
    action = src.animation_data.action
    start, end = (round(x) for x in action.frame_range)
    if end <= start:
        raise ValueError('Empty clip ' + path)
    joints = {p.name.split(':')[-1].removeprefix('mixamorig'): p for p in src.pose.bones}
    # Parent-before-child order matters when solving local rotations.
    names = {'hips':'Hips', 'spine':'Spine2', 'head':'Head'}
    for side, prefix in [('L','Left'), ('R','Right')]:
        for short, long in [('thigh','UpLeg'),('shin','Leg'),('foot','Foot'),
                            ('arm','Arm'),('elbow','ForeArm'),('hand','Hand')]:
            names[short+side] = prefix + long
    missing = set(names.values()) - joints.keys()
    if missing:
        raise ValueError('Missing skeleton joints: ' + ', '.join(sorted(missing)))
    bones = {k:joints[v] for k,v in names.items()}
    scene.frame_set(start)
    def rest(key):
        return src.matrix_world @ bones[key].bone.head_local
    z = (rest('head')-rest('hips')).normalized()
    x = (rest('thighR')-rest('thighL')).normalized()
    y = z.cross(x).normalized()
    basis = Matrix((y.cross(z), y, z)).to_quaternion()
    # Without a skin some FBX exporters store the first animated pose as
    # bind transforms. A bent leg here would offset the entire baked clip.
    for side in ['L','R']:
        for upper, lower in [('thigh','shin'), ('shin','foot')]:
            axis = (rest(upper+side)-rest(lower+side)).normalized()
            if axis.dot(z) < .94:
                raise ValueError('Expected straight legs in the FBX bind pose. Check reference transforms for ' + clip)
    ratio = .725 / (rest('thighL')-rest('footL')).length
    hip_start = src.matrix_world @ bones['hips'].head
    # The receiving model rests with arms down. Align the upper arms to the
    # source bind pose first and carry that correction through the forearms.
    reference = {}
    corrections = {}
    for key,b in bones.items():
        reference[key] = (basis @ (src.matrix_world @ b.bone.matrix_local).to_quaternion()).inverted()
        corrections[key] = Quaternion()
    pb = target.pose.bones
    for suffix in ['L','R']:
        key = 'arm'+suffix
        bind = pb[key].bone
        to_t = (bind.tail_local-bind.head_local).rotation_difference(
            basis @ (rest('elbow'+suffix)-rest(key)))
        for part in ['arm','elbow','hand']:
            corrections[part+suffix] = to_t
    for track in target.animation_data.nla_tracks:
        track.mute = True
    if action.name == clip:
        action.name = 'Reference_' + clip
    new = bpy.data.actions.new(clip)
    target.animation_data.action = new
    last = {}
    for frame in range(start,end+1):
        scene.frame_set(frame)
        rotations = {}
        for key,b in bones.items():
            bone = pb[key]
            absolute = basis @ (src.matrix_world @ b.matrix).to_quaternion()
            delta = absolute @ reference[key] @ corrections[key]
            parent = rotations[bone.parent.name] if bone.parent else Quaternion()
            bind = bone.bone.matrix_local.to_quaternion()
            q = bind.inverted() @ parent.inverted() @ delta @ bind
            if key in last and last[key].dot(q)<0:
                q.negate()
            last[key] = q.copy()
            rotations[key] = delta
            bone.rotation_quaternion = q
            bone.keyframe_insert('rotation_quaternion',frame=frame-start)
            if key=='hips':
                shift = basis @ ((src.matrix_world @ b.head)-hip_start)
                shift.x = max(-.06,min(.06,shift.x*ratio))
                shift.y = 0.
                shift.z = shift.z*ratio - (.286 if clip=='Sit' else .016)
                bone.location = bind.inverted() @ shift
                bone.keyframe_insert('location',frame=frame-start)
    target.animation_data.action = None
    for track in target.animation_data.nla_tracks:
        track.mute = False
    layer=target.animation_data.nla_tracks.new()
    layer.name=clip
    layer.strips.new(clip,0,new)
    for obj in imported:
        bpy.data.objects.remove(obj,do_unlink=True)
    if not action.users:
        bpy.data.actions.remove(action)
    bpy.context.view_layer.objects.active=target
    target.select_set(True)
    scene.frame_set(0)
    print('FBX transfer',clip,end-start+1,'samples')
