import bpy
import math

# Materials
def make_mat(name, color, roughness=0.5):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Roughness"].default_value = roughness
    return mat

mat_skin   = make_mat("Skin", (0.85, 0.7, 0.55, 1), 0.6)
mat_shirt  = make_mat("Shirt", (0.2, 0.35, 0.55, 1), 0.7)
mat_pants  = make_mat("Pants", (0.15, 0.13, 0.12, 1), 0.8)
mat_boot   = make_mat("Boot", (0.1, 0.08, 0.06, 1), 0.7)
mat_gun    = make_mat("Gun", (0.12, 0.12, 0.12, 1), 0.3)

# --- Create Armature ---
bpy.ops.object.armature_add(location=(3.5, -2.0, 0))
arm = bpy.context.active_object
arm.name = "CharacterArmature"
arm.show_in_front = True

# Enter edit mode to create bones
bpy.ops.object.mode_set(mode='EDIT')

edit_bones = arm.data.edit_bones

# Clear default bone
for b in list(edit_bones):
    edit_bones.remove(b)

# Helper to add bone
def add_bone(name, head, tail, parent_name=None):
    b = edit_bones.new(name)
    b.head = head
    b.tail = tail
    if parent_name:
        b.parent = edit_bones.get(parent_name)
        b.use_connect = False
    return b

# Pelvis / Hips
pelvis = add_bone("Hips", (0, 0, 1.0), (0, 0, 1.15))

# Spine
spine = add_bone("Spine", (0, 0, 1.15), (0, 0, 1.4), "Hips")

# Chest
chest = add_bone("Chest", (0, 0, 1.4), (0, 0, 1.65), "Spine")

# Neck
neck = add_bone("Neck", (0, 0, 1.65), (0, 0, 1.75), "Chest")

# Head
head = add_bone("Head", (0, 0, 1.75), (0, 0, 1.95), "Neck")

# Left leg
l_thigh = add_bone("Thigh.L", (0.12, 0, 1.0), (0.12, 0, 0.55), "Hips")
l_shin  = add_bone("Shin.L", (0.12, 0, 0.55), (0.12, 0, 0.1), "Thigh.L")
l_foot  = add_bone("Foot.L", (0.12, 0, 0.1), (0.12, 0.15, 0.02), "Shin.L")

# Right leg
r_thigh = add_bone("Thigh.R", (-0.12, 0, 1.0), (-0.12, 0, 0.55), "Hips")
r_shin  = add_bone("Shin.R", (-0.12, 0, 0.55), (-0.12, 0, 0.1), "Thigh.R")
r_foot  = add_bone("Foot.R", (-0.12, 0, 0.1), (-0.12, 0.15, 0.02), "Shin.R")

# Left arm (holding gun)
l_upper = add_bone("UpperArm.L", (0.2, 0, 1.6), (0.45, 0.1, 1.4), "Chest")
l_lower = add_bone("ForeArm.L", (0.45, 0.1, 1.4), (0.6, 0.3, 1.3), "UpperArm.L")
l_hand  = add_bone("Hand.L", (0.6, 0.3, 1.3), (0.7, 0.4, 1.25), "ForeArm.L")

# Right arm (holding gun - front hand)
r_upper = add_bone("UpperArm.R", (-0.2, 0, 1.6), (-0.45, 0.3, 1.35), "Chest")
r_lower = add_bone("ForeArm.R", (-0.45, 0.3, 1.35), (-0.6, 0.5, 1.25), "UpperArm.R")
r_hand  = add_bone("Hand.R", (-0.6, 0.5, 1.25), (-0.7, 0.6, 1.2), "ForeArm.R")

bpy.ops.object.mode_set(mode='OBJECT')

# --- Create body mesh pieces and parent to bones ---
body_parts = []

# Torso
bpy.ops.mesh.primitive_cube_add(location=(0, 0, 1.4))
torso = bpy.context.active_object
torso.name = "Torso"
torso.scale = (0.25, 0.12, 0.3)
bpy.ops.object.transform_apply(scale=True)
torso.data.materials.append(mat_shirt)

# Pelvis area
bpy.ops.mesh.primitive_cube_add(location=(0, 0, 1.07))
pelv_mesh = bpy.context.active_object
pelv_mesh.name = "PelvisMesh"
pelv_mesh.scale = (0.24, 0.11, 0.12)
bpy.ops.object.transform_apply(scale=True)
pelv_mesh.data.materials.append(mat_pants)

# Head
bpy.ops.mesh.primitive_uv_sphere_add(radius=0.13, location=(0, 0, 1.85))
head_mesh = bpy.context.active_object
head_mesh.name = "HeadMesh"
head_mesh.data.materials.append(mat_skin)

# Neck
bpy.ops.mesh.primitive_cylinder_add(radius=0.05, depth=0.1, location=(0, 0, 1.7))
neck_mesh = bpy.context.active_object
neck_mesh.name = "NeckMesh"
neck_mesh.data.materials.append(mat_skin)

# Left thigh
bpy.ops.mesh.primitive_cube_add(location=(0.12, 0, 0.775))
l_thigh_m = bpy.context.active_object
l_thigh_m.name = "ThighMesh.L"
l_thigh_m.scale = (0.09, 0.08, 0.22)
bpy.ops.object.transform_apply(scale=True)
l_thigh_m.data.materials.append(mat_pants)

# Left shin
bpy.ops.mesh.primitive_cube_add(location=(0.12, 0, 0.325))
l_shin_m = bpy.context.active_object
l_shin_m.name = "ShinMesh.L"
l_shin_m.scale = (0.07, 0.07, 0.22)
bpy.ops.object.transform_apply(scale=True)
l_shin_m.data.materials.append(mat_pants)

