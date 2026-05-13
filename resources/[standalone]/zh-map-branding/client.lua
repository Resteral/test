local activeMarkers = {}

RegisterNetEvent('zh-branding:client:createMarker', function(coords, groupName, label)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 106) -- Trophy/Logo Placeholder
    SetBlipScale(blip, 1.2)
    SetBlipColour(blip, 5) -- Ransom Yellow/Orange
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(groupName .. ": " .. label)
    EndTextCommandSetBlipName(blip)
    
    table.insert(activeMarkers, blip)
    
    -- Auto-remove after 10 mins for heists
    if label ~= "TERRITORY" then
        SetTimeout(600000, function()
            RemoveBlip(blip)
        end)
    end
end)

-- Auto-Tweet Integration
RegisterNetEvent('zh-branding:client:autoTweet', function(groupName, msg)
    TriggerEvent('zh-phone:client:PostTweet', {
        user = groupName,
        content = msg,
        image = "nui://zh-syndicate-hq/logos/alpha.png" -- Group Logo
    })
end)
