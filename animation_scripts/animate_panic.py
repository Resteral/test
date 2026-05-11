import bpy
import math
import mathutils

scene = bpy.context.scene
scene.frame_start = 1
scene.frame_end = 180
scene.frame_current = 1

arm = bpy.data.objects.get("CharacterArmature")
if not arm:
    print("ERROR: No armature found!")
    raise Exception("No armature")

# Clear all existing keyframes on the armature
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode='POSE')

pose = arm.pose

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

# Clear existing animation data
if arm.animation_data:
    arm.animation_data.action = None
action = bpy.data.actions.new("PanicShootAction")
arm.animation_data_create()
arm.animation_data.action = action

# Also clear old actions
for a in bpy.data.actions:
    if a.name != "PanicShootAction" and "Shoot" in a.name or "crouch" in a.name.lower():
        bpy.data.actions.remove(a)

def kf(bone, frame):
    bone.keyframe_insert(data_path="location", frame=frame)
    bone.keyframe_insert(data_path="rotation_euler", frame=frame)

def r(deg):
    return math.radians(deg)

# ========================================
# POSE 1: Frame 1 - Standing, then startled (hears something)
# ========================================
for bn, bone in bones.items():
    bone.location = (0, 0, 0)
    bone.rotation_euler = (0, 0, 0)

# Slight nervous stance
bones["Hips"].location = (0, 0, 0)
bones["Spine"].rotation_euler = (r(5), 0, 0)
bones["Head"].rotation_euler = (r(-5), r(10), 0)  # Looking around nervously
for bn, bone in bones.items():
    kf(bone, 1)

# ========================================
# POSE 2: Frame 8 - Startled flinch! Something spooks them
# ========================================
bones["Hips"].location = (0, 0.05, -0.05)
bones["Spine"].rotation_euler = (r(-8), 0, r(5))
bones["Chest"].rotation_euler = (r(-5), 0, r(-8))
bones["Head"].rotation_euler = (r(10), r(-15), r(-5))  # Head snaps to the side
bones["UpperArm.L"].rotation_euler = (r(10), 0, r(-20))  # Arms flinch up
bones["UpperArm.R"].rotation_euler = (r(10), 0, r(25))
for bn, bone in bones.items():
    kf(bone, 8)

# ========================================
# POSE 3: Frame 15 - Panic! Stumble backward
# ========================================
bones["Hips"].location = (-0.08, -0.05, -0.1)
bones["Spine"].rotation_euler = (r(12), 0, r(-4))
bones["Chest"].rotation_euler = (r(8), 0, r(6))
bones["Head"].rotation_euler = (r(-8), r(5), r(3))
# Legs scramble
bones["Thigh.L"].rotation_euler = (r(20), 0, r(-5))
bones["Shin.L"].rotation_euler = (r(-30), 0, 0)
bones["Thigh.R"].rotation_euler = (r(35), r(5), r(5))
bones["Shin.R"].rotation_euler = (r(-45), 0, 0)
# Arms windmill a bit
bones["UpperArm.L"].rotation_euler = (r(-30), 0, r(-40))
bones["ForeArm.L"].rotation_euler = (r(-60), 0, 0)
bones["UpperArm.R"].rotation_euler = (r(20), 0, r(50))
bones["ForeArm.R"].rotation_euler = (r(-40), 0, 0)
for bn, bone in bones.items():
    kf(bone, 15)

# ========================================
# POSE 4: Frame 22 - Stumble the other way, off-balance
# ========================================
bones["Hips"].location = (0.06, 0.08, -0.15)
bones["Spine"].rotation_euler = (r(8), 0, r(8))
bones["Chest"].rotation_euler = (r(5), 0, r(-10))
bones["Head"].rotation_euler = (r(5), r(-20), r(-8))
bones["Thigh.L"].rotation_euler = (r(40), r(-5), r(8))
bones["Shin.L"].rotation_euler = (r(-55), 0, 0)
bones["Thigh.R"].rotation_euler = (r(15), 0, r(-6))
bones["Shin.R"].rotation_euler = (r(-20), 0, 0)
bones["UpperArm.L"].rotation_euler = (r(30), 0, r(-15))
bones["ForeArm.L"].rotation_euler = (r(-30), 0, 0)
bones["UpperArm.R"].rotation_euler = (r(-15), 0, r(35))
bones["ForeArm.R"].rotation_euler = (r(-70), 0, 0)
for bn, bone in bones.items():
    kf(bone, 22)

