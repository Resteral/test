-- Safety check for ox_lib
if not lib then
    print('^1[zh-turf-elite] FATAL ERROR: ox_lib is not loaded! Check your manifest and ensure ox_lib starts before zh-turf-elite.^7')
    return
end

print('^2[zh-turf-elite] ^7Server-side logic initializing...')

lib.callback.register('zh-turfs:server:getUIData', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return {} end

    local cid = player.PlayerData.citizenid
    local groupId, group = exports['zh-turf-elite']:GetPlayerGroup(cid)
    
    local turfs = exports['zh-turf-elite']:GetTurfs()
    local businesses = exports['zh-turf-elite']:GetBusinesses()

    -- Process statistics
    local turfCount = 0
    if groupId then
        for _, t in pairs(turfs) do
            if t.ownerId == groupId then turfCount = turfCount + 1 end
        end
    end

    local totalProfit = 0
    if groupId then
        for _, b in pairs(businesses) do
            if b.ownerId == groupId then
                totalProfit = totalProfit + (b.revenue or 0)
            end
        end
    end

    return {
        playerName = player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname,
        group = group,
        stats = {
            turfCount = turfCount,
            influence = "12.5%", -- Placeholder for complex calc
            profit = totalProfit
        },
        leaderboard = exports['zh-turf-elite']:GetGroupLeaderboard(),
        businesses = exports['zh-turf-elite']:GetGroupBusinesses(groupId),
        hideout = exports['zh-housing-lite']:GetPlayerHideout(src)
    }
end)


RegisterNetEvent('zh-turfs:server:heistUpdate', function(heist, status)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = exports['zh-turf-elite']:GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId then return end

    if status == 'hacked' then
        exports['zh-turf-elite']:AddGroupPoints(groupId, 50)
        exports.qbx_core:Notify(src, 'Security breach successful. Group Influence +50', 'success')
        exports.txAdmin:logger(('Player %s (%s) hacked a heist for group %s'):format(GetPlayerName(src), player.PlayerData.citizenid, group.name))
    elseif status == 'looted' then
        exports['zh-turf-elite']:AddGroupPoints(groupId, 100)
        exports.qbx_core:Notify(src, 'Vault emptied. Group Influence +100', 'success')
        exports.txAdmin:logger(('Player %s (%s) emptied a vault for group %s'):format(GetPlayerName(src), player.PlayerData.citizenid, group.name))
    end
end)

RegisterNetEvent('zh-turfs:server:resetHeists', function()
    local src = source
    -- Add admin check here
    TriggerClientEvent('zh-turfs:client:resetHeistState', -1)
    exports.qbx_core:Notify(src, 'All heist states have been reset globally.', 'success')
    exports.txAdmin:logger(('Administrator %s reset all heist states.'):format(GetPlayerName(src)))
end)
