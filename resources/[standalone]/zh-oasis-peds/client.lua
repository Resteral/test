local spawnedPeds = {}

CreateThread(function()
    for _, data in ipairs(Config.Peds) do
        lib.requestModel(data.model)
        
        local ped = CreatePed(0, data.model, data.coords.x, data.coords.y, data.coords.z - 1.0, data.coords.w, false, false)
        
        SetEntityAsMissionEntity(ped, true, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        
        if data.scenario then
            TaskStartScenarioInPlace(ped, data.scenario, 0, true)
        end

        exports.ox_target:addLocalEntity(ped, data.options)
        
        table.insert(spawnedPeds, ped)
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for _, ped in ipairs(spawnedPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
end)

-- Developer Tool: Get Coordinates
RegisterCommand('coords', function()
    local coords = GetEntityCoords(cache.ped)
    local heading = GetEntityHeading(cache.ped)
    local output = string.format('vec4(%.2f, %.2f, %.2f, %.2f)', coords.x, coords.y, coords.z, heading)
    
    lib.setClipboard(output)
    lib.notify({
        title = 'Coordinates Copied',
        description = output,
        type = 'success'
    })
end)
