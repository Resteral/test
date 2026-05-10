import bpy
import math

# Position camera for a good action shot
cam = bpy.data.objects.get("Camera")
if cam:
    cam.location = (7.0, -4.5, 2.5)
    # Look at the character area
    direction = (-4.0, 2.5, -1.0)
    cam.rotation_euler = (math.radians(75), 0, math.radians(-30))

# Position light better
light = bpy.data.objects.get("Light")
if light:
    light.location = (5.0, -5.0, 8.0)
    light.data.energy = 2000
    light.data.type = 'SUN'

print("Camera and light set up!")
