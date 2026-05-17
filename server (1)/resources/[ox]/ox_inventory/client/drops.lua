-- ============================================
-- GROUND DROPS - Items dropped on ground
-- ============================================
local ActiveDrops = {}

-- ============================================
-- CREATE DROP VISUAL
-- ============================================
RegisterNetEvent('inventory:client:createDrop', function(dropId, data)
    -- Spawn a small prop bag on the ground
    local modelHash = GetHashKey('prop_cs_heist_bag_02')
    RequestModel(modelHash)
    local timeout = 0
    while not HasModelLoaded(modelHash) and timeout < 50 do
        Wait(100)
        timeout = timeout + 1
    end

    if HasModelLoaded(modelHash) then
        local coords = vector3(data.coords.x, data.coords.y, data.coords.z)
        local entity = CreateObject(modelHash, coords.x, coords.y, coords.z - 0.5, false, false, false)
        PlaceObjectOnGroundProperly(entity)
        FreezeEntityPosition(entity, true)
        SetModelAsNoLongerNeeded(modelHash)

        ActiveDrops[dropId] = {
            entity = entity,
            coords = GetEntityCoords(entity),
            item = data.item,
            count = data.count,
        }
    end
end)

-- ============================================
-- REMOVE DROP
-- ============================================
RegisterNetEvent('inventory:client:removeDrop', function(dropId)
    local drop = ActiveDrops[dropId]
    if drop and drop.entity and DoesEntityExist(drop.entity) then
        DeleteEntity(drop.entity)
    end
    ActiveDrops[dropId] = nil
end)

-- ============================================
-- PICKUP LOOP
-- ============================================
CreateThread(function()
    while true do
        local sleep = 500
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)

        for dropId, drop in pairs(ActiveDrops) do
            if drop.coords then
                local dist = #(pCoords - drop.coords)
                if dist < INV.Config.DropPickupDistance then
                    sleep = 0

                    -- Show prompt
                    local def = INV.Items[drop.item]
                    local label = def and def.label or drop.item
                    SetTextComponentFormat("STRING")
                    AddTextComponentSubstringPlayerName("~INPUT_CONTEXT~ Pick up " .. label .. " x" .. drop.count)
                    DisplayHelpTextFromStringLabel(0, false, false, -1)

                    if IsControlJustPressed(0, 51) then -- E
                        TriggerServerEvent('inventory:server:pickupDrop', dropId)
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

-- ============================================
-- CLEANUP
-- ============================================
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for _, drop in pairs(ActiveDrops) do
        if drop.entity and DoesEntityExist(drop.entity) then
            DeleteEntity(drop.entity)
        end
    end
    ActiveDrops = {}
end)
