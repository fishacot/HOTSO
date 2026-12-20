"""Exercise the FBX importer locally using an existing HOTSO clip.

Run in a fresh background Blender session. This test does not write project
assets and cannot validate a third-party skeleton, T pose or motion quality.
"""
import math
from pathlib import Path
import runpy
import tempfile

import bpy

root = Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(root / "locals.blend"))
scene = bpy.context.scene
rig = next(obj for obj in scene.objects if obj.type == 'ARMATURE')
source = rig.copy()
source.data = rig.data.copy()
scene.collection.objects.link(source)
source.animation_data_clear()
source.animation_data_create()
original = next(track for track in rig.animation_data.nla_tracks if track.name == 'Walk')
source.animation_data.action = original.strips[0].action.copy()
source.animation_data.action_slot = source.animation_data.action.slots[0]
start, end = map(round, source.animation_data.action.frame_range)
scene.frame_start, scene.frame_end = start, end

reference = {}
sample = ['head', 'spine', 'footR', 'thighL', 'armL', 'handR']
for frame in (start, start + (end-start)//4, start + (end-start)//2, end):
    scene.frame_set(frame)
    reference[frame] = {k: source.pose.bones[k].matrix.to_quaternion() for k in sample}
names = {'hips': 'Hips', 'spine': 'Spine2', 'head': 'Head'}
for side, label in [('L','Left'), ('R','Right')]:
    for short, long in [('thigh','UpLeg'),('shin','Leg'),('foot','Foot'),
                        ('arm','Arm'),('elbow','ForeArm'),('hand','Hand')]:
        names[short+side] = label + long
for k, v in names.items():
    source.data.bones[k].name = 'mixamorig:' + v

bpy.ops.object.select_all(action='DESELECT')
source.select_set(True)
bpy.context.view_layer.objects.active = source
# Blender writes the current orientation as the FBX rest transform for an
# unskinned armature. Keep the bind pose outside the exported frame range.
for bone in source.pose.bones:
    bone.rotation_quaternion = (1,0,0,0)
    bone.location = (0,0,0)
    bone.keyframe_insert('rotation_quaternion',frame=start-3)
    bone.keyframe_insert('location',frame=start-3)
scene.frame_set(start-3)
with tempfile.TemporaryDirectory(prefix='HOTSO-fbx-test-') as folder:
    path = str(Path(folder) / 'local-round-trip.fbx')
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True,
                             object_types={'ARMATURE'}, add_leaf_bones=False,
                             bake_anim_use_nla_strips=False,
                             bake_anim_use_all_actions=False,
                             bake_anim_simplify_factor=0.)
    bpy.data.objects.remove(source, do_unlink=True)
    objects = set(scene.objects)
    runpy.run_path(str(root / 'retarget.py'))['bake'](path, rig, 'LocalTest')
    assert objects == set(scene.objects), 'Reference nodes left behind'
    track = rig.animation_data.nla_tracks[-1]
    assert track.name == 'LocalTest'
    assert abs(track.strips[0].frame_end - (end-start)) < .1
    assert all(not t.mute for t in rig.animation_data.nla_tracks)
    worst = 0.
    for frame, expected in reference.items():
        scene.frame_set(frame-start)
        for name, q in expected.items():
            result = rig.pose.bones[name].matrix.to_quaternion()
            angle = math.degrees(q.rotation_difference(result).angle)
            if min(angle, 360.-angle) > .1:
                print('drift', frame, name, round(min(angle, 360.-angle), 3))
            worst = max(worst, min(angle, 360.-angle))
    assert reference[start]['thighL'].rotation_difference(reference[start+(end-start)//4]['thighL']).angle > .2
    print('HOTSO local FBX round trip, max angular error in degrees:', round(worst, 4))
    assert worst < 1.0, 'Unexpected rotation drift'
    print('PASS, original HOTSO Walk only, no external clips tested')
