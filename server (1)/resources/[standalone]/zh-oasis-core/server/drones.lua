local qbx = exports.qbx_core

RegisterServerEvent('zh-drone:server:requestDelivery', function(type)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local price = 1500
    local currentRC = player.PlayerData.metadata['zh_crypto_balance'] or 0

    if currentRC >= price then
        player.Functions.SetMetaData('zh_crypto_balance', currentRC - price)
        TriggerEvent('zh-oasis:server:syncAll', src)
        TriggerClientEvent('zh-drone:client:spawnDelivery', src, type)
        lib.notify(src, { title = 'Logistics Authorized', description = 'Drone unit deployed to your vector.', type = 'success' })
    else
        lib.notify(src, { title = 'Logistics Error', description = 'Insufficient RC manifest for drone deployment.', type = 'error' })
    end
end)

RegisterServerEvent('zh-drone:server:pickupCrate', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end
    
    -- Reward Manifest
    exports.ox_inventory:AddItem(src, 'heist_test_kit', 1)
    exports.ox_inventory:AddItem(src, 'WEAPON_PISTOL', 1)
    lib.notify(src, { title = 'Hardware Recovered', description = 'Tactical crate assets manifest in inventory.', type = 'success' })
end)
