RegisterNetEvent('zh-turfs:server:completeRaid', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- High-tier rewards
    exports.ox_inventory:AddItem(src, 'pure_meth', math.random(10, 20))
    exports.ox_inventory:AddItem(src, 'electronic_scrap', 50)
    exports.ox_inventory:AddItem(src, 'drill_diamond', 1)
    
    player.Functions.AddMoney('cash', 50000, 'Warehouse raid loot')
    
    local groupId = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
    if groupId then exports['zh-turfs']:AddGroupPoints(groupId, 40) end

    exports.qbx_core:Notify(src, 'Warehouse cleared! You secured the rival shipment.', 'success')
end)
