-- Server-side data for active facilities
-- Note: Bitcoin Miner callbacks and events were moved to the new-shit resource.

RegisterNetEvent('zh-oasis:server:washCashMachine', function(amount)
    local src = source
    local count = exports.ox_inventory:Search(src, 'count', 'marked_bills')
    
    if count >= amount then
        -- 15% fee
        local clean = math.floor(amount * 0.85)
        exports.ox_inventory:RemoveItem(src, 'marked_bills', amount)
        exports.ox_inventory:AddItem(src, 'money', clean)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Wash Complete', description = 'Cleaned ' .. amount .. ' marked bills into ' .. clean .. ' clean cash.', type = 'success' })
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Wash Failed', description = 'You do not have enough marked bills.', type = 'error' })
    end
end)
