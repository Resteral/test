local turfs = {} -- Stores business ownership and association data

-- Business Definition
local businesses = {
    ['liquor_del_perro'] = { label = 'Del Perro Liquor', coords = vec3(-1222.0, -907.0, 12.0), radius = 10.0 },
    ['ltd_grove'] = { label = 'LTD Gasoline Grove', coords = vec3(-48.0, -1757.0, 29.0), radius = 15.0 },
    ['vanilla_unicorn'] = { label = 'The Vanilla Unicorn', coords = vec3(129.0, -1298.0, 29.0), radius = 20.0 }
}

-- Initialize turfs
for k, v in pairs(businesses) do
    turfs[k] = {
        ownerGroup = 'none',
        isAssociated = false,
        heat = 0,
        revenue = 500
    }
end

-- Business Threat Logic
RegisterNetEvent('zh-turf:server:threatenBusiness', function(businessId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Group Identity Requirement
    local hasChain = exports.ox_inventory:GetItem(src, 'group_chain', nil, true)
    if not hasChain or hasChain < 1 then
        exports.qbx_core:Notify(src, 'You must be wearing your Group Chain to represent your territory.', 'error')
        return
    end

    local biz = turfs[businessId]
    local currentTime = os.time()
    
    -- Check 8-hour cooldown
    if currentTime - biz.lastThreatTime < 28800 then
        exports.qbx_core:Notify(src, 'The owner is still reeling from the last encounter. Wait longer.', 'error')
        return
    end

    biz.threatCount = biz.threatCount + 1
    biz.lastThreatTime = currentTime
    biz.threatenedBy = player.PlayerData.citizenid

    if biz.threatCount == 1 then
        -- Alert Cops & Put out Warrant
        exports['ps-dispatch']:SuspiciousActivity() -- Example dispatch
        TriggerEvent('zh-police:server:addWarrant', player.PlayerData.citizenid, 'Extortion of Business')
        exports.qbx_core:Notify(src, 'First threat issued. You are now a person of interest.', 'warning')
    elseif biz.threatCount == 2 then
        biz.canBeRobbed = true
        exports.qbx_core:Notify(src, 'The owner is buckling. You can now rob the store to drain its wealth.', 'success')
    elseif biz.threatCount == 3 then
        -- Check if owner is online
        local owner = exports.qbx_core:GetPlayerByCitizenId(biz.owner_cid)
        if not owner then
            biz.threatCount = 2 -- Reset to 2 if owner is offline
            exports.qbx_core:Notify(src, 'The owner must be in the city to finalize the takeover.', 'error')
            return
        end
        exports.qbx_core:Notify(src, 'Final threat issued. The business is vulnerable in 30 minutes.', 'success')
    end
end)

-- Auto-Remove Inactive Owners (3 Day Rule)
CreateThread(function()
    while true do
        local currentTime = os.time()
        for k, v in pairs(turfs) do
            if v.owner_cid and (currentTime - v.last_played > 259200) then
                v.owner_cid = nil
                v.is_auctioned = true
                print('[Turf-Pro] Business ' .. k .. ' auto-auctioned due to inactivity.')
            end
        end
        Wait(60000) -- Check once per minute
    end
end)
-- Death Takeover Logic
AddEventHandler('qbx_core:server:onPlayerDeath', function(data)
    local victim = exports.qbx_core:GetPlayer(data.victim)
    if not victim then return end

    local victimCid = victim.PlayerData.citizenid

    for k, v in pairs(turfs) do
        if v.owner_cid == victimCid and v.threatCount >= 3 then
            local newOwner = v.threatened_by
            v.owner_cid = newOwner
            v.threatCount = 0
            v.threatened_by = nil
            v.lastThreatTime = 0
            v.is_auctioned = false
            
            TriggerClientEvent('zh-turf:client:updateBlips', -1, turfs)
            
            local threatener = exports.qbx_core:GetPlayerByCitizenId(newOwner)
            if threatener then
                exports.qbx_core:Notify(threatener.PlayerData.source, 'The previous owner is out of the picture. The business is yours.', 'success')
            end
            print('[Turf-Pro] Lethal takeover complete: ' .. k .. ' transferred to ' .. newOwner)
        end
    end
end)

-- Racket Acceleration Logic
RegisterNetEvent('zh-turf:server:accelerateThreat', function(businessId, amount)
    local biz = turfs[businessId]
    if not biz or biz.threatCount == 0 then return end

    -- Reduce lastThreatTime by 'amount' seconds (e.g. 3600 for 1 hour)
    biz.lastThreatTime = biz.lastThreatTime - amount
    
    local msg = string.format('Atmosphere compromised. Takeover accelerated by %d minutes.', math.floor(amount/60))
    local threatener = exports.qbx_core:GetPlayerByCitizenId(biz.threatened_by)
    if threatener then
        exports.qbx_core:Notify(threatener.PlayerData.source, msg, 'success')
    end
end)

RegisterNetEvent('zh-turf:server:toggleAssociation', function(businessId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local group = player.PlayerData.gang.name
    if turfs[businessId].ownerGroup ~= group then return end

    turfs[businessId].isAssociated = not turfs[businessId].isAssociated
    
    TriggerClientEvent('zh-turf:client:updateBlips', -1, turfs)
    local msg = turfs[businessId].isAssociated and 'Group identity is now PUBLIC for this site.' or 'Group identity is now ANONYMOUS.'
    exports.qbx_core:Notify(src, msg, 'inform')
end)

lib.callback.register('zh-turf:server:getTurfData', function()
    return turfs
end)
