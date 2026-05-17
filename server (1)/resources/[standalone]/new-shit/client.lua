RegisterCommand('spawnbench', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local spawnCoords = coords + forward * 1.5
    local model = `crafting_bench`

    RequestModel(model)
    local timer = GetGameTimer()
    while not HasModelLoaded(model) do
        Wait(0)
        if GetGameTimer() - timer > 5000 then
            TriggerEvent('chat:addMessage', {
                color = { 255, 0, 0 },
                multiline = true,
                args = {"System", "Failed to load crafting_bench model! Is the resource started?"}
            })
            return
        end
    end

    local obj = CreateObject(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, true, true, true)
    PlaceObjectOnGroundProperly(obj)
    FreezeEntityPosition(obj, true)
    SetEntityAsMissionEntity(obj, true, true)
    SetModelAsNoLongerNeeded(model)
    
    TriggerEvent('chat:addMessage', {
        color = { 0, 255, 0 },
        multiline = true,
        args = {"System", "Crafting bench spawned successfully!"}
    })
end, false)

RegisterCommand('delbench', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, 5.0, `crafting_bench`, false, false, false)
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
