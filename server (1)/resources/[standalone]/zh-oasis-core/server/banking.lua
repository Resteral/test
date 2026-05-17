-- OASIS_UNIFIED_CORE // BANKING_PROTOCOL
-- Manages the exfiltration and transfer of RC (Crypto) assets.

RegisterNetEvent('zh-oasis:server:transferRC', function(targetId, amount)
    local src = source
    local sender = exports.qbx_core:GetPlayer(src)
    local targetIdNum = tonumber(targetId)
    local amountNum = tonumber(amount)
    
    if not sender or not targetIdNum or not amountNum or amountNum <= 0 then 
        return TriggerClientEvent('ox_lib:notify', src, { title = 'INVALID_SIGNAL', type = 'error' })
    end

    local senderBalance = sender.PlayerData.metadata['zh_crypto_balance'] or 0
    if senderBalance < amountNum then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'INSUFFICIENT_CRYPTO', type = 'error' })
    end

    local receiver = exports.qbx_core:GetPlayer(targetIdNum)
    if not receiver then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'TARGET_OFFLINE', type = 'error' })
    end

    -- Perform Transfer
    local receiverBalance = receiver.PlayerData.metadata['zh_crypto_balance'] or 0
    sender.Functions.SetMetaData('zh_crypto_balance', senderBalance - amountNum)
    receiver.Functions.SetMetaData('zh_crypto_balance', receiverBalance + amountNum)

    -- Log Transaction
    pcall(function()
        MySQL.insert('INSERT INTO zh_criminal_activity (citizenid, type, details, amount) VALUES (?, ?, ?, ?)', {
            sender.PlayerData.citizenid,
            'CRYPTO_TRANSFER',
            'Sent to: ' .. receiver.PlayerData.citizenid,
            amountNum
        })
    end)

    -- Sync Clients
    TriggerEvent('zh-oasis:server:syncAll', src)
    TriggerEvent('zh-oasis:server:syncAll', targetIdNum)

    TriggerClientEvent('ox_lib:notify', src, { title = 'TRANSFER_COMPLETE', description = 'Successfully sent ' .. amountNum .. ' RC.', type = 'success' })
    TriggerClientEvent('ox_lib:notify', targetIdNum, { title = 'SIGNAL_RECEIVED', description = 'Received ' .. amountNum .. ' RC from Operative.', type = 'inform' })
end)

-- POS / Invoicing System
RegisterNetEvent('zh-banking:server:sendInvoice', function(targetId, amount, reason)
    local src = source
    local sender = exports.qbx_core:GetPlayer(src)
    local receiver = exports.qbx_core:GetPlayer(tonumber(targetId))

    if not receiver then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'ERROR', description = 'Citizen not found in the city.', type = 'error' })
    end

    local senderName = sender.PlayerData.charinfo.firstname .. ' ' .. sender.PlayerData.charinfo.lastname
    TriggerClientEvent('zh-banking:client:receiveInvoice', receiver.PlayerData.source, src, senderName, tonumber(amount), reason)
    TriggerClientEvent('ox_lib:notify', src, { title = 'INVOICE SENT', description = 'Sent an invoice for $' .. amount .. ' to Citizen ' .. targetId, type = 'success' })
end)

RegisterNetEvent('zh-banking:server:payInvoice', function(billerId, amount, reason, accepted)
    local src = source
    local payer = exports.qbx_core:GetPlayer(src)
    local biller = exports.qbx_core:GetPlayer(tonumber(billerId))

    if not accepted then
        if biller then
            TriggerClientEvent('ox_lib:notify', biller.PlayerData.source, { title = 'INVOICE DECLINED', description = 'The citizen refused to pay the invoice.', type = 'error' })
        end
        return
    end

    if payer.Functions.RemoveMoney('bank', amount, reason) then
        if biller then
            biller.Functions.AddMoney('bank', amount, reason)
            TriggerClientEvent('ox_lib:notify', biller.PlayerData.source, { title = 'INVOICE PAID', description = 'Received $' .. amount .. ' from invoice.', type = 'success' })
        end
        TriggerClientEvent('ox_lib:notify', src, { title = 'PAYMENT COMPLETE', description = 'Paid invoice of $' .. amount, type = 'success' })
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'INSUFFICIENT FUNDS', description = 'You do not have enough money in the bank.', type = 'error' })
        if biller then
            TriggerClientEvent('ox_lib:notify', biller.PlayerData.source, { title = 'PAYMENT FAILED', description = 'The citizen has insufficient funds.', type = 'error' })
        end
    end
