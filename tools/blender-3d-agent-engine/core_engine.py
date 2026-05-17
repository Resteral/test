
import bpy
import json
import requests

# --- CONFIGURATION ---
# Replace with your actual API key or environment variable
API_KEY = "AIzaSyAmHkxlXUwfp8ldlf85U1bEAmHykwvSa2g"
MODEL_ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent"

SYSTEM_PROMPT = """
You are the Blender 3D Agent AI Engine. Your goal is to assist the user in 3D modeling, scene setup, and automation within Blender.
You MUST output valid Blender Python code (using the 'bpy' module) inside triple backticks: ```python ... ```.

RULES:
1. Use 'bpy.ops' for high-level operations.
2. Use 'bpy.context' to access the current scene and selection.
3. Use 'bpy.data' to create or modify data-blocks (meshes, materials, textures).
4. If the user mentions FiveM or GTA V, assume they are using the 'Sollumz' add-on and use its operators if necessary.
5. Be concise. Only output the code unless the user asks for an explanation.
6. Always ensure objects are created in the current collection.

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
            # Live request to Gemini API
            url = f"{MODEL_ENDPOINT}?key={self.api_key}"
            headers = {'Content-Type': 'application/json'}
            
            # Using Python's requests library (ensure it's available in Blender)
            import requests
            response = requests.post(url, json=payload, headers=headers)
            
            if response.status_code == 200:
                result = response.json()
                return result['candidates'][0]['content']['parts'][0]['text']
            else:
                return f"Error: API returned status {response.status_code}\n{response.text}"
        except Exception as e:
            return f"Error: {str(e)}"

# --- BLENDER UI ---

class VIEW3D_PT_3d_agent_panel(bpy.types.Panel):
    bl_space_type = 'VIEW_3D'
    bl_region_type = 'UI'
    bl_category = '3D Agent'
    bl_label = 'AI Agent Engine'

    def draw(self, context):
        layout = self.layout
        scene = context.scene

        layout.label(text="Elite AI Assistant", icon='SOLO_ON')
        layout.prop(scene, "ai_agent_prompt", text="")
        layout.operator("wm.execute_3d_agent", text="Generate & Run", icon='PLAY')

class WM_OT_execute_3d_agent(bpy.types.Operator):
    bl_idname = "wm.execute_3d_agent"
    bl_label = "Execute 3D Agent"
    
    def execute(self, context):
        prompt = context.scene.ai_agent_prompt
        agent = BlenderAIAgent(API_KEY)
        
        # Log the request
        self.report({'INFO'}, f"Agent Thinking: {prompt}")
        
        # In a real add-on, this would be an async call
        response = agent.generate_code(prompt)
        
        # Extract code from response
        if "```python" in response:
            code = response.split("```python")[1].split("```")[0]
            try:
                exec(code)
                self.report({'INFO'}, "Agent: Task Completed")
            except Exception as e:
                self.report({'ERROR'}, f"Agent Code Error: {str(e)}")
        else:
            self.report({'WARNING'}, "Agent: No code returned")
            
        return {'FINISHED'}

def register():
    bpy.utils.register_class(VIEW3D_PT_3d_agent_panel)
    bpy.utils.register_class(WM_OT_execute_3d_agent)
    bpy.types.Scene.ai_agent_prompt = bpy.props.StringProperty(
        name="Prompt",
        description="Ask the AI to do something",
        default="Create a premium glassmorphic pedestal"
    )

def unregister():
    bpy.utils.unregister_class(VIEW3D_PT_3d_agent_panel)
    bpy.utils.unregister_class(WM_OT_execute_3d_agent)
    del bpy.types.Scene.ai_agent_prompt

if __name__ == "__main__":
    register()
