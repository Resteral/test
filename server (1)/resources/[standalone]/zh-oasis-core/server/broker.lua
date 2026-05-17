local qbx = exports.qbx_core

local GlobalMasterStock = 1
local MasterPriceRC = 50000

lib.callback.register('zh-oasis:server:getBrokerStock', function(source)
    return GlobalMasterStock
end)

RegisterNetEvent('zh-oasis:server:purchaseMasterExploit', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    if GlobalMasterStock <= 0 then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'Broker Error', description = 'The manifest is empty. Re-stock in progress.', type = 'error' })
    end

    local currentRC = player.PlayerData.metadata['zh_crypto_balance'] or 0
    if currentRC >= MasterPriceRC then
        -- Transaction
        player.Functions.SetMetaData('zh_crypto_balance', currentRC - MasterPriceRC)
        GlobalMasterStock = GlobalMasterStock - 1
        
        -- Reward: The Master Exploit
        exports.ox_inventory:AddItem(src, 'master_exploit', 1)
        
        TriggerClientEvent('ox_lib:notify', src, { title = 'Black Asset Authorized', description = 'You have manifest the Master Exploit. Guard it well.', type = 'success' })
        TriggerEvent('zh-oasis:server:syncAll', src)
        
        -- Global Alert (Anonymous)
        TriggerClientEvent('ox_lib:notify', -1, { title = 'NEXUS_ALERT', description = 'A Master Exploit manifest has been exfiltrated from the grid.', type = 'inform' })
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Broker Refusal', description = 'Insufficient cryptographic standing for this asset.', type = 'error' })
    end
end)

RegisterNetEvent('zh-oasis:server:restockBroker', function()
    GlobalMasterStock = 1
    TriggerClientEvent('ox_lib:notify', -1, { title = 'NEXUS_ALERT', description = 'Clandestine asset manifest has been restocked.', type = 'inform' })
end)

-- Master Exploit Copying Logic
RegisterNetEvent('zh-oasis:server:copyExploit', function(targetUSB)
    local src = source
    -- Requires Master Exploit in inventory
    local hasMaster = exports.ox_inventory:Search(src, 'count', 'master_exploit')
    if hasMaster <= 0 then return end

    -- Costs 5000 RC to copy
    local player = qbx:GetPlayer(src)
    local currentRC = player.PlayerData.metadata['zh_crypto_balance'] or 0
    if currentRC >= 5000 then
        player.Functions.SetMetaData('zh_crypto_balance', currentRC - 5000)
        exports.ox_inventory:AddItem(src, 'hacking_usb', 1)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Software Replication', description = 'Manifested a copy of the Master Exploit.', type = 'success' })
        TriggerEvent('zh-oasis:server:syncAll', src)
    end
end)

-- Global Restock Loop
CreateThread(function()
    while true do
        Wait(86400 * 1000) -- 24 Hours
        GlobalMasterStock = 1
        TriggerClientEvent('ox_lib:notify', -1, { title = 'NEXUS_ALERT', description = 'Clandestine asset manifest has been restocked.', type = 'inform' })
    end
end)
