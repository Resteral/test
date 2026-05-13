# Blender 3D Agent AI Engine (Recreation)

This project is a high-fidelity implementation of a 3D AI Agent Engine for Blender, inspired by the **3D-Agent.com** tool. It allows developers and 3D artists to control Blender using natural language prompts.

## Features
- **Prompt-to-Modeling**: Generate complex geometry using standard Blender operators.
- **Scene-Aware Reasoning**: The agent understands the current objects and selections in your scene.
- **Elite Workflow**: Designed for rapid prototyping, specifically for FiveM and Arma Reforger assets.
- **Self-Healing Code**: The engine is designed to handle Python errors by providing feedback to the LLM (upcoming feature).

## Installation
1. Open Blender.
2. Go to the **Scripting** tab.
3. Click **New** and paste the contents of `core_engine.py`.
4. Run the script (Alt+P).
5. Open the **Sidebar (N-panel)** in the 3D Viewport and look for the **3D Agent** tab.

## FiveM Integration
The engine is pre-configured with a system prompt that recognizes **Sollumz** workflows. You can ask it to:
- "Create a collision box for this building."
- "Set up a YMAP entity for the selected object."
- "Export the current selection using Sollumz defaults." (Requires Sollumz installed).

## API Setup
To enable live AI generation, you must provide an API key for a supported LLM (Gemini, Claude, or GPT-4o) in the `core_engine.py` file.

---
Developed as a premium solution for the **Elite Criminal Ecosystem** project.
