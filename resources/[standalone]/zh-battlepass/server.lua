-- ZH Battle Pass: Server Logic
local xpPerLevel = 1000

local function getPlayerData(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then 
        return { level = 1, xp = 0, isElite = false }
    end
    
    return {
        level = player.PlayerData.metadata['zh_bp_level'] or 1,
        xp = player.PlayerData.metadata['zh_bp_xp'] or 0,
        isElite = player.PlayerData.metadata['zh_bp_premium'] or false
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
        exports.qbx_core:Notify(src, "BATTLEPASS LEVEL UP: LEVEL " .. level, "success")
    end

    player.Functions.SetMetaData('zh_bp_level', level)
    player.Functions.SetMetaData('zh_bp_xp', xp)
end)

-- Initial metadata setup
exports.qbx_core:CreateUseableItem('bp_upgrade', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    player.Functions.SetMetaData('zh_bp_premium', true)
    exports.ox_inventory:RemoveItem(source, 'bp_upgrade', 1)
    exports.qbx_core:Notify(source, "PREMIUM BATTLEPASS ACTIVATED", "success")
end)