# Left foot/boot
bpy.ops.mesh.primitive_cube_add(location=(0.12, 0.08, 0.04))
l_foot_m = bpy.context.active_object
l_foot_m.name = "BootMesh.L"
l_foot_m.scale = (0.07, 0.12, 0.05)
bpy.ops.object.transform_apply(scale=True)
l_foot_m.data.materials.append(mat_boot)

# Right thigh
bpy.ops.mesh.primitive_cube_add(location=(-0.12, 0, 0.775))
r_thigh_m = bpy.context.active_object
r_thigh_m.name = "ThighMesh.R"
r_thigh_m.scale = (0.09, 0.08, 0.22)
bpy.ops.object.transform_apply(scale=True)
r_thigh_m.data.materials.append(mat_pants)

# Right shin
bpy.ops.mesh.primitive_cube_add(location=(-0.12, 0, 0.325))
r_shin_m = bpy.context.active_object
r_shin_m.name = "ShinMesh.R"
r_shin_m.scale = (0.07, 0.07, 0.22)
bpy.ops.object.transform_apply(scale=True)
r_shin_m.data.materials.append(mat_pants)

# Right foot/boot
bpy.ops.mesh.primitive_cube_add(location=(-0.12, 0.08, 0.04))
r_foot_m = bpy.context.active_object
r_foot_m.name = "BootMesh.R"
r_foot_m.scale = (0.07, 0.12, 0.05)
bpy.ops.object.transform_apply(scale=True)
r_foot_m.data.materials.append(mat_boot)

# Left upper arm
bpy.ops.mesh.primitive_cube_add(location=(0.325, 0.05, 1.5))
l_upper_m = bpy.context.active_object
l_upper_m.name = "UpperArmMesh.L"
l_upper_m.scale = (0.06, 0.06, 0.15)
bpy.ops.object.transform_apply(scale=True)
l_upper_m.data.materials.append(mat_shirt)

# Left forearm
bpy.ops.mesh.primitive_cube_add(location=(0.5, 0.2, 1.35))
l_lower_m = bpy.context.active_object
l_lower_m.name = "ForeArmMesh.L"
l_lower_m.scale = (0.05, 0.05, 0.13)
bpy.ops.object.transform_apply(scale=True)
l_lower_m.data.materials.append(mat_shirt)

# Left hand
bpy.ops.mesh.primitive_cube_add(location=(0.65, 0.35, 1.27))
l_hand_m = bpy.context.active_object
l_hand_m.name = "HandMesh.L"
l_hand_m.scale = (0.04, 0.04, 0.04)
bpy.ops.object.transform_apply(scale=True)
l_hand_m.data.materials.append(mat_skin)

# Right upper arm
bpy.ops.mesh.primitive_cube_add(location=(-0.325, 0.15, 1.475))
r_upper_m = bpy.context.active_object
r_upper_m.name = "UpperArmMesh.R"
r_upper_m.scale = (0.06, 0.06, 0.15)
bpy.ops.object.transform_apply(scale=True)
r_upper_m.data.materials.append(mat_shirt)

# Right forearm
bpy.ops.mesh.primitive_cube_add(location=(-0.5, 0.4, 1.3))
r_lower_m = bpy.context.active_object
r_lower_m.name = "ForeArmMesh.R"
r_lower_m.scale = (0.05, 0.05, 0.13)
bpy.ops.object.transform_apply(scale=True)
r_lower_m.data.materials.append(mat_shirt)

# Right hand
bpy.ops.mesh.primitive_cube_add(location=(-0.65, 0.55, 1.22))
r_hand_m = bpy.context.active_object
r_hand_m.name = "HandMesh.R"
r_hand_m.scale = (0.04, 0.04, 0.04)
bpy.ops.object.transform_apply(scale=True)
r_hand_m.data.materials.append(mat_skin)

# --- Gun ---
bpy.ops.mesh.primitive_cube_add(location=(-0.65, 0.75, 1.22))
gun = bpy.context.active_object
gun.name = "Gun"
gun.scale = (0.04, 0.25, 0.06)
bpy.ops.object.transform_apply(scale=True)
gun.data.materials.append(mat_gun)

# Gun barrel
bpy.ops.mesh.primitive_cylinder_add(radius=0.015, depth=0.15, location=(-0.65, 1.0, 1.22))
barrel = bpy.context.active_object
barrel.name = "GunBarrel"
barrel.rotation_euler[0] = math.pi / 2
barrel.data.materials.append(mat_gun)

# --- Parent meshes to armature with automatic weights ---
arm = bpy.data.objects.get("CharacterArmature")

mesh_to_bone = {
    "Torso": "Spine",
    "PelvisMesh": "Hips",
    "HeadMesh": "Head",
    "NeckMesh": "Neck",
    "ThighMesh.L": "Thigh.L",
    "ShinMesh.L": "Shin.L",
    "BootMesh.L": "Foot.L",
    "ThighMesh.R": "Thigh.R",
    "ShinMesh.R": "Shin.R",
    "BootMesh.R": "Foot.R",
    "UpperArmMesh.L": "UpperArm.L",
    "ForeArmMesh.L": "ForeArm.L",
    "HandMesh.L": "Hand.L",
    "UpperArmMesh.R": "UpperArm.R",
    "ForeArmMesh.R": "ForeArm.R",
    "HandMesh.R": "Hand.R",
    "Gun": "Hand.R",
    "GunBarrel": "Hand.R",
}

for mesh_name, bone_name in mesh_to_bone.items():
    obj = bpy.data.objects.get(mesh_name)
    if obj and arm:
        obj.parent = arm
        obj.parent_type = 'BONE'
        obj.parent_bone = bone_name
        # Reset the inverse parent matrix so it doesn't jump
        obj.matrix_parent_inverse = arm.matrix_world.inverted()

print("Character created with armature!")
