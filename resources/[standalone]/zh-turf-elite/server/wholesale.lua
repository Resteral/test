RegisterNetEvent('zh-turfs:server:wholesaleSell', function(item, count, unitPrice)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Re-verify count
    local actualCount = exports.ox_inventory:Search(src, 'count', item)
    if actualCount < count then return end

    local totalPay = count * unitPrice
    exports.ox_inventory:RemoveItem(src, item, count)
    
    -- Pay partially in dirty money? (Optional, using bank for now)
    player.Functions.AddMoney('bank', totalPay, 'Wholesale shipment payment')
    
    exports.qbx_core:Notify(src, 'Shipment delivered. You received $' .. totalPay .. ' in your offshore account.', 'success')
    
    -- Chance for police raid during wholesale?
    if math.random(1, 100) > 90 then
        TriggerClientEvent('ox_lib:notify', -1, {
            title = 'Port Security Alert',
            description = 'Unauthorized activity detected at the Docks!',
            type = 'error'
        })
    end
end)
