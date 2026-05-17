local drugPrices = {
    ['weed_bud'] = { min = 50, max = 100 },
    ['meth_bag'] = { min = 150, max = 300 },
    ['coke_bag'] = { min = 200, max = 400 },
    ['ransom_drug'] = { min = 500, max = 1000 }
}

RegisterNetEvent('zh-drugs:server:sellToNPC', function(drugId, isFavorite)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if drugId == 'ransom_drug' then
        local hasBloodMoney = exports.ox_inventory:GetItemCount(src, 'blood_money')
        if hasBloodMoney < 1 then
            exports.qbx_core:Notify(src, "You need Blood Money to wrap the Ransom X.", "error")
            return
        end
    end

    if exports.ox_inventory:RemoveItem(src, drugId, 1) then
        if drugId == 'ransom_drug' then
            exports.ox_inventory:RemoveItem(src, 'blood_money', 1)
        end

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
        
        if drugId == 'ransom_drug' then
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
