-- ZH Menus: Server Side Logic
RegisterNetEvent('zh-menus:server:sendInvoice', function(targetId, amount, reason)
    local src = source
    local sender = exports.qbx_core:GetPlayer(src)
    local receiver = exports.qbx_core:GetPlayer(targetId)

    if not sender or not receiver then return end

    -- Check if sender is a mechanic (security)
    if sender.PlayerData.job.name ~= 'mechanic' then return end

    -- Trigger Renewed-Banking invoice or simple subtraction
    -- Using qbx_core notification for the receiver
    TriggerClientEvent('zh-menus:client:receiveInvoice', targetId, src, amount, reason)
    exports.qbx_core:Notify(src, "Invoice sent to player " .. targetId .. " for $" .. amount, "success")
end)

RegisterNetEvent('zh-menus:server:payInvoice', function(senderId, amount, reason)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local mechanic = exports.qbx_core:GetPlayer(senderId)

    if not player or not mechanic then return end

    if player.Functions.RemoveMoney('bank', amount, reason) then
        mechanic.Functions.AddMoney('bank', amount, "Service payment: " .. reason)
        exports.qbx_core:Notify(src, "Invoice paid: $" .. amount, "success")
        exports.qbx_core:Notify(senderId, "Payment received: $" .. amount, "success")
    else
        exports.qbx_core:Notify(src, "Insufficient funds to pay invoice.", "error")
        exports.qbx_core:Notify(senderId, "Player could not afford the invoice.", "error")
    end
end)
-- Gang Recruitment
RegisterNetEvent('zh-menus:server:inviteToGang', function(targetId)
    local src = source
    local sender = exports.qbx_core:GetPlayer(src)
    local receiver = exports.qbx_core:GetPlayer(targetId)

    if not sender or not receiver then return end
    
    local gang = sender.PlayerData.gang
    if gang.name == 'none' or not gang.isboss then
        exports.qbx_core:Notify(src, "You do not have recruitment authority.", "error")
        return
    end

    -- In a real scenario, we'd send an invite request. For now, we'll set it directly.
    receiver.Functions.SetGang(gang.name, 0) -- Set to lowest grade
    exports.qbx_core:Notify(src, "Player " .. targetId .. " has been recruited into " .. gang.label, "success")
    exports.qbx_core:Notify(targetId, "You have been recruited into " .. gang.label, "success")
end)

-- Syndicate Vehicle Purchase
RegisterNetEvent('zh-menus:server:purchaseSyndicateVeh', function(model, price)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local gangName = player.PlayerData.gang.name
    if gangName == 'none' then return end

    -- Check Gang Bank (Renewed-Banking)
    local accountBalance = exports['Renewed-Banking']:getAccountMoney(gangName)
    
    if accountBalance >= price then
        exports['Renewed-Banking']:removeAccountMoney(gangName, price)
        
        -- Spawn vehicle near player or add to garage
        TriggerClientEvent('zh-menus:client:spawnSyndicateVeh', src, model)
        exports.qbx_core:Notify(src, "Purchase successful. " .. model .. " is being delivered.", "success")
        TriggerServerEvent('zh-oasis:server:addXP', 500, 'Syndicate Logistics Expanded')
    else
        exports.qbx_core:Notify(src, "Syndicate funds insufficient for this asset.", "error")
    end
end)

-- Syndicate Airdrop Request
RegisterNetEvent('zh-menus:server:requestAirdrop', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local gangName = player.PlayerData.gang.name
    if gangName == 'none' then return end

    local dropPrice = 50000
    local accountBalance = exports['Renewed-Banking']:getAccountMoney(gangName)
    
    if accountBalance >= dropPrice then
        exports['Renewed-Banking']:removeAccountMoney(gangName, dropPrice)
        
        local coords = GetEntityCoords(GetPlayerPed(src))
        TriggerClientEvent('zh-menus:client:startAirdrop', -1, coords) -- Notify everyone (Global Event!)
        
        exports.qbx_core:Notify(src, "Miljet inbound for supply drop. Secure the zone.", "success")
        TriggerServerEvent('zh-oasis:server:addXP', 1000, 'Syndicate Supply Operation')
    else
        exports.qbx_core:Notify(src, "Insufficient syndicate funds for a supply drop.", "error")
    end
end)
