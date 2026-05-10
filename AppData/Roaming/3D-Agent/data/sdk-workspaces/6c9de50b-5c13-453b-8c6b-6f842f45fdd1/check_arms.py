import bpy
import math

arm = bpy.data.objects.get("CharacterArmature")
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode='POSE')

for bone_name in ['UpperArm.L', 'ForeArm.L', 'Hand.L', 'UpperArm.R', 'ForeArm.R', 'Hand.R']:
    pb = arm.pose.bones.get(bone_name)
    if pb:
        locs = []
        rots = []
        for f in [1, 15, 38, 75, 82, 103, 148]:
            bpy.context.scene.frame_set(f)
            locs.append(tuple(round(v, 3) for v in pb.location))
            rots.append(tuple(round(math.degrees(v), 1) for v in pb.rotation_euler))
        print(f'{bone_name}:')
        print(f'  Locs: {locs}')
        print(f'  Rots: {rots}')
    else:
        print(f'{bone_name}: NOT FOUND')

bpy.ops.object.mode_set(mode='OBJECT')
