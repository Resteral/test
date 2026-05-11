import bpy
import math
import random

# Add camera shake to make it feel handheld and intense
cam = bpy.data.objects.get("Camera")
if not cam:
    raise Exception("ERROR: No camera found!")

base_loc = (7.0, -4.5, 2.5)
base_rot = (math.radians(75), 0, math.radians(-30))

# Create camera animation
if not cam.animation_data:
    cam.animation_data_create()
cam_action = bpy.data.actions.new("CameraShakeAction")
cam.animation_data.action = cam_action

random.seed(42)  # Reproducible shake

for frame in range(1, 181):
    # Base shake intensity (increases during action moments)
    if frame < 10:
        intensity = 0.01
    elif frame < 30:
        intensity = 0.06  # Stumbling starts
    elif frame < 55:
        intensity = 0.04  # Crouching, nervous
    elif frame < 70:
        intensity = 0.08  # Pop up - big shake
    elif frame < 85:
        intensity = 0.12  # First shot - BIG
    elif frame < 100:
        intensity = 0.06
    elif frame < 115:
        intensity = 0.12  # Second shot - BIG
    elif frame < 140:
        intensity = 0.10  # Third shot area
    elif frame < 165:
        intensity = 0.05
    else:
        intensity = 0.03  # Calming slightly

    # Random jitter
    sx = random.gauss(0, intensity * 0.3)
    sy = random.gauss(0, intensity * 0.5)
    sz = random.gauss(0, intensity * 0.2)

    # Extra shake on shot frames
    if frame in [82, 83, 108, 109, 135, 136]:
        sx += random.gauss(0, 0.08)
        sy += random.gauss(0, 0.1)
        sz += random.gauss(0, 0.05)

    cam.location = (
        base_loc[0] + sx,
        base_loc[1] + sy,
        base_loc[2] + sz
    )

    # Slight rotation shake too
    rx = random.gauss(0, intensity * 0.005)
    ry = random.gauss(0, intensity * 0.005)
    rz = random.gauss(0, intensity * 0.003)

    cam.rotation_euler = (
        base_rot[0] + rx,
        base_rot[1] + ry,
        base_rot[2] + rz
    )

    cam.keyframe_insert(data_path="location", frame=frame)
    cam.keyframe_insert(data_path="rotation_euler", frame=frame)

# Try to set linear interpolation (API varies by Blender version)
try:
    if cam.animation_data and cam.animation_data.action:
        action = cam.animation_data.action
        # Blender 4.x+ uses layers
        if hasattr(action, 'layers'):
            for layer in action.layers:
                for strip in layer.strips:
                    if hasattr(strip, 'keyframe_points'):
                        for kf in strip.keyframe_points:
                            kf.interpolation = 'LINEAR'
except Exception:
    pass  # Shake still works without linear interpolation

bpy.context.scene.frame_current = 1
print("Camera shake added!")
