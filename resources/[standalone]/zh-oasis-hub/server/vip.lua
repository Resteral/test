-- Oasis Hub: VIP System
-- Tiers: bronze, silver, gold, elite

local VIP_PRICES = {
    bronze  = 500000,   -- $500k in-game
    silver  = 1500000,  -- $1.5M
    gold    = 5000000,  -- $5M
    elite   = 15000000  -- $15M (exclusive)
}

local VIP_PERKS = {
    bronze = {
        xp_boost    = 1.25,  -- 25% more XP
        salary      = 1000,  -- bonus per hour
        label       = 'BRONZE_VIP'
    },
    silver = {
        xp_boost    = 1.5,
        salary      = 2500,
        label       = 'SILVER_VIP'
    },
    gold = {
        xp_boost    = 2.0,
        salary      = 7500,
        label       = 'GOLD_VIP'
    },
    elite = {
        xp_boost    = 3.0,
        salary      = 25000,
        label       = 'ELITE_SYNDICATE'
    }
}

lib.callback.register('zh-oasis:server:purchaseVIP', function(source, tier)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false, 'Player not found' end

    local price = VIP_PRICES[tier]
    if not price then return false, 'Invalid tier' end

    local bankBalance = player.PlayerData.money['bank'] or 0
    if bankBalance < price then
        return false, string.format("Insufficient funds. %s VIP costs $%s.", tier:upper(), price)
    end

    player.Functions.RemoveMoney('bank', price, "VIP Purchase: " .. tier)
    player.Functions.SetMetaData('oasis_vip', tier)

    -- Give VIP badge item
    exports.ox_inventory:AddItem(src, 'vip_card_' .. tier, 1)

    exports.qbx_core:Notify(src, string.format("Welcome to %s! Enjoy your perks.", VIP_PERKS[tier].label), "success")
    return true, VIP_PERKS[tier].label
end)

-- Hourly VIP Salary Loop
CreateThread(function()
    while true do
        Wait(3600000) -- 1 hour
        local players = exports.qbx_core:GetPlayers()
        for _, src in ipairs(players) do
            local player = exports.qbx_core:GetPlayer(src)
            if player then
                local vip = player.PlayerData.metadata['oasis_vip']
                if vip and VIP_PERKS[vip] then
                    local salary = VIP_PERKS[vip].salary
                    player.Functions.AddMoney('bank', salary, "VIP Hourly Dividend")
                    exports.qbx_core:Notify(src, string.format("VIP Dividend: +$%s credited to your account.", salary), "success")
                end
            end
        end
    end
end)

-- Expose VIP check export
exports('GetVIPTier', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return 'none' end
    return player.PlayerData.metadata['oasis_vip'] or 'none'
end)

-- XP boost integration (used in xp.lua's AddXP)
exports('GetXPMultiplier', function(source)
    local tier = exports['zh-oasis-hub']:GetVIPTier(source)
    if VIP_PERKS[tier] then return VIP_PERKS[tier].xp_boost end
    return 1.0
end)