# ========================================
# POSE 5: Frame 30 - Ducking down in fear, scrambling toward car
# ========================================
bones["Hips"].location = (-0.05, 0.1, -0.35)
bones["Spine"].rotation_euler = (r(25), 0, r(-3))
bones["Chest"].rotation_euler = (r(20), 0, r(5))
bones["Neck"].rotation_euler = (r(10), r(-8), 0)
bones["Head"].rotation_euler = (r(15), r(10), r(5))  # Turtling head down
bones["Thigh.L"].rotation_euler = (r(55), r(-8), r(10))
bones["Shin.L"].rotation_euler = (r(-75), 0, 0)
bones["Thigh.R"].rotation_euler = (r(45), r(5), r(-8))
bones["Shin.R"].rotation_euler = (r(-60), 0, 0)
# Arms pulling in protectively
bones["UpperArm.L"].rotation_euler = (r(-5), 0, r(-45))
bones["ForeArm.L"].rotation_euler = (r(-80), 0, 0)
bones["UpperArm.R"].rotation_euler = (r(-5), 0, r(45))
bones["ForeArm.R"].rotation_euler = (r(-75), 0, 0)
for bn, bone in bones.items():
    kf(bone, 30)

# ========================================
# POSE 6: Frame 38 - Full cower behind car, shaking
# ========================================
bones["Hips"].location = (0.03, 0.05, -0.5)
bones["Spine"].rotation_euler = (r(30), 0, r(4))
bones["Chest"].rotation_euler = (r(25), 0, r(-8))
bones["Neck"].rotation_euler = (r(15), r(5), 0)
bones["Head"].rotation_euler = (r(20), r(-15), r(-5))
bones["Thigh.L"].rotation_euler = (r(60), r(-5), r(12))
bones["Shin.L"].rotation_euler = (r(-80), 0, 0)
bones["Thigh.R"].rotation_euler = (r(55), r(8), r(-10))
bones["Shin.R"].rotation_euler = (r(-75), 0, 0)
# Arms wrapped around self
bones["UpperArm.L"].rotation_euler = (r(5), 0, r(-35))
bones["ForeArm.L"].rotation_euler = (r(-90), 0, r(15))
bones["UpperArm.R"].rotation_euler = (r(5), 0, r(30))
bones["ForeArm.R"].rotation_euler = (r(-85), 0, r(-15))
for bn, bone in bones.items():
    kf(bone, 38)

# ========================================
# POSE 7: Frame 43 - Nervous shake 1 (shift weight)
# ========================================
bones["Hips"].location = (-0.04, 0.02, -0.48)
bones["Spine"].rotation_euler = (r(28), 0, r(-5))
bones["Head"].rotation_euler = (r(18), r(12), r(8))
for bn, bone in bones.items():
    kf(bone, 43)

# ========================================
# POSE 8: Frame 48 - Nervous shake 2 (shift back)
# ========================================
bones["Hips"].location = (0.05, 0.06, -0.52)
bones["Spine"].rotation_euler = (r(32), 0, r(7))
bones["Head"].rotation_euler = (r(22), r(-8), r(-6))
for bn, bone in bones.items():
    kf(bone, 48)

# ========================================
# POSE 9: Frame 53 - Sudden flinch! Head ducks
# ========================================
bones["Hips"].location = (0.02, 0.04, -0.55)
bones["Spine"].rotation_euler = (r(35), 0, r(3))
bones["Chest"].rotation_euler = (r(30), 0, r(-5))
bones["Neck"].rotation_euler = (r(20), r(-10), 0)
bones["Head"].rotation_euler = (r(30), r(5), r(10))  # Head tucks hard
for bn, bone in bones.items():
    kf(bone, 53)

