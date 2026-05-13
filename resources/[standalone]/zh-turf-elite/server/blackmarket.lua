RegisterNetEvent('zh-turfs:server:openDealerShop', function()
    local src = source
    -- Here we would trigger the ox_inventory shop
    -- For now we just notify
    exports.qbx_core:Notify(src, 'The Alchemist shows you his restricted supplies.', 'inform')
end)

RegisterNetEvent('zh-turfs:server:mixSuccess', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
    local saveChance = 0
    if group and group.points >= 250 then saveChance = 15 end

    if math.random(1, 100) > saveChance then
        exports.ox_inventory:RemoveItem(src, 'precursor_a', 1)
        exports.ox_inventory:RemoveItem(src, 'precursor_b', 1)
    else
        exports.qbx_core:Notify(src, 'Perk: Efficient Chemistry saved your materials!', 'success')
    end
    
    exports.ox_inventory:AddItem(src, 'pure_meth', 1)
    
    exports.qbx_core:Notify(src, 'The reaction was successful. You created Pure Meth!', 'success')
end)

RegisterNetEvent('zh-turfs:server:mixFail', function()
    local src = source
    exports.ox_inventory:RemoveItem(src, 'precursor_a', 1)
    exports.ox_inventory:RemoveItem(src, 'precursor_b', 1)
    exports.qbx_core:Notify(src, 'The mixture exploded!', 'error')
end)

RegisterNetEvent('zh-turfs:server:completeAlchemistQuest', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    exports.ox_inventory:RemoveItem(src, 'pure_meth', 5)
    player.Functions.AddMoney('cash', 10000, 'Alchemist quest reward')
    -- Logic to unlock cheaper items would go here
end)

RegisterNetEvent('zh-turfs:server:negotiateSale', function(drug)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
    local successThreshold = 70
    if group and group.points >= 100 then successThreshold = 85 end

    local roll = math.random(1, 100)
    if roll <= successThreshold then
        -- Success
        local price = 500
        if drug == 'pure_meth' then price = 1200
        elseif drug == 'weed_baggy' then price = 300
        elseif drug == 'weed_raw' then price = 150 end

        exports.ox_inventory:RemoveItem(src, drug, 1)
        player.Functions.AddMoney('cash', price, 'Street drug sale')
        exports.qbx_core:Notify(src, 'Sold for $' .. price, 'success')
    elseif roll <= 95 then
        exports.qbx_core:Notify(src, 'They aren\'t interested.', 'inform')
    else
        exports.qbx_core:Notify(src, 'They are calling the cops!', 'error')
        -- Alert police logic
    end
end)

RegisterNetEvent('zh-turfs:server:callPolice', function(coords)
    -- Integration with dispatch
    print('[ZH-Turfs] Police alert at ' .. tostring(coords))
end)
