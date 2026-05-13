local fishingCam = nil
local isFishing = false

function StartFishingCamera(baitCoords)
    isFishing = true
    
    DoScreenFadeOut(500)
    Wait(600)
    
    -- Camera positioned in the water looking up at the bait
    fishingCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", baitCoords.x, baitCoords.y, baitCoords.z - 1.5, 40.0, 0.0, GetEntityHeading(PlayerPedId()), 60.0, false, 0)
    SetCamActive(fishingCam, true)
    RenderScriptCams(true, false, 0, 1, 0)
    
    -- Water visual effects
    SetTimecycleModifier("water_vis_medium")
    SetTimecycleModifierStrength(1.5)
    
    DoScreenFadeIn(500)
    
    -- Spawn a bait prop
    local lure = CreateObject(`prop_fishing_lure`, baitCoords.x, baitCoords.y, baitCoords.z, false, false, false)
    
    CreateThread(function()
        while isFishing do
            -- Simulate fish biting
            if math.random(1, 100) > 95 then
                ApplyForceToEntity(lure, 1, 0.0, 0.0, -0.5, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
                PlaySoundFrontend(-1, "Short_Transition_In", "SCANNER_SOUNDSET", 1)
                
                -- Trigger Minigame
                local success = StartFishingMinigame()
                if success then
                    TriggerServerEvent('zh-fishing:server:catchFish')
                end
                StopFishing()
                break
            end
            Wait(100)
        end
    end)
end

function StopFishing()
    isFishing = false
    DoScreenFadeOut(500)
    Wait(600)
    
    RenderScriptCams(false, false, 0, 1, 0)
    DestroyCam(fishingCam, false)
    ClearTimecycleModifier()
    
    DoScreenFadeIn(500)
end
