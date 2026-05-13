RegisterNetEvent('zh-drugs:server:sellToNPC', function(type)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if type == 'ransom_drug' then
        if exports.ox_inventory:RemoveItem(src, 'ransom_drug', 1) then
            -- High Rep/XP, Low Cash
            local payout = math.random(2000, 3000)
            player.Functions.AddMoney('cash', payout, "Street Drug Sale")
            
            -- Points/Rep logic (Syndicate Influence)
            TriggerServerEvent('zh-oasis:server:addXP', 500, 'Street Reputation Growth')
            TriggerEvent('zh-turfs:server:addRep', src, 25) -- Custom turf rep event
            
            exports.qbx_core:Notify(src, "Sold 1x Ransom. Territory influence increased.", "success")
        end
    end
end)
