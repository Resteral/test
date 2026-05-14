-- Inventory Actions
RegisterServerEvent('zh-inventory-pocket:server:useItem', function(slot)
    local src = source
    exports.ox_inventory:UseItem(src, slot)
end)

RegisterServerEvent('zh-inventory-pocket:server:dropItem', function(slot)
    local src = source
    local item = exports.ox_inventory:GetSlot(src, slot)
    if item then
        exports.ox_inventory:RemoveItem(src, item.name, item.count, nil, slot)
    end
end)

RegisterServerEvent('zh-inventory-pocket:server:giveItem', function(targetId, slot)
    local src = source
    local item = exports.ox_inventory:GetSlot(src, slot)
    if item then
        if exports.ox_inventory:AddItem(targetId, item.name, item.count, item.metadata) then
            exports.ox_inventory:RemoveItem(src, item.name, item.count, nil, slot)
            TriggerClientEvent('ox_lib:notify', src, { title = 'Transfer Successful', description = 'Asset handed over securely.', type = 'success' })
            TriggerClientEvent('ox_lib:notify', targetId, { title = 'Asset Received', description = 'An operative has handed you hardware.', type = 'inform' })
        end
    end
end)

RegisterServerEvent('zh-inventory-pocket:server:moveItem', function(data)
    local src = source
    local fromSlot = tonumber(data.from)
    local toSlot = tonumber(data.to)
    
    if fromSlot and toSlot then
        exports.ox_inventory:SetSlot(src, fromSlot, toSlot)
    end
end)

RegisterServerEvent('zh-inventory-pocket:server:showID', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local coords = GetEntityCoords(GetPlayerPed(src))
    local nearbyPlayers = exports.qbx_core:GetPlayersFromCoords(coords, 3.0)
    
    local idData = {
        name = player.PlayerData.charinfo.firstname .. " " .. player.PlayerData.charinfo.lastname,
        dob = player.PlayerData.charinfo.birthdate,
        gender = player.PlayerData.charinfo.gender == 0 and "M" or "F",
        job = player.PlayerData.job.label
    }

    for _, v in ipairs(nearbyPlayers) do
        TriggerClientEvent('zh-inventory-pocket:client:showIDCard', v, idData)
    end
end)

-- Chain Snatching Mechanic (Existing)
RegisterServerEvent('zh-inventory:server:snatchChain', function(targetId)
    local src = source
    local victim = qbx:GetPlayer(targetId)
    local robber = qbx:GetPlayer(src)

    if not victim or not robber then return end

    -- Check if victim is dead or downed
    local victimData = victim.PlayerData
    if victimData.metadata['isdead'] or victimData.metadata['inlaststand'] then
        -- Search for syndicate_chain in victim inventory
        local chain = exports.ox_inventory:GetItem(targetId, 'syndicate_chain', nil, false)
        
        if chain and chain.count > 0 then
            if exports.ox_inventory:RemoveItem(targetId, 'syndicate_chain', 1) then
                exports.ox_inventory:AddItem(src, 'syndicate_chain', 1)
                TriggerClientEvent('ox_lib:notify', src, { title = 'Jewelry Snatch', description = 'You snatched the Syndicate Gold Chain!', type = 'success' })
                TriggerClientEvent('ox_lib:notify', targetId, { title = 'Robbed', description = 'Your Syndicate Gold Chain was snatched!', type = 'error' })
                
                -- Force visual update for victim (remove chain drawable)
                TriggerClientEvent('zh-inventory:client:forceRemoveChain', targetId)
            end
        else
            TriggerClientEvent('ox_lib:notify', src, { title = 'Empty Handed', description = 'Target is not wearing a Syndicate Chain.', type = 'error' })
        end
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Tactical Error', description = 'Target must be neutralized before snatching.', type = 'error' })
    end
end)

RegisterServerEvent('zh-inventory:server:pickpocket', function(targetId, minSlot, maxSlot)
    local src = source
    local target = exports.qbx_core:GetPlayer(targetId)
    if not target then return end

    -- Scan the targeted pocket sector
    local foundItems = {}
    for slot = minSlot, maxSlot do
        local item = exports.ox_inventory:GetSlot(targetId, slot)
        if item then
            table.insert(foundItems, item)
        end
    end

    if #foundItems > 0 then
        -- Randomly select one item from the targeted pocket
        local stolenItem = foundItems[math.random(#foundItems)]
        
        if exports.ox_inventory:RemoveItem(targetId, stolenItem.name, 1, stolenItem.metadata, stolenItem.slot) then
            exports.ox_inventory:AddItem(src, stolenItem.name, 1, stolenItem.metadata)
            TriggerClientEvent('ox_lib:notify', src, { title = 'Breach Successful', description = 'You exfiltrated ' .. stolenItem.label .. ' from their pocket.', type = 'success' })
            -- Subtle notification for victim
            TriggerClientEvent('ox_lib:notify', targetId, { title = 'Neural Alert', description = 'You feel a slight disturbance in your pockets...', type = 'warning' })
        end
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Pocket Empty', description = 'No tactical assets found in this pocket sector.', type = 'inform' })
    end
end)
