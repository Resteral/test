import bpy
import math
from mathutils import Euler

# --- Setup ---
scene = bpy.context.scene
scene.frame_start = 1
scene.frame_end = 120
scene.frame_current = 1

arm = bpy.data.objects.get("CharacterArmature")
if not arm:
    print("ERROR: No armature found!")
    raise Exception("ERROR: No armature found! Please make sure your character model is imported and the armature is named 'CharacterArmature'")

# Verify pose bones exist
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode='POSE')

pose = arm.pose

# Get all bones we need
bones = {}
bone_names = [
    "Hips", "Spine", "Chest", "Neck", "Head",
    "Thigh.L", "Shin.L", "Foot.L",
    "Thigh.R", "Shin.R", "Foot.R",
    "UpperArm.L", "ForeArm.L", "Hand.L",
    "UpperArm.R", "ForeArm.R", "Hand.R"
]

for bn in bone_names:
    bones[bn] = pose.bones.get(bn)
    if not bones[bn]:
        print(f"WARNING: Bone {bn} not found!")

def set_keyframe(bone, frame):
    """Set keyframes on location and rotation for a bone."""
    bone.keyframe_insert(data_path="location", frame=frame)
    bone.keyframe_insert(data_path="rotation_euler", frame=frame)

def reset_all_bones():
    """Reset all bones to rest pose."""
    for bn, bone in bones.items():
        if bone:
            bone.location = (0, 0, 0)
            bone.rotation_euler = (0, 0, 0)
            bone.scale = (1, 1, 1)

# ---- POSE 1: Frame 1 - Standing idle (rest pose) ----
reset_all_bones()
for bn, bone in bones.items():
    if bone:
        set_keyframe(bone, 1)

# ---- POSE 2: Frame 20 - Starting to crouch ----
# Hips lower
if bones["Hips"]:
    bones["Hips"].location = (0, 0, -0.2)
    set_keyframe(bones["Hips"], 20)

# Knees bend
if bones["Thigh.L"]:
    bones["Thigh.L"].rotation_euler = (math.radians(25), 0, 0)
    set_keyframe(bones["Thigh.L"], 20)
if bones["Thigh.R"]:
    bones["Thigh.R"].rotation_euler = (math.radians(25), 0, 0)
    set_keyframe(bones["Thigh.R"], 20)

if bones["Shin.L"]:
    bones["Shin.L"].rotation_euler = (math.radians(-40), 0, 0)
    set_keyframe(bones["Shin.L"], 20)
if bones["Shin.R"]:
    bones["Shin.R"].rotation_euler = (math.radians(-40), 0, 0)
    set_keyframe(bones["Shin.R"], 20)

# Spine tilts forward slightly
if bones["Spine"]:
    bones["Spine"].rotation_euler = (math.radians(10), 0, 0)
    set_keyframe(bones["Spine"], 20)

# Arms start coming up
if bones["UpperArm.R"]:
    bones["UpperArm.R"].rotation_euler = (math.radians(-30), 0, math.radians(40))
    set_keyframe(bones["UpperArm.R"], 20)
if bones["UpperArm.L"]:
    bones["UpperArm.L"].rotation_euler = (math.radians(-20), 0, math.radians(-30))
    set_keyframe(bones["UpperArm.L"], 20)

# ---- POSE 3: Frame 40 - Full crouch behind car ----
# Hips drop low
if bones["Hips"]:
    bones["Hips"].location = (0, 0, -0.5)
    set_keyframe(bones["Hips"], 40)

# Knees bend more
if bones["Thigh.L"]:
    bones["Thigh.L"].rotation_euler = (math.radians(50), 0, 0)
    set_keyframe(bones["Thigh.L"], 40)
if bones["Thigh.R"]:
    bones["Thigh.R"].rotation_euler = (math.radians(50), 0, 0)
    set_keyframe(bones["Thigh.R"], 40)

if bones["Shin.L"]:
    bones["Shin.L"].rotation_euler = (math.radians(-70), 0, 0)
    set_keyframe(bones["Shin.L"], 40)
if bones["Shin.R"]:
    bones["Shin.R"].rotation_euler = (math.radians(-70), 0, 0)
    set_keyframe(bones["Shin.R"], 40)

# Spine hunches
if bones["Spine"]:
    bones["Spine"].rotation_euler = (math.radians(20), 0, 0)
    set_keyframe(bones["Spine"], 40)
if bones["Chest"]:
    bones["Chest"].rotation_euler = (math.radians(15), 0, 0)
    set_keyframe(bones["Chest"], 40)

# Head ducks
if bones["Head"]:
    bones["Head"].rotation_euler = (math.radians(15), 0, 0)
    set_keyframe(bones["Head"], 40)

# Arms pulled in tight to body
if bones["UpperArm.R"]:
    bones["UpperArm.R"].rotation_euler = (math.radians(-10), 0, math.radians(50))
    set_keyframe(bones["UpperArm.R"], 40)