# ========================================
# POSE 10: Frame 60 - Desperate reach for gun
# ========================================
bones["Hips"].location = (0.03, 0.03, -0.45)
bones["Spine"].rotation_euler = (r(25), 0, r(-6))
bones["Chest"].rotation_euler = (r(18), 0, r(10))
bones["Head"].rotation_euler = (r(15), r(15), r(-3))
# Right arm fumbles for gun
bones["UpperArm.R"].rotation_euler = (r(-20), r(10), r(50))
bones["ForeArm.R"].rotation_euler = (r(-60), 0, r(-10))
bones["Hand.R"].rotation_euler = (r(-20), 0, r(15))
# Left arm braces
bones["UpperArm.L"].rotation_euler = (r(5), 0, r(-40))
bones["ForeArm.L"].rotation_euler = (r(-70), 0, r(10))
for bn, bone in bones.items():
    kf(bone, 60)

# ========================================
# POSE 11: Frame 68 - Gun up, still shaky, peeking over car
# ========================================
bones["Hips"].location = (-0.03, 0.08, -0.3)
bones["Spine"].rotation_euler = (r(15), 0, r(-4))
bones["Chest"].rotation_euler = (r(10), 0, r(8))
bones["Neck"].rotation_euler = (r(5), r(-5), 0)
bones["Head"].rotation_euler = (r(-5), r(-10), r(-4))  # Eyes peeking over
bones["Thigh.L"].rotation_euler = (r(45), r(-5), r(8))
bones["Shin.L"].rotation_euler = (r(-65), 0, 0)
bones["Thigh.R"].rotation_euler = (r(40), r(5), r(-6))
bones["Shin.R"].rotation_euler = (r(-55), 0, 0)
# Right arm brings gun up shakily
bones["UpperArm.R"].rotation_euler = (r(-60), r(-8), r(55))
bones["ForeArm.R"].rotation_euler = (r(-40), 0, r(-5))
bones["Hand.R"].rotation_euler = (r(-10), 0, r(5))
# Left arm reaching forward to support
bones["UpperArm.L"].rotation_euler = (r(-40), r(5), r(-45))
bones["ForeArm.L"].rotation_euler = (r(-50), 0, r(10))
for bn, bone in bones.items():
    kf(bone, 68)

# ========================================
# POSE 12: Frame 75 - Pop up wild, gun raised erratically
# ========================================
bones["Hips"].location = (0.05, 0.12, -0.15)
bones["Spine"].rotation_euler = (r(8), 0, r(8))
bones["Chest"].rotation_euler = (r(5), 0, r(-12))
bones["Neck"].rotation_euler = (r(-5), r(10), 0)
bones["Head"].rotation_euler = (r(-12), r(-15), r(-6))  # Wide-eyed, scanning
bones["Thigh.L"].rotation_euler = (r(30), r(-3), r(5))
bones["Shin.L"].rotation_euler = (r(-45), 0, 0)
bones["Thigh.R"].rotation_euler = (r(35), r(5), r(-5))
bones["Shin.R"].rotation_euler = (r(-50), 0, 0)
# Gun arm jerky, not steady
bones["UpperArm.R"].rotation_euler = (r(-80), r(-15), r(50))
bones["ForeArm.R"].rotation_euler = (r(-20), r(5), r(-8))
bones["Hand.R"].rotation_euler = (r(5), 0, r(10))
bones["UpperArm.L"].rotation_euler = (r(-65), r(12), r(-55))
bones["ForeArm.L"].rotation_euler = (r(-30), 0, r(5))
for bn, bone in bones.items():
    kf(bone, 75)

# ========================================
# POSE 13: Frame 82 - First wild shot (gun kicks, body recoils)
# ========================================
bones["Hips"].location = (0.08, 0.05, -0.2)
bones["Spine"].rotation_euler = (r(10), 0, r(10))
bones["Chest"].rotation_euler = (r(12), 0, r(-8))
bones["Head"].rotation_euler = (r(5), r(-20), r(-8))  # Head jerks from shot
# Gun kicks up from recoil
bones["UpperArm.R"].rotation_euler = (r(-70), r(-10), r(55))
bones["ForeArm.R"].rotation_euler = (r(5), r(5), r(-5))
bones["Hand.R"].rotation_euler = (r(15), 0, r(8))
for bn, bone in bones.items():
    kf(bone, 82)

