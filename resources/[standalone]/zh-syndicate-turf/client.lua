local zones = {
    { id = 'docks', label = 'Elysian Docks', coords = vec3(1000.0, -2500.0, 15.0), radius = 150.0 },
    { id = 'quarry', label = 'Davis Quarry', coords = vec3(2900.0, 2800.0, 40.0), radius = 200.0 },
    { id = 'forum', label = 'Forum Drive', coords = vec3(-150.0, -1600.0, 30.0), radius = 100.0 }
}

CreateThread(function()
    for _, zone in ipairs(zones) do
        local blip = AddBlipForRadius(zone.coords.x, zone.coords.y, zone.coords.z, zone.radius)
        SetBlipColour(blip, 39) -- Default Grey
        SetBlipAlpha(blip, 128)
    end
end)

RegisterCommand('contest', function()
    local playerPos = GetEntityCoords(cache.ped)
    for _, zone in ipairs(zones) do
        local dist = #(playerPos - zone.coords)
        if dist < zone.radius then
            StartCapture(zone)
            return
        end
    end
    lib.notify({title = 'Territorial Alert', description = 'You are not within a contestable sector.', type = 'error'})
end)

function StartCapture(zone)
    if lib.progressBar({
        duration = 60000, -- 1 Minute
        label = "Contesting " .. zone.label .. "...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'amb@world_human_leaning@male@wall@back@foot_up@idle_a', clip = 'idle_a' }
    }) then
        TriggerServerEvent('zh-turf:server:captureComplete', zone.id)
    end
end

RegisterNetEvent('zh-turf:client:updateZoneColor', function(zoneId, color)
    -- Logic to update blip color for the specific zone
end)
