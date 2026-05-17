-- ZH Battle Pass: Server Logic
local xpPerLevel = 1000

local rewards = {
    [1] = function(src, player) player.Functions.AddMoney('cash', 5000, "Battlepass Tier 1") return "Claimed $5,000 Cash!" end,
    [2] = function(src, player) exports.ox_inventory:AddItem(src, 'clothing_mask', 1) return "Claimed Tactical Mask!" end,
    [3] = function(src, player) exports.ox_inventory:AddItem(src, 'stim_pill', 2) return "Claimed 2x Stim Pills!" end,
    [4] = function(src, player) exports.ox_inventory:AddItem(src, 'usb_tier1', 5) return "Claimed 5x Blue USB Mk.I!" end,
    [5] = function(src, player) exports.ox_inventory:AddItem(src, 'WEAPON_CERAMICPISTOL', 1) return "Claimed Suppressed Ceramic Pistol!" end,
    [6] = function(src, player) player.Functions.AddMoney('cash', 15000, "Battlepass Tier 6") return "Claimed $15,000 Cash!" end,
    [7] = function(src, player) exports.ox_inventory:AddItem(src, 'armour', 1) return "Claimed Body Armor!" end,
    [8] = function(src, player) exports.ox_inventory:AddItem(src, 'usb_tier2', 1) return "Claimed Green USB Mk.II!" end,
    [9] = function(src, player) 
        local balance = player.PlayerData.metadata['zh_crypto_balance'] or 0
        player.Functions.SetMetaData('zh_crypto_balance', balance + 10)
        return "Claimed 10x Ransom Credits (RC)!" 
    end,
    [10] = function(src, player) exports.ox_inventory:AddItem(src, 'usb_tier3', 1) return "Claimed Red USB Mk.III!" end,
    [11] = function(src, player) exports.ox_inventory:AddItem(src, 'lockpick', 5) return "Claimed 5x Lockpicks!" end,
    [12] = function(src, player) player.Functions.AddMoney('cash', 50000, "Battlepass Tier 12") return "Claimed $50,000 Cash Bonus!" end
}

local function getPlayerData(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then 
        return { level = 1, xp = 0, isElite = false, claimed = {} }
    end
    
    local claimed = player.PlayerData.metadata['zh_bp_claimed'] or {}
    if type(claimed) == 'string' then
        claimed = json.decode(claimed) or {}
    end

    return {
        level = player.PlayerData.metadata['zh_bp_level'] or 1,
        xp = player.PlayerData.metadata['zh_bp_xp'] or 0,
        isElite = player.PlayerData.metadata['zh_bp_premium'] or false,
        claimed = claimed
    }
end

lib.callback.register('zh-battlepass:server:getStatus', function(source)
    return getPlayerData(source)
end)

RegisterNetEvent('zh-battlepass:server:addXP', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local level = player.PlayerData.metadata['zh_bp_level'] or 1
    local xp = player.PlayerData.metadata['zh_bp_xp'] or 0
    
    xp = xp + amount
    
    if xp >= xpPerLevel then
        xp = xp - xpPerLevel
        level = level + 1
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Battle Pass',
            description = "LEVEL UP: LEVEL " .. level,
            type = 'success'
        })
    end

    player.Functions.SetMetaData('zh_bp_level', level)
    player.Functions.SetMetaData('zh_bp_xp', xp)
end)

lib.callback.register('zh-battlepass:server:claimReward', function(source, level)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false, "Operative signature not found." end

    local currentLevel = player.PlayerData.metadata['zh_bp_level'] or 1
    local isElite = player.PlayerData.metadata['zh_bp_premium'] or false
    local claimed = player.PlayerData.metadata['zh_bp_claimed'] or {}

    if type(claimed) == 'string' then
        claimed = json.decode(claimed) or {}
    end

    if level > currentLevel then
        return false, "This battlepass tier is currently locked."
    end

    if claimed[tostring(level)] then
        return false, "This tier reward has already been claimed."
    end

    local eliteLevels = { [3]=true, [5]=true, [8]=true, [10]=true, [12]=true }
    if eliteLevels[level] and not isElite then
        return false, "Elite Battlepass activation required to claim this reward."
    end

    local rewardFunc = rewards[level]
    if not rewardFunc then
        return false, "Invalid reward configuration."
    end

    local msg = rewardFunc(src, player)
    
    claimed[tostring(level)] = true
    player.Functions.SetMetaData('zh_bp_claimed', claimed)

    return true, msg
end)

-- Initial metadata setup
exports.qbx_core:CreateUseableItem('bp_upgrade', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    player.Functions.SetMetaData('zh_bp_premium', true)
    exports.ox_inventory:RemoveItem(source, 'bp_upgrade', 1)
    TriggerClientEvent('ox_lib:notify', source, {
        title = 'Premium Battlepass',
        description = 'PREMIUM BATTLEPASS ACTIVATED',
        type = 'success'
    })
end)
