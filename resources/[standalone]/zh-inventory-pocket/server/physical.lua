local physicalProps = {}

RegisterNetEvent('zh-inventory:server:pickupPhysicalProp', function(netId)
    local src = source
    local itemName = physicalProps[netId]
    if itemName then
        if exports.ox_inventory:AddItem(src, itemName, 1) then
            physicalProps[netId] = nil
            TriggerClientEvent('zh-inventory:client:removePhysicalProp', -1, netId)
        end
    end
end)

RegisterNetEvent('zh-inventory:server:openBagInventory', function(netId)
    local src = source
    -- Logic to open a container associated with this specific prop
    -- For now we simulate with a stash
    local stashId = "bag_" .. netId
    exports.ox_inventory:RegisterStash(stashId, "Tactical Bag", 10, 20000)
    TriggerClientEvent('ox_inventory:openInventory', src, 'stash', stashId)
end)

RegisterNetEvent('zh-inventory:server:dropPhysical', function(itemName)
    local src = source
    local item = exports.ox_inventory:GetItem(src, itemName, nil, false)
    if item and item.count > 0 then
        exports.ox_inventory:RemoveItem(src, itemName, 1)
        -- We need a model mapping on server too, or just pass it from client
        -- Let's assume we trigger client to spawn it
        local model = `prop_ld_case_01` -- Default
        if string.find(itemName:lower(), "weed") then model = `prop_weed_bottle` end
        
        TriggerClientEvent('zh-inventory:client:placePhysicalProp', src, itemName, model)
    end
end)
