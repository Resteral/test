local qbx = exports.qbx_core

-- =====================================
-- MECHANIC SYSTEM
-- =====================================

RegisterNetEvent('zh-oasis:server:consumeItem', function(itemName)
    local src = source
    exports.ox_inventory:RemoveItem(src, itemName, 1)
end)

-- =====================================
-- INVOICING SYSTEM
-- =====================================

RegisterNetEvent('zh-oasis:server:sendInvoice', function(targetId, amount, reason)
    local src = source
    local sender = qbx:GetPlayer(src)
    if not sender then return end

    local target = qbx:GetPlayer(targetId)
    if not target then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Invalid Target', description = 'The customer could not be found.', type = 'error' })
        return
    end

    local businessName = sender.PlayerData.job.label or 'Independent Contractor'
    
    TriggerClientEvent('ox_lib:notify', src, { title = 'Invoice Sent', description = 'Waiting for customer approval...', type = 'inform' })
    TriggerClientEvent('zh-oasis:client:receiveInvoice', targetId, src, amount, reason, businessName)
end)

RegisterNetEvent('zh-oasis:server:payInvoice', function(senderId, amount, reason, businessName)
    local src = source
    local payer = qbx:GetPlayer(src)
    local receiver = qbx:GetPlayer(senderId)
    
    if not payer or not receiver then return end

    local bankBalance = payer.PlayerData.money['bank']
    
    if bankBalance >= amount then
        payer.Functions.RemoveMoney('bank', amount, 'Paid Invoice: ' .. reason)
        
        -- Add money to receiver's business account (or personal pocket if no society)
        -- QBCore management usually handles society funds via exports['qb-management'] or similar.
        -- For robust fallback, we give it to their personal bank if society fails.
        local jobName = receiver.PlayerData.job.name
        
        -- Simplified society logic for QBox (assuming default qb-management or ox_banking)
        -- We'll add directly to the receiver's bank to guarantee they get paid for now.
        receiver.Functions.AddMoney('bank', amount, 'Invoice Revenue: ' .. reason)
        
        TriggerClientEvent('ox_lib:notify', src, { title = 'Invoice Paid', description = 'You paid $' .. amount .. ' to ' .. businessName, type = 'success' })
        TriggerClientEvent('ox_lib:notify', senderId, { title = 'Invoice Settled', description = 'Customer paid $' .. amount, type = 'success' })
        
        exports.txAdmin:logger(('Player %s paid an invoice of $%s to %s'):format(GetPlayerName(src), amount, GetPlayerName(senderId)))
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Transaction Failed', description = 'Insufficient bank funds.', type = 'error' })
        TriggerClientEvent('ox_lib:notify', senderId, { title = 'Transaction Failed', description = 'The customer has insufficient funds.', type = 'error' })
    end
end)

RegisterNetEvent('zh-oasis:server:refuseInvoice', function(senderId)
    local src = source
    TriggerClientEvent('ox_lib:notify', src, { title = 'Invoice Refused', type = 'inform' })
    TriggerClientEvent('ox_lib:notify', senderId, { title = 'Invoice Refused', description = 'The customer rejected the charge.', type = 'error' })
end)
