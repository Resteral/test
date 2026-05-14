local physicalItems = {}

RegisterNetEvent('zh-inventory:client:placePhysicalProp', function(itemName, model)
    local playerPed = cache.ped
    local coords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 1.0, -0.9)
    local heading = GetEntityHeading(playerPed)
    
    lib.requestModel(model)
    local prop = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    SetEntityHeading(prop, heading)
    PlaceObjectOnGroundProperly(prop)
    FreezeEntityPosition(prop, true)
    
    local netId = ObjToNet(prop)
    physicalItems[netId] = itemName
    
    exports.ox_target:addLocalEntity(prop, {
        {
            name = 'pickup_physical',
            label = 'Pick Up ' .. itemName,
            icon = 'fas fa-hand-holding',
            onSelect = function()
                TriggerServerEvent('zh-inventory:server:pickupPhysicalProp', netId)
            end
        },
        {
            name = 'search_bag',
            label = 'Search Bag',
            icon = 'fas fa-magnifying-glass',
            canInteract = function() return string.find(itemName:lower(), "bag") end,
            onSelect = function()
                TriggerServerEvent('zh-inventory:server:openBagInventory', netId)
            end
        }
    })
end)

RegisterNetEvent('zh-inventory:client:removePhysicalProp', function(netId)
    if NetworkDoesNetworkIdExist(netId) then
        local entity = NetToObj(netId)
        if DoesEntityExist(entity) then
            DeleteObject(entity)
        end
    end
    physicalItems[netId] = nil
end)
