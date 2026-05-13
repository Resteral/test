local GEMINI_API_KEY = "AIzaSyAmHkxlXUwfp8ldlf85U1bEAmHykwvSa2g"
local MODEL_ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent"

RegisterNetEvent('zh-ai-animator:getAnimation')
AddEventHandler('zh-ai-animator:getAnimation', function(prompt)
    local src = source
    
    local system_prompt = [[
        You are a GTA V Animation Generator. Output ONLY a JSON array of bone rotation frames.
        Each frame must have:
        - "duration": time in ms (e.g. 500)
        - "bones": an object where keys are GTA V bone IDs (strings) and values are {x, y, z} rotations.
        
        Common Bone IDs:
        - Pelvis: "11816"
        - Spine: "23553"
        - Head: "31086"
        - L_Arm: "45509"
        - R_Arm: "40269"
        - L_Leg: "58271"
        - R_Leg: "52301"

        User Prompt: ]] .. prompt

    local payload = json.encode({
        contents = {
            {
                parts = {
                    { text = system_prompt }
                }
            }
        }
    })

    print('AI Animator: Requesting animation from Gemini...')

    PerformHttpRequest(MODEL_ENDPOINT .. "?key=" .. GEMINI_API_KEY, function(statusCode, responseText, headers)
        if statusCode == 200 then
            local data = json.decode(responseText)
            local aiText = data.candidates[1].content.parts[1].text
            
            -- Extract JSON from AI response (handle backticks)
            local jsonStr = aiText:match("```json%s*(.-)%s*```") or aiText:match("```%s*(.-)%s*```") or aiText
            local frames = json.decode(jsonStr)
            
            if frames then
                TriggerClientEvent('zh-ai-animator:playAnimation', src, frames)
                print('AI Animator: Animation delivered to client.')
            else
                print('AI Animator: Error parsing AI response.')
            end
        else
            print('AI Animator: API Error - Status ' .. tostring(statusCode))
            print('Response: ' .. tostring(responseText))
        end
    end, 'POST', payload, { ['Content-Type'] = 'application/json' })
end)
