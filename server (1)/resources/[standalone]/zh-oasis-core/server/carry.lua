RegisterNetEvent('zh-oasis:server:removeHeavyItem', function(itemName, slot)
    local src = source
    exports.ox_inventory:RemoveItem(src, itemName, 1, nil, slot)
end)

RegisterNetEvent('zh-oasis:server:returnHeavyItem', function(itemName)
    local src = source
    exports.ox_inventory:AddItem(src, itemName, 1)
end)

RegisterNetEvent('zh-oasis:server:deletePlacedProp', function(netId)
    local entity = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(entity) then
        DeleteEntity(entity)
    end
end)

-- Body carry relay: tell target client they're being carried
RegisterNetEvent('zh-oasis:server:setBeingCarried', function(targetServerId, state)
    TriggerClientEvent('zh-oasis:client:setBeingCarried', targetServerId, state)
end)

-- Body carry relay: force victim anim on target client
RegisterNetEvent('zh-oasis:server:forceBodyAnim', function(targetServerId, dict, clip)
    TriggerClientEvent('zh-oasis:client:forceBodyAnim', targetServerId, dict, clip)
end)