# ========================================
# POSE 14: Frame 88 - Scared flinch after shot, duck back down
# ========================================
bones["Hips"].location = (-0.05, -0.02, -0.4)
bones["Spine"].rotation_euler = (r(22), 0, r(-5))
bones["Chest"].rotation_euler = (r(18), 0, r(10))
bones["Head"].rotation_euler = (r(25), r(10), r(12))  # Tucks head back down
bones["Thigh.L"].rotation_euler = (r(50), r(-5), r(10))
bones["Shin.L"].rotation_euler = (r(-70), 0, 0)
bones["Thigh.R"].rotation_euler = (r(45), r(8), r(-8))
bones["Shin.R"].rotation_euler = (r(-65), 0, 0)
# Arms pull gun back in
bones["UpperArm.R"].rotation_euler = (r(-15), r(5), r(40))
bones["ForeArm.R"].rotation_euler = (r(-60), 0, r(-5))
bones["UpperArm.L"].rotation_euler = (r(0), 0, r(-30))
bones["ForeArm.L"].rotation_euler = (r(-65), 0, r(8))
for bn, bone in bones.items():
    kf(bone, 88)

# ========================================
# POSE 15: Frame 96 - Peer over again, shaking, hyperventilating sway
# ========================================
bones["Hips"].location = (0.04, 0.1, -0.32)
bones["Spine"].rotation_euler = (r(18), 0, r(6))
bones["Chest"].rotation_euler = (r(12), 0, r(-6))
bones["Head"].rotation_euler = (r(-8), r(12), r(-4))  # Peeking again
bones["Thigh.L"].rotation_euler = (r(42), r(-3), r(6))
bones["Shin.L"].rotation_euler = (r(-58), 0, 0)
bones["Thigh.R"].rotation_euler = (r(38), r(5), r(-5))
bones["Shin.R"].rotation_euler = (r(-52), 0, 0)
# Gun coming back up
bones["UpperArm.R"].rotation_euler = (r(-55), r(-10), r(52))
bones["ForeArm.R"].rotation_euler = (r(-35), 0, r(-3))
bones["UpperArm.L"].rotation_euler = (r(-45), r(8), r(-48))
bones["ForeArm.L"].rotation_euler = (r(-45), 0, r(8))
for bn, bone in bones.items():
    kf(bone, 96)

# ========================================
# POSE 16: Frame 103 - Pop up again, this time leaning far out
# ========================================
bones["Hips"].location = (0.1, 0.15, -0.18)
bones["Spine"].rotation_euler = (r(5), 0, r(-8))
bones["Chest"].rotation_euler = (r(3), 0, r(12))
bones["Neck"].rotation_euler = (r(-8), r(8), 0)
bones["Head"].rotation_euler = (r(-15), r(-18), r(-3))  # Staring down target
bones["Thigh.L"].rotation_euler = (r(28), r(-2), r(4))
bones["Shin.L"].rotation_euler = (r(-40), 0, 0)
bones["Thigh.R"].rotation_euler = (r(32), r(4), r(-4))
bones["Shin.R"].rotation_euler = (r(-48), 0, 0)
# Gun thrust forward aggressively
bones["UpperArm.R"].rotation_euler = (r(-85), r(-18), r(48))
bones["ForeArm.R"].rotation_euler = (r(-12), r(3), r(-5))
bones["Hand.R"].rotation_euler = (r(-5), 0, r(5))
bones["UpperArm.L"].rotation_euler = (r(-70), r(15), r(-50))
bones["ForeArm.L"].rotation_euler = (r(-25), 0, r(5))
for bn, bone in bones.items():
    kf(bone, 103)