if bones["ForeArm.R"]:
    bones["ForeArm.R"].rotation_euler = (math.radians(-60), 0, 0)
    set_keyframe(bones["ForeArm.R"], 40)
if bones["UpperArm.L"]:
    bones["UpperArm.L"].rotation_euler = (math.radians(-10), 0, math.radians(-40))
    set_keyframe(bones["UpperArm.L"], 40)
if bones["ForeArm.L"]:
    bones["ForeArm.L"].rotation_euler = (math.radians(-50), 0, 0)
    set_keyframe(bones["ForeArm.L"], 40)

# ---- POSE 4: Frame 55 - Hold crouch (tension before pop-up) ----
# Same as frame 40, just hold
for bn, bone in bones.items():
    if bone:
        set_keyframe(bone, 55)

# ---- POSE 5: Frame 70 - Pop up! Rising from crouch ----
# Hips come up partially
if bones["Hips"]:
    bones["Hips"].location = (0, 0, -0.25)
    set_keyframe(bones["Hips"], 70)

# Knees extend a bit
if bones["Thigh.L"]:
    bones["Thigh.L"].rotation_euler = (math.radians(35), 0, 0)
    set_keyframe(bones["Thigh.L"], 70)
if bones["Thigh.R"]:
    bones["Thigh.R"].rotation_euler = (math.radians(35), 0, 0)
    set_keyframe(bones["Thigh.R"], 70)

if bones["Shin.L"]:
    bones["Shin.L"].rotation_euler = (math.radians(-50), 0, 0)
    set_keyframe(bones["Shin.L"], 70)
if bones["Shin.R"]:
    bones["Shin.R"].rotation_euler = (math.radians(-50), 0, 0)
    set_keyframe(bones["Shin.R"], 70)

# Spine straightens
if bones["Spine"]:
    bones["Spine"].rotation_euler = (math.radians(5), 0, 0)
    set_keyframe(bones["Spine"], 70)
if bones["Chest"]:
    bones["Chest"].rotation_euler = (math.radians(5), 0, 0)
    set_keyframe(bones["Chest"], 70)

# Head looks up over car
if bones["Head"]:
    bones["Head"].rotation_euler = (math.radians(-10), 0, 0)
    set_keyframe(bones["Head"], 70)

# RIGHT arm extends forward to shoot (gun hand)
if bones["UpperArm.R"]:
    bones["UpperArm.R"].rotation_euler = (math.radians(-80), math.radians(-10), math.radians(60))
    set_keyframe(bones["UpperArm.R"], 70)
if bones["ForeArm.R"]:
    bones["ForeArm.R"].rotation_euler = (math.radians(-15), 0, 0)
    set_keyframe(bones["ForeArm.R"], 70)
if bones["Hand.R"]:
    bones["Hand.R"].rotation_euler = (0, 0, 0)
    set_keyframe(bones["Hand.R"], 70)

# LEFT arm supports (underneath)
if bones["UpperArm.L"]:
    bones["UpperArm.L"].rotation_euler = (math.radians(-70), math.radians(10), math.radians(-50))
    set_keyframe(bones["UpperArm.L"], 70)
if bones["ForeArm.L"]:
    bones["ForeArm.L"].rotation_euler = (math.radians(-30), 0, 0)
    set_keyframe(bones["ForeArm.L"], 70)

# ---- POSE 6: Frame 80 - Peak shooting stance (fully extended) ----
# Hips steady
if bones["Hips"]:
    bones["Hips"].location = (0, 0, -0.2)
    set_keyframe(bones["Hips"], 80)

# Legs braced
if bones["Thigh.L"]:
    bones["Thigh.L"].rotation_euler = (math.radians(30), 0, 0)
    set_keyframe(bones["Thigh.L"], 80)
if bones["Thigh.R"]:
    bones["Thigh.R"].rotation_euler = (math.radians(30), 0, 0)
    set_keyframe(bones["Thigh.R"], 80)
if bones["Shin.L"]:
    bones["Shin.L"].rotation_euler = (math.radians(-45), 0, 0)
    set_keyframe(bones["Shin.L"], 80)
if bones["Shin.R"]:
    bones["Shin.R"].rotation_euler = (math.radians(-45), 0, 0)
    set_keyframe(bones["Shin.R"], 80)

# Spine slight lean for recoil ready
if bones["Spine"]:
    bones["Spine"].rotation_euler = (math.radians(8), 0, 0)
    set_keyframe(bones["Spine"], 80)
if bones["Chest"]:
    bones["Chest"].rotation_euler = (math.radians(3), 0, math.radians(-5))
    set_keyframe(bones["Chest"], 80)

# Head alert, looking at target
if bones["Head"]:
    bones["Head"].rotation_euler = (math.radians(-5), math.radians(-10), 0)
    set_keyframe(bones["Head"], 80)

