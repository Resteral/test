-- ZH Thrift & Pawn Server
local qbx = exports.qbx_core

RegisterServerEvent('zh-thrift:server:sellItem', function(itemName, price)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local count = exports.ox_inventory:GetItem(src, itemName, nil, false).count
    if count > 0 then
        if exports.ox_inventory:RemoveItem(src, itemName, 1) then
            player.Functions.AddMoney('cash', price)
            TriggerClientEvent('ox_lib:notify', src, { title = 'Transaction Complete', description = 'You sold ' .. itemName .. ' for $' .. price, type = 'success' })
        end
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Transaction Failed', description = 'You do not have this item.', type = 'error' })
    end
end)

-- Multi-Sell Valuables
RegisterServerEvent('zh-thrift:server:sellValuables', function()
    local src = source
    local player = qbx:GetPlayer(src)
    local valuables = {
        ['jewelry'] = 150,
        ['gold_watch'] = 450,
        ['diamond_ring'] = 800
    }

    local total = 0
    for item, price in pairs(valuables) do
        local count = exports.ox_inventory:GetItem(src, item, nil, false).count
        if count > 0 then
            if exports.ox_inventory:RemoveItem(src, item, count) then
                total = total + (price * count)
            end
        end
    end

    if total > 0 then
        player.Functions.AddMoney('cash', total)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Pawned', description = 'You pawned your valuables for $' .. total, type = 'success' })
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Empty Pockets', description = 'No valuable pawn items detected.', type = 'error' })
    end
end)

-- Starter Gear on First Join
AddEventHandler('qbx_core:server:PlayerJoined', function(player)
    -- Check if it's a new character (this is framework dependent, but usually handled here)
    -- For safety, we'll check a metadata flag
    if not player.PlayerData.metadata['starter_received'] then
        exports.ox_inventory:AddItem(player.PlayerData.source, 'starter_clothing', 5)
        exports.ox_inventory:AddItem(player.PlayerData.source, 'sandwich', 2)
        exports.ox_inventory:AddItem(player.PlayerData.source, 'water', 2)
        player.Functions.SetMetaData('starter_received', true)
        print("^2[ZH-Starter]^7 Given starter kit to " .. player.PlayerData.charinfo.firstname)
    end
end)
