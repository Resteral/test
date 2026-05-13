local ransomStock = 0

RegisterNetEvent('zh-blackmarket:server:sellRansom', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Check for Ransom + Blood Money wrap
    local hasRansom = exports.ox_inventory:Search(src, 'count', 'ransom_drug')
    local hasBloodMoney = exports.ox_inventory:Search(src, 'count', 'blood_money')

    if hasRansom >= amount and hasBloodMoney >= (amount * 1000) then -- $1k blood money per drug
        exports.ox_inventory:RemoveItem(src, 'ransom_drug', amount)
        exports.ox_inventory:RemoveItem(src, 'blood_money', amount * 1000)
        
        ransomStock = ransomStock + amount
        local payout = amount * 5000 -- $5k clean cash payout
        player.Functions.AddMoney('cash', payout, "Blackmarket Ransom Sale")
        
        exports.qbx_core:Notify(src, "Sold " .. amount .. " Ransom. Stock updated.", "success")
        TriggerServerEvent('zh-oasis:server:addXP', 1000, 'Blackmarket Logistics')
        
        -- Sync stock to clients
        TriggerClientEvent('zh-blackmarket:client:syncStock', -1, ransomStock)
    end
end)

lib.callback.register('zh-blackmarket:server:getStock', function()
    return ransomStock
end)

RegisterNetEvent('zh-blackmarket:server:buyRansom', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if ransomStock >= amount then
        local price = amount * 7500
        if player.Functions.RemoveMoney('cash', price, "Bought Blackmarket Ransom") then
            ransomStock = ransomStock - amount
            exports.ox_inventory:AddItem(src, 'ransom_drug', amount)
            exports.qbx_core:Notify(src, "Purchased " .. amount .. " Ransom.", "success")
            TriggerClientEvent('zh-blackmarket:client:syncStock', -1, ransomStock)
        end
    end
end)
