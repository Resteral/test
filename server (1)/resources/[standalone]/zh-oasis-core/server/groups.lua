local qbx = exports.qbx_core

local SyndicateGroups = {} -- [groupName] = { leader = cid, members = {}, revenue = 0, currentStep = 1 }

-- Create/Join Group via Nexus
RegisterNetEvent('zh-nexus:server:initializeGroup', function(groupName)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end
    
    local cid = player.PlayerData.citizenid

    if not SyndicateGroups[groupName] then
        SyndicateGroups[groupName] = {
            leader = cid,
            members = { cid },
            revenue = 500000, -- Initial baseline
            currentStep = 1
        }
        player.Functions.SetMetaData('zh_group_name', groupName)
        exports['zh-oasis-hub']:AddXP(src, 1000, "Syndicate Cell Manifested")
        lib.notify(src, { title = 'Nexus Architecture', description = 'Group ' .. groupName .. ' manifest as lead cell.', type = 'success' })
    else
        -- Join Logic
        table.insert(SyndicateGroups[groupName].members, cid)
        player.Functions.SetMetaData('zh_group_name', groupName)
        lib.notify(src, { title = 'Nexus Link', description = 'Neural link established with ' .. groupName, type = 'inform' })
    end
    
    TriggerEvent('zh-oasis:server:syncAll', src)
end)

local TurfSectors = {
    docks = { coords = vec3(1205.5, -3115.1, 5.5), label = "TACTICAL_DOCKS", sprite = 478, currentOwner = "UNALIGNED" },
    vault = { coords = vec3(255.0, 220.0, 106.0), label = "FIDELITY_VAULT", sprite = 500, currentOwner = "UNALIGNED" },
    market = { coords = vec3(114.7, -1960.5, 20.3), label = "BLACK_MARKET_GRID", sprite = 605, currentOwner = "UNALIGNED" },
    laundry = { coords = vec3(-1055.5, -1450.2, 5.0), label = "LAUNDRY_HUB", sprite = 459, currentOwner = "UNALIGNED" },
    outpost = { coords = vec3(1693.0, 3760.0, 35.0), label = "SPECTRE_OUTPOST", sprite = 477, currentOwner = "UNALIGNED" }
}

-- Progress Heist Step
RegisterNetEvent('zh-nexus:server:advanceStep', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end
    
    local groupName = player.PlayerData.metadata['zh_group_name']
    if groupName and SyndicateGroups[groupName] then
        local group = SyndicateGroups[groupName]
        if group.currentStep < 3 then
            group.currentStep = group.currentStep + 1
            group.revenue = group.revenue + 250000 -- Increase revenue manifest
            
            -- Automatically claim Fidelity Vault turf for the cell!
            TurfSectors['vault'].currentOwner = groupName
            TriggerClientEvent('zh-oasis:client:syncTurfBlips', -1, TurfSectors)
            
            -- Notify all members
            for _, mCid in ipairs(group.members) do
                local mPlayer = qbx:GetPlayerByCitizenId(mCid)
                if mPlayer then
                    local mSrc = mPlayer.PlayerData.source
                    pcall(function()
                        exports['zh-oasis-hub']:AddXP(mSrc, 500, "Operation Phase Advanced")
                    end)
                    TriggerClientEvent('ox_lib:notify', mSrc, { 
                        title = 'Plan Update', 
                        description = 'Operation manifest advanced to Phase 0' .. group.currentStep, 
                        type = 'inform' 
                    })
                end
            end
        end
    end
end)

-- Fetch Nexus Telemetry
lib.callback.register('zh-nexus:server:getTelemetry', function(source)
    local player = qbx:GetPlayer(source)
    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    
    if SyndicateGroups[groupName] then
        return SyndicateGroups[groupName]
    else
        return { members = {}, revenue = 0, currentStep = 1 }
    end
end)

-- Turf Conquest Net Events
RegisterNetEvent('zh-oasis:server:requestTurfSync', function()
    local src = source
    TriggerClientEvent('zh-oasis:client:syncTurfBlips', src, TurfSectors)
end)

RegisterNetEvent('zh-oasis:server:claimTurf', function(sectorKey)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    if groupName == "UNALIGNED" then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'ACCESS_DENIED', description = 'You must align with a Syndicate Cell first!', type = 'error' })
    end

    if not TurfSectors[sectorKey] then return end

    local sector = TurfSectors[sectorKey]
    local oldOwner = sector.currentOwner

    if oldOwner == groupName then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'SECURED', description = 'Your cell already controls this sector.', type = 'inform' })
    end

    -- Capture Sector
    sector.currentOwner = groupName
    
    -- Reward XP and Rep
    pcall(function()
        exports['zh-oasis-hub']:AddXP(src, 750, "Sector Claimed: " .. sector.label)
    end)

    -- Notify city
    local claimMsg = string.format("^3[TURF CONQUEST]^7 Cell ^2%s^7 has claimed the ^3%s^7 sector from ^1%s^7!", groupName, sector.label, oldOwner)
    TriggerClientEvent('chat:addMessage', -1, { args = { claimMsg } })

    -- Sync Blips to all active clients
    TriggerClientEvent('zh-oasis:client:syncTurfBlips', -1, TurfSectors)
end)

exports('GetClaimedSectorBonus', function(playerCoords, playerGroup)
    if not playerGroup or playerGroup == "UNALIGNED" then return 1.0 end
    
    local closestDist = 50.0 -- 50m check range
    for key, sector in pairs(TurfSectors) do
        local dist = #(playerCoords - sector.coords)
        if dist < closestDist then
            if sector.currentOwner == playerGroup then
                return 1.20 -- +20% Bonus!
            end
        end
    end
    return 1.0
end)