# Arms fully extended shooting
if bones["UpperArm.R"]:
    bones["UpperArm.R"].rotation_euler = (math.radians(-85), math.radians(-15), math.radians(55))
    set_keyframe(bones["UpperArm.R"], 80)
if bones["ForeArm.R"]:
    bones["ForeArm.R"].rotation_euler = (math.radians(-10), 0, 0)
    set_keyframe(bones["ForeArm.R"], 80)
if bones["UpperArm.L"]:
    bones["UpperArm.L"].rotation_euler = (math.radians(-75), math.radians(15), math.radians(-55))
    set_keyframe(bones["UpperArm.L"], 80)
if bones["ForeArm.L"]:
    bones["ForeArm.L"].rotation_euler = (math.radians(-25), 0, 0)
    set_keyframe(bones["ForeArm.L"], 80)

# ---- POSE 7: Frame 90 - Recoil kick ----
# Small recoil through body
if bones["Hips"]:
    bones["Hips"].location = (0, -0.03, -0.18)
    set_keyframe(bones["Hips"], 90)

if bones["Chest"]:
    bones["Chest"].rotation_euler = (math.radians(8), 0, math.radians(-5))
    set_keyframe(bones["Chest"], 90)

# Arms kick back slightly (recoil)
if bones["ForeArm.R"]:
    bones["ForeArm.R"].rotation_euler = (math.radians(5), 0, 0)
    set_keyframe(bones["ForeArm.R"], 90)
if bones["Hand.R"]:
    bones["Hand.R"].rotation_euler = (math.radians(5), 0, 0)
    set_keyframe(bones["Hand.R"], 90)

# ---- POSE 8: Frame 100 - Second shot (re-aim) ----
# Back to shooting stance
if bones["Hips"]:
    bones["Hips"].location = (0, 0, -0.2)
    set_keyframe(bones["Hips"], 100)

if bones["Chest"]:
    bones["Chest"].rotation_euler = (math.radians(3), 0, math.radians(-5))
    set_keyframe(bones["Chest"], 100)

if bones["ForeArm.R"]:
    bones["ForeArm.R"].rotation_euler = (math.radians(-10), 0, 0)
    set_keyframe(bones["ForeArm.R"], 100)
if bones["Hand.R"]:
    bones["Hand.R"].rotation_euler = (0, 0, 0)
    set_keyframe(bones["Hand.R"], 100)

# ---- POSE 9: Frame 110 - Recoil again ----
if bones["Hips"]:
    bones["Hips"].location = (0, -0.03, -0.18)
    set_keyframe(bones["Hips"], 110)

if bones["Chest"]:
    bones["Chest"].rotation_euler = (math.radians(8), 0, math.radians(-5))
    set_keyframe(bones["Chest"], 110)

if bones["ForeArm.R"]:
    bones["ForeArm.R"].rotation_euler = (math.radians(5), 0, 0)
    set_keyframe(bones["ForeArm.R"], 110)

# ---- POSE 10: Frame 120 - Hold shooting pose (end) ----
if bones["Hips"]:
    bones["Hips"].location = (0, 0, -0.2)
    set_keyframe(bones["Hips"], 120)

if bones["Chest"]:
    bones["Chest"].rotation_euler = (math.radians(3), 0, math.radians(-5))
    set_keyframe(bones["Chest"], 120)

if bones["ForeArm.R"]:
    bones["ForeArm.R"].rotation_euler = (math.radians(-10), 0, 0)
    set_keyframe(bones["ForeArm.R"], 120)

# Make sure all bones have keyframes at frame 120 too
for bn, bone in bones.items():
    if bone:
        set_keyframe(bone, 120)

bpy.ops.object.mode_set(mode='OBJECT')

# Set playback
scene.frame_current = 1

# Add muzzle flash light effect (will be animated)
bpy.ops.object.light_add(type='POINT', location=(0, 0, 0))
muzzle = bpy.context.active_object
muzzle.name = "MuzzleFlash"
muzzle.data.energy = 0
muzzle.data.color = (1.0, 0.8, 0.3)
muzzle.parent = arm
muzzle.parent_type = 'BONE'
muzzle.parent_bone = 'Hand.R'
muzzle.matrix_parent_inverse = arm.matrix_world.inverted()
muzzle.location = (0, 0.3, 0.05)

# Animate muzzle flash
muzzle.data.keyframe_insert(data_path="energy", frame=85)
muzzle.data.energy = 500
muzzle.data.keyframe_insert(data_path="energy", frame=88)
muzzle.data.energy = 0
muzzle.data.keyframe_insert(data_path="energy", frame=91)

muzzle.data.energy = 0
muzzle.data.keyframe_insert(data_path="energy", frame=103)
muzzle.data.energy = 400
muzzle.data.keyframe_insert(data_path="energy", frame=106)
muzzle.data.energy = 0
muzzle.data.keyframe_insert(data_path="energy", frame=109)

print("Animation created! 120 frames of crouch-and-shoot action.")
