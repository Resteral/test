import bpy
import math

# --- Clean up existing scene (except camera/light) ---
for obj in list(bpy.data.objects):
    if obj.name not in ("Camera", "Light"):
        bpy.data.objects.remove(obj, do_unlink=True)

# --- Materials ---
def make_mat(name, color):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = color
    mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.4
    return mat

mat_body   = make_mat("CarBody", (0.15, 0.15, 0.18, 1))
mat_window = make_mat("CarWindow", (0.1, 0.12, 0.2, 0.6))
mat_window.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = 0.4
mat_tire   = make_mat("Tire", (0.05, 0.05, 0.05, 1))
mat_rim    = make_mat("Rim", (0.6, 0.6, 0.6, 1))
mat_ground = make_mat("Ground", (0.25, 0.28, 0.22, 1))
mat_headlight = make_mat("Headlight", (1.0, 0.95, 0.7, 1))

# --- Ground plane ---
bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, 0))
ground = bpy.context.active_object
ground.name = "Ground"
ground.data.materials.append(mat_ground)

# --- Car body (main box) ---
bpy.ops.mesh.primitive_cube_add(location=(0, 0, 0.5))
car_body = bpy.context.active_object
car_body.name = "CarBody"
car_body.scale = (1.8, 4.0, 0.6)
bpy.ops.object.transform_apply(scale=True)
car_body.data.materials.append(mat_body)

# Subdivide for smoother look
bpy.ops.object.modifier_add(type='BEVEL')
car_body.modifiers["Bevel"].width = 0.08
car_body.modifiers["Bevel"].segments = 4

# --- Car cabin ---
bpy.ops.mesh.primitive_cube_add(location=(0, -0.3, 1.05))
cabin = bpy.context.active_object
cabin.name = "CarCabin"
cabin.scale = (1.6, 2.2, 0.5)
bpy.ops.object.transform_apply(scale=True)
cabin.data.materials.append(mat_body)

bpy.ops.object.modifier_add(type='BEVEL')
cabin.modifiers["Bevel"].width = 0.06
cabin.modifiers["Bevel"].segments = 3

# --- Windows ---
bpy.ops.mesh.primitive_cube_add(location=(0.95, -0.3, 1.05))
win_r = bpy.context.active_object
win_r.name = "WindowRight"
win_r.scale = (0.02, 1.8, 0.4)
bpy.ops.object.transform_apply(scale=True)
win_r.data.materials.append(mat_window)

bpy.ops.mesh.primitive_cube_add(location=(-0.95, -0.3, 1.05))
win_l = bpy.context.active_object
win_l.name = "WindowLeft"
win_l.scale = (0.02, 1.8, 0.4)
bpy.ops.object.transform_apply(scale=True)
win_l.data.materials.append(mat_window)

# --- Windshield (front) ---
bpy.ops.mesh.primitive_cube_add(location=(0, 1.5, 1.05))
windshield = bpy.context.active_object
windshield.name = "Windshield"
windshield.scale = (1.5, 0.02, 0.4)
bpy.ops.object.transform_apply(scale=True)
windshield.data.materials.append(mat_window)

# --- Rear window ---
bpy.ops.mesh.primitive_cube_add(location=(0, -2.1, 1.05))
rear_win = bpy.context.active_object
rear_win.name = "RearWindow"
rear_win.scale = (1.5, 0.02, 0.4)
bpy.ops.object.transform_apply(scale=True)
rear_win.data.materials.append(mat_window)

# --- Wheels ---
wheel_positions = [
    ("WheelFR", 1.6, 2.2, 0.35),
    ("WheelFL", -1.6, 2.2, 0.35),
    ("WheelBR", 1.6, -2.2, 0.35),
    ("WheelBL", -1.6, -2.2, 0.35),
]

for name, x, y, z in wheel_positions:
    # Tire
    bpy.ops.mesh.primitive_cylinder_add(radius=0.45, depth=0.3, location=(x, y, z))
    tire = bpy.context.active_object
    tire.name = name + "_Tire"
    tire.rotation_euler[1] = math.pi / 2
    tire.data.materials.append(mat_tire)

    # Rim
    bpy.ops.mesh.primitive_cylinder_add(radius=0.25, depth=0.32, location=(x, y, z))
    rim = bpy.context.active_object
    rim.name = name + "_Rim"
    rim.rotation_euler[1] = math.pi / 2
    rim.data.materials.append(mat_rim)

# --- Headlights ---
bpy.ops.mesh.primitive_cube_add(location=(0.7, 4.01, 0.5))
hl_r = bpy.context.active_object
hl_r.name = "HeadlightR"
hl_r.scale = (0.3, 0.02, 0.15)
bpy.ops.object.transform_apply(scale=True)
hl_r.data.materials.append(mat_headlight)

bpy.ops.mesh.primitive_cube_add(location=(-0.7, 4.01, 0.5))
hl_l = bpy.context.active_object
hl_l.name = "HeadlightL"
hl_l.scale = (0.3, 0.02, 0.15)
bpy.ops.object.transform_apply(scale=True)
hl_l.data.materials.append(mat_headlight)

# --- Taillights ---
mat_taillight = make_mat("Taillight", (0.8, 0.05, 0.02, 1))
bpy.ops.mesh.primitive_cube_add(location=(0.7, -4.01, 0.5))
tl_r = bpy.context.active_object
tl_r.name = "TaillightR"
tl_r.scale = (0.3, 0.02, 0.15)
bpy.ops.object.transform_apply(scale=True)
tl_r.data.materials.append(mat_taillight)

bpy.ops.mesh.primitive_cube_add(location=(-0.7, -4.01, 0.5))
tl_l = bpy.context.active_object
tl_l.name = "TaillightL"
tl_l.scale = (0.3, 0.02, 0.15)
bpy.ops.object.transform_apply(scale=True)
tl_l.data.materials.append(mat_taillight)

print("Car created successfully!")
