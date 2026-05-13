-- ZH Nexus: Bounty Tracking Server Logic
lib.callback.register('zh-nexus:server:calculateTrackerChance', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return 0, false end

    -- Fetch Underworld Stats
    local drugSales = player.PlayerData.metadata['drug_sales_count'] or 0
    local blackmarketRep = player.PlayerData.metadata['blackmarket_rep'] or 0
    
    -- Base 10% + Sales Mod + Rep Mod
    local baseChance = 10.0
    local salesMod = drugSales / 100.0 -- +1% per 100 sales
    local repMod = blackmarketRep / 10.0 -- +1% per 10 rep
    
    local totalChance = baseChance + salesMod + repMod
    if totalChance > 95.0 then totalChance = 95.0 end -- Cap at 95%
    
    local roll = math.random(1, 100)
    local success = roll <= totalChance
    
    return totalChance, success
end)

RegisterNetEvent('zh-nexus:server:startTracking', function(targetId)
    local src = source
    local target = tonumber(targetId)
    
    if not target or not GetPlayerName(target) then return end
    
    local targetCoords = GetEntityCoords(GetPlayerPed(target))
    TriggerClientEvent('zh-nexus:client:createBountyBlip', src, targetCoords)
end)
