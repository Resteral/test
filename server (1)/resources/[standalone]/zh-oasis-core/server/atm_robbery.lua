local qbx = exports.qbx_core

RegisterServerEvent('zh-oasis:server:popATM', function(coords)
    local src = source
    -- Spawn the physical ATM prop for all clients
    local atmProp = CreateObject(`prop_atm_02`, coords.x, coords.y, coords.z, true, true, false)
    SetEntityHeading(atmProp, math.random(0, 360))
    
    -- Alert Police
    TriggerClientEvent('zh-police:client:atmRobberyReport', -1, coords)
    
    TriggerClientEvent('ox_lib:notify', src, { title = 'ATM Extracted', description = 'The vault is clear. Breach it now!', type = 'success' })
end)

RegisterServerEvent('zh-oasis:server:lootATM', function(netId)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    -- Escalating threat due to kinetics ATM vault breach
    exports['zh-oasis-core']:IncreasePlayerThreat(src, 25.0)

    local lootMult = 1.0
    -- In a real scenario, we'd check the client's state bag or pass the bonus
    -- For now, let's assume the client sends the request and we verify
    
    local entity = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(entity) then
        DeleteEntity(entity)
        
        local basePayout = math.random(5000, 15000)
        local finalPayout = math.floor(basePayout) -- We will handle multiplier via a state check in next step
        player.Functions.AddMoney('cash', finalPayout, "atm-robbery")
        
        -- Chance for rare items
        if math.random(100) > 80 then
            exports.ox_inventory:AddItem(src, 'encrypted_data_drive', 1)
        end
        
        TriggerClientEvent('ox_lib:notify', src, { title = 'Vault Breached', description = 'Recovered $' .. finalPayout .. ' from the ATM reserves.', type = 'success' })
    end
end)