# ========================================
# POSE 17: Frame 108 - Second shot! BIG recoil, body jolts
# ========================================
bones["Hips"].location = (0.06, 0.04, -0.25)
bones["Spine"].rotation_euler = (r(15), 0, r(8))
bones["Chest"].rotation_euler = (r(15), 0, r(-10))
bones["Head"].rotation_euler = (r(8), r(-25), r(-10))  # Head snaps
# Gun kicks hard
bones["UpperArm.R"].rotation_euler = (r(-65), r(-5), r(58))
bones["ForeArm.R"].rotation_euler = (r(10), r(5), r(-8))
bones["Hand.R"].rotation_euler = (r(20), 0, r(12))
for bn, bone in bones.items():
    kf(bone, 108)

# ========================================
# POSE 18: Frame 115 - Panic duck! Scramble sideways
# ========================================
bones["Hips"].location = (-0.12, 0.08, -0.45)
bones["Spine"].rotation_euler = (r(28), 0, r(-10))
bones["Chest"].rotation_euler = (r(22), 0, r(8))
bones["Head"].rotation_euler = (r(20), r(8), r(15))  # Tucked, looking scared
bones["Thigh.L"].rotation_euler = (r(55), r(-10), r(15))
bones["Shin.L"].rotation_euler = (r(-75), 0, 0)
bones["Thigh.R"].rotation_euler = (r(50), r(10), r(-12))
bones["Shin.R"].rotation_euler = (r(-70), 0, 0)
# Arms clutching gun to chest
bones["UpperArm.R"].rotation_euler = (r(5), r(8), r(35))
bones["ForeArm.R"].rotation_euler = (r(-80), 0, r(-10))
bones["UpperArm.L"].rotation_euler = (r(5), 0, r(-30))
bones["ForeArm.L"].rotation_euler = (r(-75), 0, r(12))
for bn, bone in bones.items():
    kf(bone, 115)

# ========================================
# POSE 19: Frame 125 - One more desperate peek, body trembling
# ========================================
bones["Hips"].location = (0.06, 0.12, -0.28)
bones["Spine"].rotation_euler = (r(12), 0, r(5))
bones["Chest"].rotation_euler = (r(8), 0, r(-8))
bones["Head"].rotation_euler = (r(-6), r(-12), r(-5))
bones["Thigh.L"].rotation_euler = (r(38), r(-4), r(5))
bones["Shin.L"].rotation_euler = (r(-52), 0, 0)
bones["Thigh.R"].rotation_euler = (r(35), r(4), r(-5))
bones["Shin.R"].rotation_euler = (r(-50), 0, 0)
# Gun up, wavering
bones["UpperArm.R"].rotation_euler = (r(-75), r(-12), r(52))
bones["ForeArm.R"].rotation_euler = (r(-25), r(3), r(-5))
bones["Hand.R"].rotation_euler = (r(-8), 0, r(6))
bones["UpperArm.L"].rotation_euler = (r(-55), r(10), r(-45))
bones["ForeArm.L"].rotation_euler = (r(-40), 0, r(6))
for bn, bone in bones.items():
    kf(bone, 125)

# ========================================
# POSE 20: Frame 135 - Third shot! Wild, off-balance
# ========================================
bones["Hips"].location = (0.1, 0.06, -0.22)
bones["Spine"].rotation_euler = (r(10), 0, r(12))
bones["Chest"].rotation_euler = (r(14), 0, r(-12))
bones["Head"].rotation_euler = (r(10), r(-22), r(-8))
bones["UpperArm.R"].rotation_euler = (r(-68), r(-8), r(60))
bones["ForeArm.R"].rotation_euler = (r(8), r(5), r(-10))
bones["Hand.R"].rotation_euler = (r(18), 0, r(10))
for bn, bone in bones.items():
    kf(bone, 135)

# ========================================
# POSE 21: Frame 148 - Final panic scramble, crouch low
# ========================================
bones["Hips"].location = (-0.08, 0.05, -0.55)
bones["Spine"].rotation_euler = (r(32), 0, r(-8))
bones["Chest"].rotation_euler = (r(25), 0, r(12))
bones["Head"].rotation_euler = (r(25), r(15), r(10))  # Buried in shoulders
bones["Thigh.L"].rotation_euler = (r(58), r(-8), r(12))
bones["Shin.L"].rotation_euler = (r(-78), 0, 0)
bones["Thigh.R"].rotation_euler = (r(52), r(8), r(-10))
bones["Shin.R"].rotation_euler = (r(-72), 0, 0)
bones["UpperArm.R"].rotation_euler = (r(8), r(5), r(30))
bones["ForeArm.R"].rotation_euler = (r(-85), 0, r(-8))
bones["UpperArm.L"].rotation_euler = (r(8), 0, r(-28))
bones["ForeArm.L"].rotation_euler = (r(-80), 0, r(10))
for bn, bone in bones.items():
    kf(bone, 148)

