import bpy
import json
import requests
from bpy.app.handlers import persistent

# --- CONFIGURATION ---
API_KEY = "AIzaSyAmHkxlXUwfp8ldlf85U1bEAmHykwvSa2g"
MODEL_ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent"

SYSTEM_PROMPT = """
You are the Elite 3D Agent AI Engine (Blender 5.1 Edition). 
You assist in 3D modeling, scene setup, and FiveM/Arma asset creation.
Output valid Blender 5.1 Python code (bpy) inside triple backticks: ```python ... ```.

BLENDER 5.1 RULES:
1. Use Python 3.13 features where applicable.
2. If animating, use the new VSE property names (e.g., 'duration' instead of 'frame_final_duration').
3. For sculpting, use consolidated brush properties (e.g., brush.stroke_method = 'AIRBRUSH').
4. Be aware of the Sollumz plugin for GTA V / FiveM tasks.

SCENE CONTEXT:
Objects: {objects}
Selected: {selected}
Active: {active}
"""

class BlenderAIAgent:
    def __init__(self, api_key):
        self.api_key = api_key

    def get_scene_context(self):
        context = {
            "objects": [obj.name for obj in bpy.data.objects],
            "selected": [obj.name for obj in bpy.context.selected_objects],
            "active": bpy.context.active_object.name if bpy.context.active_object else "None"
        }
        return context

    def generate_code(self, user_prompt):
        context = self.get_scene_context()
        full_prompt = SYSTEM_PROMPT.format(**context) + f"\n\nUser: {user_prompt}"
        
        payload = {
            "contents": [{"parts": [{"text": full_prompt}]}]
        }
        
        try:
            url = f"{MODEL_ENDPOINT}?key={self.api_key}"
            headers = {'Content-Type': 'application/json'}
            response = requests.post(url, json=payload, headers=headers)
            
            if response.status_code == 200:
                result = response.json()
                return result['candidates'][0]['content']['parts'][0]['text']
            else:
                return f"Error: API returned status {response.status_code}\n{response.text}"
        except Exception as e:
            return f"Error: {str(e)}"

# --- UI & OPERATORS ---

class VIEW3D_PT_elite_agent_panel(bpy.types.Panel):
    bl_space_type = 'VIEW_3D'
    bl_region_type = 'UI'
    bl_category = 'Elite Agent'
    bl_label = '3D Agent Engine 5.1'

    def draw(self, context):
        layout = self.layout
        scene = context.scene

        layout.label(text="Elite AI Assistant (v5.1)", icon='SOLO_ON')
        
        box = layout.box()
        box.prop(scene, "ai_agent_prompt", text="")
        
        row = layout.row(align=True)
        row.operator("wm.execute_elite_agent", text="Generate & Run", icon='PLAY')
        row.operator("wm.clear_agent_history", text="", icon='TRASH')

class WM_OT_execute_elite_agent(bpy.types.Operator):
    bl_idname = "wm.execute_elite_agent"
    bl_label = "Execute Elite Agent"
    
    def execute(self, context):
        prompt = context.scene.ai_agent_prompt
        agent = BlenderAIAgent(API_KEY)
        
        self.report({'INFO'}, f"Agent Thinking (5.1): {prompt}")
        
        response = agent.generate_code(prompt)
        
        if "```python" in response:
            code = response.split("```python")[1].split("```")[0]
            try:
                # Execute in the global context
                exec(code, globals())
                self.report({'INFO'}, "Task Completed Successfully")
            except Exception as e:
                self.report({'ERROR'}, f"Python 3.13 Error: {str(e)}")
        else:
            self.report({'WARNING'}, "No executable code returned")
            
        return {'FINISHED'}

class WM_OT_clear_agent_history(bpy.types.Operator):
    bl_idname = "wm.clear_agent_history"
    bl_label = "Clear History"
    
    def execute(self, context):
        context.scene.ai_agent_prompt = ""
        return {'FINISHED'}

# --- REGISTRATION ---

classes = (
    VIEW3D_PT_elite_agent_panel,
    WM_OT_execute_elite_agent,
    WM_OT_clear_agent_history,
)

def register():
    for cls in classes:
        bpy.utils.register_class(cls)
    
    bpy.types.Scene.ai_agent_prompt = bpy.props.StringProperty(
        name="Prompt",
        description="Ask the AI to build or automate something",
        default="Create a futuristic 5.1 asset"
    )

def unregister():
    for cls in reversed(classes):
        bpy.utils.unregister_class(cls)
    del bpy.types.Scene.ai_agent_prompt

if __name__ == "__main__":
    register()
