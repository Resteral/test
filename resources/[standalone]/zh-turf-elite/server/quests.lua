RegisterNetEvent('zh-turfs:server:startQuest', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Give starter supplies
    exports.ox_inventory:AddItem(src, 'weed_seed', 5)
    exports.ox_inventory:AddItem(src, 'plant_box', 1)
    exports.ox_inventory:AddItem(src, 'fertilizer', 2)
    
    exports.qbx_core:Notify(src, 'Vlad handed you a box of supplies.', 'inform')
end)

-- Quest Completion Reward
RegisterNetEvent('zh-turfs:server:completeQuest', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Reward: Access to the /turfs menu or a special group
    player.Functions.AddMoney('cash', 5000, 'Quest completion reward')
    exports.qbx_core:Notify(src, 'You have proven yourself. Vlad has introduced you to the Syndicate.', 'success')
end)