# ========================================
# POSE 22: Frame 165 - Slow tremble peek up
# ========================================
bones["Hips"].location = (0.04, 0.08, -0.35)
bones["Spine"].rotation_euler = (r(20), 0, r(3))
bones["Chest"].rotation_euler = (r(12), 0, r(-6))
bones["Head"].rotation_euler = (r(-3), r(-8), r(-3))  # Cautious peek
bones["Thigh.L"].rotation_euler = (r(45), r(-5), r(8))
bones["Shin.L"].rotation_euler = (r(-62), 0, 0)
bones["Thigh.R"].rotation_euler = (r(40), r(5), r(-6))
bones["Shin.R"].rotation_euler = (r(-56), 0, 0)
# Gun still gripped tight, held low
bones["UpperArm.R"].rotation_euler = (r(-20), r(5), r(40))
bones["ForeArm.R"].rotation_euler = (r(-55), 0, r(-5))
bones["UpperArm.L"].rotation_euler = (r(-10), 0, r(-35))
bones["ForeArm.L"].rotation_euler = (r(-55), 0, r(8))
for bn, bone in bones.items():
    kf(bone, 165)

# ========================================
# POSE 23: Frame 180 - End: frozen in fear, gun still ready
# ========================================
bones["Hips"].location = (0.05, 0.1, -0.32)
bones["Spine"].rotation_euler = (r(18), 0, r(5))
bones["Chest"].rotation_euler = (r(10), 0, r(-8))
bones["Head"].rotation_euler = (r(-5), r(-10), r(-4))
bones["Thigh.L"].rotation_euler = (r(42), r(-4), r(6))
bones["Shin.L"].rotation_euler = (r(-58), 0, 0)
bones["Thigh.R"].rotation_euler = (r(38), r(4), r(-5))
bones["Shin.R"].rotation_euler = (r(-52), 0, 0)
# Gun trembling up, still aimed
bones["UpperArm.R"].rotation_euler = (r(-65), r(-10), r(50))
bones["ForeArm.R"].rotation_euler = (r(-30), r(2), r(-5))
bones["UpperArm.L"].rotation_euler = (r(-50), r(8), r(-45))
bones["ForeArm.L"].rotation_euler = (r(-40), 0, r(6))
for bn, bone in bones.items():
    kf(bone, 180)

# ========================================
# Muzzle flash animation (3 shots)
# ========================================
muzzle = bpy.data.objects.get("MuzzleFlash")
if muzzle:
    # Shot 1 at frame 82
    muzzle.data.energy = 0
    muzzle.data.keyframe_insert(data_path="energy", frame=79)
    muzzle.data.energy = 600
    muzzle.data.keyframe_insert(data_path="energy", frame=82)
    muzzle.data.energy = 0
    muzzle.data.keyframe_insert(data_path="energy", frame=84)

    # Shot 2 at frame 108
    muzzle.data.energy = 0
    muzzle.data.keyframe_insert(data_path="energy", frame=105)
    muzzle.data.energy = 700
    muzzle.data.keyframe_insert(data_path="energy", frame=108)
    muzzle.data.energy = 0
    muzzle.data.keyframe_insert(data_path="energy", frame=111)

    # Shot 3 at frame 135
    muzzle.data.energy = 0
    muzzle.data.keyframe_insert(data_path="energy", frame=132)
    muzzle.data.energy = 500
    muzzle.data.keyframe_insert(data_path="energy", frame=135)
    muzzle.data.energy = 0
    muzzle.data.keyframe_insert(data_path="energy", frame=138)

bpy.ops.object.mode_set(mode='OBJECT')
scene.frame_current = 1

print("PANIC animation done! 180 frames of terrified stumbling and shooting.")
