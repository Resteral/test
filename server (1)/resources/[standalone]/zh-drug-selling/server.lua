local drugPrices = {
    ['weed_bud'] = { min = 50, max = 100 },
    ['meth_bag'] = { min = 150, max = 300 },
    ['coke_bag'] = { min = 200, max = 400 },
    ['concealed_ransom'] = { min = 500, max = 1000 }
}

exports('WrapRansom', function(event, item, inventory, slot, data)
    if event == 'usingItem' then
        local src = inventory.id
        local hasBloodMoney = exports.ox_inventory:GetItemCount(src, 'blood_money')
        if hasBloodMoney > 0 then
            if exports.ox_inventory:RemoveItem(src, 'ransom_drug', 1) then
                if exports.ox_inventory:RemoveItem(src, 'blood_money', 1) then
                    exports.ox_inventory:AddItem(src, 'concealed_ransom', 1)
                    exports.qbx_core:Notify(src, "You wrapped Ransom X in Blood Money to conceal it.", "success")
                else
                    -- Refund if blood money removal failed
                    exports.ox_inventory:AddItem(src, 'ransom_drug', 1)
                end
            end
        else
            exports.qbx_core:Notify(src, "You need Blood Money to wrap and conceal this drug.", "error")
        end
        return false -- false prevents ox_inventory from consuming raw drug automatically
    end
end)

RegisterNetEvent('zh-drugs:server:sellToNPC', function(drugId, isFavorite)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if exports.ox_inventory:RemoveItem(src, drugId, 1) then
        local priceConfig = drugPrices[drugId] or { min = 10, max = 50 }
        local payout = math.random(priceConfig.min, priceConfig.max)
        
        -- Bonus payout if it's their favorite drug
        if isFavorite then
            payout = math.floor(payout * 1.5)
            exports.qbx_core:Notify(src, "They loved it! You made a new client.", "success")
            -- Give extra rep
            TriggerEvent('zh-oasis:server:addXP', src, 200, 'Street Reputation Growth')
        else
            exports.qbx_core:Notify(src, "They bought it, but it wasn't exactly what they wanted.", "inform")
        end
        
        player.Functions.AddMoney('cash', payout, "Street Drug Sale")
        
        if drugId == 'concealed_ransom' then
            TriggerEvent('zh-turfs:server:addRep', src, 25)
        end
    end
end)

RegisterNetEvent('zh-drugs:server:completeTask', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Pay for completing a dead drop
    local payout = math.random(500, 1500)
    player.Functions.AddMoney('cash', payout, "Dead Drop Completion")
    
    -- Give an item reward occasionally
    if math.random() > 0.5 then
        exports.ox_inventory:AddItem(src, 'weed_bud', math.random(1, 3))
        exports.qbx_core:Notify(src, "You received cash and some product for your work.", "success")
    else
        exports.qbx_core:Notify(src, "You received cash for your work.", "success")
    end
    
    -- Extra rep
    TriggerEvent('zh-oasis:server:addXP', src, 300, 'Street Job Completion')
end)
