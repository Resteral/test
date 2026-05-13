local activeBlips = {}

RegisterNetEvent('zh-dispatch:client:addVisual', function(coords, type)
    if exports.qbx_core:GetPlayerJob().name ~= 'police' then return end

    -- Area Blip
    local blip = AddBlipForRadius(coords.x, coords.y, coords.z, 100.0)
    SetBlipHighDetail(blip, true)
    SetBlipColour(blip, 1) -- Red
    SetBlipAlpha(blip, 128)
    
    -- Icon Blip
    local icon = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(icon, 161)
    SetBlipScale(icon, 1.0)
    SetBlipColour(icon, 1)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("INCIDENT: " .. type)
    EndTextCommandSetBlipName(icon)

    -- Play Scanner Sound
    PlaySoundFrontend(-1, "Event_Message_Inbound", "GTAO_FM_Events_Soundset", 1)

    -- Fade and Cleanup
    CreateThread(function()
        local alpha = 128
        while alpha > 0 do
            Wait(1000)
            alpha = alpha - 1
            SetBlipAlpha(blip, alpha)
            if alpha < 50 then SetBlipAlpha(icon, alpha * 2) end
        end
        RemoveBlip(blip)
        RemoveBlip(icon)
    end)
end)