end)

-- ── Wallet Cash Deposits / Withdrawals ──────────────────────────────
RegisterNetEvent('zh-oasis:server:depositCashWallet', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player or not amount or amount <= 0 then return end

    local physicalCash = exports.ox_inventory:GetItemCount(src, 'cash') or 0
    if physicalCash < amount then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'NO PHYSICAL CASH', description = 'You do not have enough cash in your inventory.', type = 'error' })
    end

    if exports.ox_inventory:RemoveItem(src, 'cash', amount) then
        player.Functions.AddMoney('cash', amount, "Wallet Deposit")
        TriggerClientEvent('ox_lib:notify', src, { title = 'CASH DEPOSITED', description = 'Deposited $' .. amount .. ' into your wallet.', type = 'success' })
        
        -- Trigger client balance refresh via phone update
        local updatedCash = player.PlayerData.money['cash']
        local updatedCrypto = player.PlayerData.metadata['zh_crypto_balance'] or 0
        TriggerClientEvent('zh-oasis:client:updateWalletBalance', src, updatedCash, updatedCrypto)
    end
end)

RegisterNetEvent('zh-oasis:server:withdrawCashWallet', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player or not amount or amount <= 0 then return end

    local digitalCash = player.PlayerData.money['cash'] or 0
    if digitalCash < amount then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'INSUFFICIENT FUNDS', description = 'You do not have enough cash in your wallet.', type = 'error' })
    end

    local canCarry = exports.ox_inventory:CanCarryItem(src, 'cash', amount)
    if not canCarry then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'TOO HEAVY', description = 'Your inventory is too heavy to carry this cash.', type = 'error' })
    end

    if player.Functions.RemoveMoney('cash', amount, "Wallet Withdrawal") then
        exports.ox_inventory:AddItem(src, 'cash', amount)
        TriggerClientEvent('ox_lib:notify', src, { title = 'CASH WITHDRAWN', description = 'Withdrew $' .. amount .. ' in physical cash.', type = 'success' })
        
        -- Trigger client balance refresh via phone update
        local updatedCash = player.PlayerData.money['cash']
        local updatedCrypto = player.PlayerData.metadata['zh_crypto_balance'] or 0
        TriggerClientEvent('zh-oasis:client:updateWalletBalance', src, updatedCash, updatedCrypto)
    end
end)

-- Retrieve Dynamic Holographic Wallet Credentials (stolen card logic & housing)
RegisterNetEvent('zh-oasis:server:getWalletData', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local cid = player.PlayerData.citizenid
    local dob = player.PlayerData.charinfo.birthdate or "12/29/1995"
    local gender = player.PlayerData.charinfo.gender == 0 and "M" or "F"
    
    -- Check physical items in inventory (able to be stolen)
    local hasID = exports.ox_inventory:GetItemCount(src, 'driver_license') > 0
    if not hasID then
        hasID = exports.ox_inventory:GetItemCount(src, 'id_card') > 0
    end
    
    local hasDebit = exports.ox_inventory:GetItemCount(src, 'debit_card') > 0

    -- Query house address from database (zh-housing-oasis label)
    local address = "No Registered Address"
    local success, result = pcall(function()
        return MySQL.single.await('SELECT label FROM zh_houses WHERE owner_cid = ? LIMIT 1', { cid })
    end)
    if success and result and result.label then
        address = result.label
    end

    TriggerClientEvent('zh-oasis:client:receiveWalletData', src, {
        name = player.PlayerData.charinfo.firstname .. " " .. player.PlayerData.charinfo.lastname,
        cid = cid,
        rank = player.PlayerData.metadata['zh_syndicate_rank'] or "INITIATE",
        dob = dob,
        gender = gender,
        hasID = hasID,
        hasDebit = hasDebit,
        address = address
    })
end)
