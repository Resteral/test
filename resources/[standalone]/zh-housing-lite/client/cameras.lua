local cameras = {}
local currentCamera = nil

RegisterNetEvent('zh-housing:client:setupCamera', function(houseId)
    local coords = GetEntityCoords(PlayerPedId())
    local forward = GetEntityForwardVector(PlayerPedId())
    local camCoords = coords + forward * 1.5
    
    lib.requestModel(`prop_cctv_01a`)
    local prop = CreateObject(`prop_cctv_01a`, camCoords.x, camCoords.y, camCoords.z + 1.0, true, true, false)
    SetEntityRotation(prop, 0.0, 0.0, GetEntityHeading(PlayerPedId()))
    
    TriggerServerEvent('zh-housing:server:saveCamera', houseId, GetEntityCoords(prop), GetEntityRotation(prop))
end)

RegisterNetEvent('zh-housing:client:viewCamera', function(coords, rot)
    if currentCamera then
        DestroyCam(currentCamera, false)
        RenderScriptCams(false, false, 0, 1, 0)
        currentCamera = nil
        return
    end

    DoScreenFadeOut(500)
    Wait(600)
    
    currentCamera = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coords.x, coords.y, coords.z + 0.2, rot.x - 20.0, rot.y, rot.z, 60.0, false, 0)
    SetCamActive(currentCamera, true)
    RenderScriptCams(true, false, 0, 1, 0)
    
    -- Security Overlay
    SetTimecycleModifier("scanline_main")
    SetTimecycleModifierStrength(1.2)
    
    DoScreenFadeIn(500)
    
    lib.showTextUI('[ESC] - Exit Camera View')
    
    CreateThread(function()
        while currentCamera do
            if IsControlJustPressed(0, 202) then
                CloseCamera()
                break
            end
            Wait(0)
        end
    end)
end)

function CloseCamera()
    DoScreenFadeOut(500)
    Wait(600)
    RenderScriptCams(false, false, 0, 1, 0)
    DestroyCam(currentCamera, false)
    currentCamera = nil
    ClearTimecycleModifier()
    DoScreenFadeIn(500)
    lib.hideTextUI()
end
