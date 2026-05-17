-- ══════════════════════════════════════════════════════════════
-- ZH-OASIS: Operative Skill Trees & Reputations (Server)
-- Manages metadata persistence, validations, and unlocks.
-- ══════════════════════════════════════════════════════════════

local qbx = exports.qbx_core

-- Fetch Reputation & Skills
lib.callback.register('zh-oasis:server:getProgressionData', function(source)
    local player = qbx:GetPlayer(source)
    if not player then return nil end

    return {
        drugDealerRep = player.PlayerData.metadata['zh_rep_drugdealer'] or player.PlayerData.metadata['zh_drug_rep'] or 0,
        blackMarketRep = player.PlayerData.metadata['zh_rep_blackmarket'] or 0,
        skills = player.PlayerData.metadata['zh_unlocked_skills'] or {}
    }
end)

-- Node Unlocking Request
RegisterServerEvent('zh-oasis:server:unlockSkill', function(faction, skillId, cost)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local repKey = faction == 'drugdealer' and 'zh_rep_drugdealer' or 'zh_rep_blackmarket'
    local rep = player.PlayerData.metadata[repKey] or 0
    
    -- Fallback compatibility for old drug rep
    if faction == 'drugdealer' and rep == 0 then
        rep = player.PlayerData.metadata['zh_drug_rep'] or 0
    end

    if rep < cost then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'INSUFFICIENT_STANDING', description = 'You lack the reputation score required for this node.', type = 'error' })
    end

    local unlocked = player.PlayerData.metadata['zh_unlocked_skills'] or {}
    if unlocked[skillId] then return end

    -- Deduct Rep & Unlock node
    unlocked[skillId] = true
    player.Functions.SetMetaData(repKey, rep - cost)
    
    if faction == 'drugdealer' then
        player.Functions.SetMetaData('zh_drug_rep', rep - cost)
    end
    
    player.Functions.SetMetaData('zh_unlocked_skills', unlocked)

    TriggerClientEvent('ox_lib:notify', src, { title = 'NODE_ACTIVATED', description = 'Neural connection established. Perk armed.', type = 'success' })
    TriggerClientEvent('zh-oasis:client:playSkillUnlockEffect', src)
    
    -- Sync Player Metadata
    TriggerEvent('zh-oasis:server:syncAll', src)
end)

-- ══════════════════════════════════════════════════════════════
-- ATHLETICS LOCOMOTIVE LEVEL SYSTEM
-- ══════════════════════════════════════════════════════════════

local function GetAthleticsLevelFromXP(xp)
    if xp >= 10000 then return 5
    elseif xp >= 6000 then return 4
    elseif xp >= 3000 then return 3
    elseif xp >= 1000 then return 2
    else return 1 end
end

RegisterServerEvent('zh-oasis:server:requestAthleticsLevel', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local xp = player.PlayerData.metadata['zh_athletics_xp'] or 0
    local level = GetAthleticsLevelFromXP(xp)
    TriggerClientEvent('zh-oasis:client:updateAthleticsSpeed', src, level)
end)

RegisterServerEvent('zh-oasis:server:addAthleticsXP', function(xp)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local currentXP = player.PlayerData.metadata['zh_athletics_xp'] or 0
    local newXP = currentXP + xp
    player.Functions.SetMetaData('zh_athletics_xp', newXP)

    local oldLevel = GetAthleticsLevelFromXP(currentXP)
    local newLevel = GetAthleticsLevelFromXP(newXP)

    if newLevel > oldLevel then
        local mults = { [1] = 0, [2] = 5, [3] = 10, [4] = 15, [5] = 20 }
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'ATHLETICS LEVEL UP',
            description = string.format('Locomotive capacity enhanced to Level %d! Base running velocity: +%d%%', newLevel, mults[newLevel]),
            type = 'success'
        })
        TriggerClientEvent('zh-oasis:client:updateAthleticsSpeed', src, newLevel)
    else
        -- Quietly update active speed tier
        TriggerClientEvent('zh-oasis:client:updateAthleticsSpeed', src, newLevel)
    end
end)
