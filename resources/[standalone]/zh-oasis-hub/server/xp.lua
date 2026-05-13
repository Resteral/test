-- Oasis City: Global XP & Leveling System
local XP_PER_LEVEL = 1000

-- XP values per action
local XP_TABLE = {
    -- Criminal
    drug_sale           = 50,
    drug_lab_complete   = 200,
    heist_complete      = 1000,
    turf_captured       = 500,
    bounty_tracked      = 150,
    card_skimmer_used   = 100,
    vehicle_boosted     = 75,

    -- Civilian
    job_complete        = 30,
    job_food_bonus      = 20,
    cooking_complete    = 80,
    scavenging_loot     = 25,
    metal_detect_loot   = 40,

    -- Social
    bank_transaction    = 10,
    car_repaired        = 35,
}

exports('AddXP', function(source, amount, reason)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local currentXP = player.PlayerData.metadata['oasis_xp'] or 0
    local currentLevel = player.PlayerData.metadata['oasis_level'] or 1

    local newXP = currentXP + amount
    local leveledUp = false

    while newXP >= XP_PER_LEVEL do
        newXP = newXP - XP_PER_LEVEL
        currentLevel = currentLevel + 1
        leveledUp = true
    end

    player.Functions.SetMetaData('oasis_xp', newXP)
    player.Functions.SetMetaData('oasis_level', currentLevel)

    if leveledUp then
        TriggerClientEvent('zh-oasis:client:levelUp', src, currentLevel)
        -- VIP XP Bonus milestone
        if currentLevel == 25 then
            player.Functions.SetMetaData('oasis_vip', 'bronze')
            exports.qbx_core:Notify(src, "You have unlocked BRONZE VIP status!", "success")
        elseif currentLevel == 50 then
            player.Functions.SetMetaData('oasis_vip', 'gold')
            exports.qbx_core:Notify(src, "You have unlocked GOLD VIP status!", "success")
        end
    end

    exports.qbx_core:Notify(src, string.format("+%d XP: %s", amount, reason), "success")
end)

-- Convenience event
RegisterNetEvent('zh-oasis:server:addXP', function(amount, reason)
    exports['zh-oasis-hub']:AddXP(source, amount, reason)
end)

-- Convenience export for table-based award
exports('AwardXPByAction', function(source, action)
    local amt = XP_TABLE[action]
    if amt then
        exports['zh-oasis-hub']:AddXP(source, amt, action)
    end
end)

-- Callback for client to read XP
lib.callback.register('zh-oasis:server:getXP', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return 0, 1, 'none' end
    return
        player.PlayerData.metadata['oasis_xp'] or 0,
        player.PlayerData.metadata['oasis_level'] or 1,
        player.PlayerData.metadata['oasis_vip'] or 'none'
end)
