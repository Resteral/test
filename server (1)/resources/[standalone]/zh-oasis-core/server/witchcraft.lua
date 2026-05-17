local qbx = exports.qbx_core

-- Tier Initialization
RegisterServerEvent('zh-oasis:server:startWitchcraftTier', function(tier)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    -- Set active witchcraft quest
    player.Functions.SetMetaData('zh_witchcraft_tier', tier)
    player.Functions.SetMetaData('zh_witchcraft_progress', 0)
    
    local objectives = {
        [1] = "Exhume 3 graves to collect Ectoplasmic Residue.",
        [2] = "Extract a Neural Crystal from a geological deposit."
    }
    
    TriggerClientEvent('zh-phone:client:birdyNotification', src, 'THE_ALTAR', 'PATH_ACCEPTED: Objective manifest loaded. ' .. objectives[tier])
end)

-- Refining Rare Materials into Witchcraft XP
RegisterServerEvent('zh-oasis:server:refineArcane', function(item)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local count = exports.ox_inventory:Search(src, 'count', item)
    local required = item == 'neural_crystal' and 1 or 2
    local xpReward = item == 'neural_crystal' and 2000 or 1000

    if count >= required then
        exports.ox_inventory:RemoveItem(src, item, required)
        
        -- Add XP to Tactical (Witchcraft) Level
        exports['zh-oasis-hub']:AddXP(src, xpReward, 'Witchcraft & Arcane Alchemy')
        
        -- Gain Black Market Reputation
        local repGain = item == 'neural_crystal' and 20 or 10
        local bmRep = player.PlayerData.metadata['zh_rep_blackmarket'] or 0
        player.Functions.SetMetaData('zh_rep_blackmarket', math.min(bmRep + repGain, 1000))

        -- Arcane Haste Perk check
        local hasHaste = player.PlayerData.metadata['zh_unlocked_skills'] and player.PlayerData.metadata['zh_unlocked_skills']['arcane_haste']
        if hasHaste then
            TriggerClientEvent('zh-oasis:client:triggerArcaneHaste', src)
        end

        TriggerClientEvent('ox_lib:notify', src, { title = 'Alchemical Refined', description = 'Essence extracted from ' .. item .. '. Power manifest growing.', type = 'success' })
        
        -- Visual/Sound cue
        TriggerClientEvent('zh-oasis:client:playArcaneEffect', src)
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Insufficient Essence', description = 'Thy manifest lacks the required ' .. item .. '.', type = 'error' })
    end
end)

-- Completion Hook (linked to other systems)
RegisterServerEvent('zh-oasis:server:advanceWitchcraft', function(src)
    local player = qbx:GetPlayer(src)
    if not player then return end

    local tier = player.PlayerData.metadata['zh_witchcraft_tier']
    if not tier then return end

    -- Increment progress
    local progress = (player.PlayerData.metadata['zh_witchcraft_progress'] or 0) + 1
    
    local requirements = { [1] = 3, [2] = 1 }
    
    if progress >= requirements[tier] then
        -- Tier Complete
        exports['zh-oasis-hub']:AddXP(src, tier * 1500, 'Witchcraft Induction')
        player.Functions.SetMetaData('zh_witchcraft_tier', nil)
        player.Functions.SetMetaData('zh_witchcraft_progress', 0)
        
        -- Large Black Market Reputation Gain
        local bmRep = player.PlayerData.metadata['zh_rep_blackmarket'] or 0
        player.Functions.SetMetaData('zh_rep_blackmarket', math.min(bmRep + tier * 50, 1000))

        TriggerClientEvent('zh-phone:client:birdyNotification', src, 'THE_ALTAR', 'TIER_COMPLETE: Thy power manifest has grown. Seek the Altar once thy level is sufficient for the next path.')
    else
        player.Functions.SetMetaData('zh_witchcraft_progress', progress)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Resonance Increasing', description = 'Objective progress: ' .. progress .. '/' .. requirements[tier], type = 'inform' })
    end
end)

RegisterServerEvent('zh-oasis:server:transmuteBones', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local hasTransmute = player.PlayerData.metadata['zh_unlocked_skills'] and player.PlayerData.metadata['zh_unlocked_skills']['altar_transmute']
    if not hasTransmute then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'ALCHEMICAL_REJECTION', description = 'Thy neural architecture lacks the Altar Transmutation node.', type = 'error' })
    end

    local boneCount = exports.ox_inventory:Search(src, 'count', 'old_bone') or 0
    if boneCount < 10 then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'Insufficient Components', description = 'You need at least 10x Old Bones to transmute.', type = 'error' })
    end

    if exports.ox_inventory:RemoveItem(src, 'old_bone', 10) then
        exports.ox_inventory:AddItem(src, 'neural_crystal', 1)
        
        -- Gain Black Market Reputation for transmuting
        local bmRep = player.PlayerData.metadata['zh_rep_blackmarket'] or 0
        player.Functions.SetMetaData('zh_rep_blackmarket', math.min(bmRep + 15, 1000))

        TriggerClientEvent('ox_lib:notify', src, { title = 'Transmutation Complete', description = 'Transmuted 10x Old Bones into 1x Neural Crystal!', type = 'success' })
        TriggerClientEvent('zh-oasis:client:playArcaneEffect', src)
    end
end)
