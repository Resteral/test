-- ZH-Fishing: Server Rewards & Economy
local FISH_ITEMS = {
    sardine = 'fish_sardine', anchovy = 'fish_anchovy', perch = 'fish_perch',
    catfish = 'fish_catfish', bass = 'fish_bass', trout = 'fish_trout',
    walleye = 'fish_walleye', salmon = 'fish_salmon', tuna = 'fish_tuna',
    swordfish = 'fish_swordfish', marlin = 'fish_marlin',
    mako_shark = 'fish_shark', koi_legend = 'fish_golden_koi',
    boot = 'junk_boot', message = 'bottle_message'
}

RegisterNetEvent('zh-fishing:server:catchFish', function(fishId, tier, basePrice)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local itemName = FISH_ITEMS[fishId] or 'fish_sardine'

    -- Add fish to inventory
    exports.ox_inventory:AddItem(src, itemName, 1, {
        fishId = fishId,
        tier = tier,
        weight = math.random(1, 10) * 0.5,
        quality = math.random(70, 100)
    })

    -- XP reward scaled by tier
    local xp = Config.Levels.xpPerCatch + (tier * Config.Levels.xpPerRareCatch)
    exports['zh-oasis-hub']:AddXP(src, xp, 'Fish Caught: ' .. fishId)

    -- Oasis city XP too
    TriggerClientEvent('zh-oasis:server:addXP', src, xp, 'Fishing')

    -- Notify with rarity colour
    local tierLabels = { [0]='Junk', [1]='Common', [2]='Uncommon', [3]='Rare', [4]='🌟 LEGENDARY' }
    exports.qbx_core:Notify(src, string.format("Caught: %s [%s] | +%d XP", fishId, tierLabels[tier] or '?', xp), "success")

    -- Legendary alert to whole server
    if tier >= 4 then
        TriggerClientEvent('chat:addMessage', -1, {
            color = { 255, 215, 0 },
            multiline = true,
            args = { "🎣 LEGENDARY CATCH", string.format("%s just landed a %s!", GetPlayerName(src), fishId) }
        })
    end
end)

-- Sell fish at market
RegisterNetEvent('zh-fishing:server:sellAllFish', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local totalEarned = 0

    for fishId, itemName in pairs(FISH_ITEMS) do
        local count = exports.ox_inventory:GetItemCount(src, itemName)
        if count > 0 then
            -- Find fish data for price
            local fishData = nil
            for _, f in ipairs(Config.Fish) do
                if f.id == fishId then fishData = f break end
            end
            if fishData then
                local earned = fishData.price * count
                totalEarned = totalEarned + earned
                exports.ox_inventory:RemoveItem(src, itemName, count)
            end
        end
    end

    if totalEarned > 0 then
        player.Functions.AddMoney('cash', totalEarned, "Fish Market Sale")
        exports.qbx_core:Notify(src, string.format("Fish Market: Sold all catch for $%d.", totalEarned), "success")
        exports['zh-oasis-hub']:AddXP(src, math.floor(totalEarned / 10), 'Fish Market Sale')
    else
        exports.qbx_core:Notify(src, "You have no fish to sell.", "error")
    end
end)
