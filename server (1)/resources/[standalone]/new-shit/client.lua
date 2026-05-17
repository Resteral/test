RegisterCommand('spawnbench', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local spawnCoords = coords + forward * 1.5
    local modelName = "crafting_bench"
    local modelHash = GetHashKey(modelName)

    if not IsModelInCdimage(modelHash) or not IsModelValid(modelHash) then
        TriggerEvent('chat:addMessage', {
            color = { 255, 0, 0 },
            multiline = true,
            args = {"System", "Model 'crafting_bench' is invalid or not loaded by FiveM! Make sure 'new-shit' is started (type /ensure new-shit in F8)."}
        })
        return
    end

    RequestModel(modelHash)
    local timer = GetGameTimer()
    while not HasModelLoaded(modelHash) do
        Wait(0)
        if GetGameTimer() - timer > 5000 then
            TriggerEvent('chat:addMessage', {
                color = { 255, 0, 0 },
                multiline = true,
                args = {"System", "Model 'crafting_bench' failed to load within 5 seconds!"}
            })
            return
        end
    end

    local obj = CreateObject(modelHash, spawnCoords.x, spawnCoords.y, spawnCoords.z, true, true, true)
    if DoesEntityExist(obj) then
        PlaceObjectOnGroundProperly(obj)
        FreezeEntityPosition(obj, true)
        SetEntityAsMissionEntity(obj, true, true)
        SetModelAsNoLongerNeeded(modelHash)
        
        TriggerEvent('chat:addMessage', {
            color = { 0, 255, 0 },
            multiline = true,
            args = {"System", "Crafting bench spawned successfully!"}
        })
    else
        TriggerEvent('chat:addMessage', {
            color = { 255, 0, 0 },
            multiline = true,
            args = {"System", "Failed to create the crafting bench object!"}
        })
    end
end, false)

RegisterCommand('delbench', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local modelHash = GetHashKey("crafting_bench")
    local obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, 5.0, modelHash, false, false, false)
    if DoesEntityExist(obj) then
        SetEntityAsMissionEntity(obj, true, true)
        DeleteObject(obj)
        TriggerEvent('chat:addMessage', {
            color = { 0, 255, 0 },
            multiline = true,
            args = {"System", "Crafting bench deleted successfully!"}
        })
    else
        TriggerEvent('chat:addMessage', {
            color = { 255, 0, 0 },
            multiline = true,
            args = {"System", "No crafting bench found nearby!"}
        })
    end
end, false)
