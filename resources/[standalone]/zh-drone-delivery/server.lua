local qbx = exports.qbx_core

RegisterServerEvent('zh-drone:server:requestDelivery', function(type)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local price = 1500 -- RC Price
    local currentRC = player.PlayerData.metadata['zh_crypto_balance'] or 0

    if currentRC >= price then
        -- Deduct RC
        player.Functions.SetMetaData('zh_crypto_balance', currentRC - price)
        TriggerEvent('zh-oasis:server:syncAll', src)
        
        -- Trigger Client-side Drone Manifest
        TriggerClientEvent('zh-drone:client:spawnDelivery', src, type)
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Insufficient Funds', description = 'You need 1500 RC for this logistics request.', type = 'error' })
    end
end)

RegisterServerEvent('zh-drone:server:pickupCrate', function()
    local src = source
    local player = qbx:GetPlayer(src)
    
    if player then
        -- Add Heist Test Kit
        exports.ox_inventory:AddItem(src, 'heist_test_kit', 1)
        exports.ox_inventory:AddItem(src, 'backpack', 1)
        exports.ox_inventory:AddItem(src, 'WEAPON_PISTOL', 1)
        
        TriggerClientEvent('ox_lib:notify', src, { 
            title = 'Heist Supplies', 
            description = 'Tactical gear and operative apparel retrieved.', 
            type = 'success' 
        })
    end
end)
