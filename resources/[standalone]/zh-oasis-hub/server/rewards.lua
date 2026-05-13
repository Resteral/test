-- Oasis Hub: Battle Pass Reward System
local Rewards = {
    [1] = { type = 'item', name = 'metal_scrap', amount = 10, label = 'Starter Scrap Pack' },
    [5] = { type = 'money', amount = 5000, label = 'Oasis Stimulus' },
    [10] = { type = 'item', name = 'lockpick', amount = 5, label = 'Toolkit' },
    [14] = { type = 'item', name = 'signal_jammer', amount = 1, label = 'Elite Skimmer' },
    [18] = { type = 'item', name = 'weapon_frame', amount = 1, label = 'Tactical Chassis' },
    [22] = { type = 'item', name = 'laptop_fleeca', amount = 1, label = 'Pre-Flashed Laptop' },
    [25] = { type = 'item', name = 'weapon_barrel', amount = 2, label = 'Match Grade Barrels' },
    [30] = { type = 'money', amount = 100000, label = 'Syndicate Payout' },
}

RegisterNetEvent('zh-oasis:server:claimReward', function(level)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local currentLevel = player.PlayerData.metadata['oasis_level'] or 1
    local claimed = player.PlayerData.metadata['oasis_rewards_claimed'] or {}

    if level > currentLevel then
        return exports.qbx_core:Notify(src, "Level too low to claim this reward.", "error")
    end

    if claimed[tostring(level)] then
        return exports.qbx_core:Notify(src, "You have already claimed this reward.", "error")
    end

    local reward = Rewards[level]
    if not reward then return end

    if reward.type == 'item' then
        exports.ox_inventory:AddItem(src, reward.name, reward.amount)
    elseif reward.type == 'money' then
        player.Functions.AddMoney('bank', reward.amount, "Battle Pass Reward")
    end

    claimed[tostring(level)] = true
    player.Functions.SetMetaData('oasis_rewards_claimed', claimed)
    
    exports.qbx_core:Notify(src, "Claimed: " .. reward.label, "success")
    
    -- Update UI
    TriggerClientEvent('zh-oasis:client:updateRewards', src, claimed)
end)

lib.callback.register('zh-oasis:server:getClaimedRewards', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return {} end
    return player.PlayerData.metadata['oasis_rewards_claimed'] or {}
end)
