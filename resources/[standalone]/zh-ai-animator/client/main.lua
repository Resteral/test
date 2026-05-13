local isAnimating = false
local animationQueue = {}

-- Register Command to open UI
RegisterCommand('aianim', function()
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'show'
    })
end)

-- NUI Callback to start animation
RegisterNUICallback('startAnimation', function(data, cb)
    SetNuiFocus(false, false)
    local prompt = data.prompt
    
    -- Send prompt to server to get AI-generated bone data
    TriggerServerEvent('zh-ai-animator:getAnimation', prompt)
    cb('ok')
end)

-- Receive animation data from server
RegisterNetEvent('zh-ai-animator:playAnimation')
AddEventHandler('zh-ai-animator:playAnimation', function(frames)
    animationQueue = frames
    isAnimating = true
    PlayProceduralAnimation()
end)

function PlayProceduralAnimation()
    local ped = PlayerPedId()
    Citizen.CreateThread(function()
        for _, frame in ipairs(animationQueue) do
            if not isAnimating then break end
            
            -- Apply bone rotations from the AI
            for boneId, rotation in pairs(frame.bones) do
                -- boneId should be the GTA V bone index
                -- rotation should be a vector3 (pitch, roll, yaw)
                SetPedBoneRotation(ped, tonumber(boneId), rotation.x, rotation.y, rotation.z, 0, 1)
            end
            
            -- Optional: Apply root movement
            if frame.root then
                local pos = GetEntityCoords(ped)
                SetEntityCoords(ped, pos.x + frame.root.x, pos.y + frame.root.y, pos.z + frame.root.z, false, false, false, true)
            end
            
            Citizen.Wait(frame.duration or 33) -- 30 FPS default
        end
        isAnimating = false
    end)
end

-- Close UI callback
RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)
