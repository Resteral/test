local qbx = exports.qbx_core

-- Initiation Quest: The First Contact
RegisterNetEvent('zh-oasis:server:startInitiation', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    -- Check if already completed
    if player.PlayerData.metadata['zh_quest_initiation'] then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'Already Initiated', description = 'You have already established a data link with THE_GHOST.', type = 'error' })
    end

    -- Update Metadata: Quest Complete
    player.Functions.SetMetaData('zh_quest_initiation', true)
    
    -- Reward: Handheld Software Unlock (Logistics App)
    local installedApps = player.PlayerData.metadata['zh_installed_apps'] or {'phone', 'messages', 'banking', 'settings', 'appstore'}
    table.insert(installedApps, 'logistics')
    player.Functions.SetMetaData('zh_installed_apps', installedApps)

    -- Reward: Initial Crypto Manifest
    local currentRC = player.PlayerData.metadata['zh_crypto_balance'] or 0
    player.Functions.SetMetaData('zh_crypto_balance', currentRC + 500)

    -- Send Clandestine Signal
    SetTimeout(5000, function()
        TriggerClientEvent('zh-phone:client:birdyNotification', src, 'THE_GHOST', 'INITIATION_COMPLETE: I have manifest the Logistics software on your device. Use it wisely.')
        TriggerEvent('zh-oasis:server:syncAll', src)
    end)
end)

-- Mission Handlers
RegisterNetEvent('zh-oasis:server:startMission', function(id)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    player.Functions.SetMetaData('zh_active_mission', { id = id, progress = 0 })
    TriggerClientEvent('zh-phone:client:birdyNotification', src, 'THE_FIXER', 'CONTRACT_UPLOADED: ' .. id:upper() .. ' manifest initialized.')
    TriggerClientEvent('zh-oasis:client:missionStarted', src, id)
end)

RegisterNetEvent('zh-oasis:server:completeMission', function(id)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local active = player.PlayerData.metadata['zh_active_mission']
    if not active or active.id ~= id then return end

    local rewards = {
        ['sabotage'] = { xp = 500, rc = 1500 },
        ['logistics'] = { xp = 1000, rc = 3000 },
        ['breach'] = { xp = 750, rc = 2000 },
        ['ghost_rig'] = { xp = 2000, item = 'chameleon_suit', count = 1 },
        ['titanium_vault'] = { xp = 1500, item = 'titanium_crowbar', count = 1 },
        ['retrieval'] = { xp = 400, rc = 1200 },
        ['courier'] = { xp = 300, rc = 800 },
        ['surveillance'] = { xp = 500, rc = 1500 },
        ['sell_ransom'] = { xp = 1200, rc = 4500 }
    }

    local reward = rewards[id]
    if reward then
        -- Add XP
        exports['zh-oasis-hub']:AddXP(src, reward.xp, 'Elite Tactical Operations')

        -- Add RC if present
        if reward.rc then
            local currentRC = player.PlayerData.metadata['zh_crypto_balance'] or 0
            player.Functions.SetMetaData('zh_crypto_balance', currentRC + reward.rc)
        end

        -- Add Item if present
        if reward.item then
            exports.ox_inventory:AddItem(src, reward.item, reward.count or 1)
        end

        -- Faction standing: Blackmarket Rep
        local currentBMRep = player.PlayerData.metadata['zh_rep_blackmarket'] or 0
        player.Functions.SetMetaData('zh_rep_blackmarket', currentBMRep + (reward.xp or 200))

        -- Track missions completed (Missions won)
        local cid = player.PlayerData.citizenid
        local currentMissions = player.PlayerData.metadata['zh_missions_completed'] or 0
        player.Functions.SetMetaData('zh_missions_completed', currentMissions + 1)

        -- DB Save
        pcall(function()
            MySQL.query.await("INSERT INTO zh_operative_stats (citizenid, missions_completed) VALUES (?, 1) ON DUPLICATE KEY UPDATE missions_completed = missions_completed + 1", { cid })
        end)

        -- Award Group/Squad Points
        local groupName = player.PlayerData.metadata['zh_group_name']
        local groupPoints = reward.xp or 0
        
        -- Intercept with active tactical squad
        if exports['zh-squads'] then
            local squadId = exports['zh-squads']:GetPlayerSquad(src)
            if squadId then
                groupName = squadId
                pcall(function()
                    exports['zh-squads']:AddGroupPoints(src, squadId, groupPoints)
                    
                    -- Broadcast quest completion to squad
                    local playerName = player.PlayerData.charinfo.firstname .. " " .. player.PlayerData.charinfo.lastname
                    TriggerEvent('zh-squads:server:broadcastToSquad', src, 'CONTRACT_UPDATE', string.format('MISSION_COMPLETE: %s completed the "%s" contract! Cell earned +%d RP.', playerName, id:upper(), groupPoints))
                end)
            end
        end

        if groupName then
            -- Increment group rep in metadata
            local currentGroupRep = player.PlayerData.metadata['zh_group_rep'] or 0
            player.Functions.SetMetaData('zh_group_rep', currentGroupRep + groupPoints)
            player.Functions.SetMetaData('zh_group_name', groupName)

            TriggerClientEvent('ox_lib:notify', src, {
                title = 'GROUP_CONTRIBUTION',
                description = '+' .. groupPoints .. ' rep awarded to ' .. groupName,
                type = 'success'
            })
        end

        -- Clear Active Mission
        player.Functions.SetMetaData('zh_active_mission', nil)

        -- Clear radar blips on client
        TriggerClientEvent('zh-oasis:client:missionCompleted', src)

        TriggerClientEvent('zh-phone:client:birdyNotification', src, 'THE_FIXER', 'CONTRACT_SECURED: ' .. id:upper() .. ' complete. Rare assets manifest in your inventory.')
        TriggerEvent('zh-oasis:server:syncAll', src)
    end
end)

-- Clandestine Drug Sales Event
RegisterNetEvent('zh-oasis:server:sellDrugToNPC', function(drug)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    -- Verify the player actually has the drug
    local count = exports.ox_inventory:Search(src, 'count', drug)
    if not count or count <= 0 then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'Transaction Aborted', description = 'You do not have the requested drug in your manifest.', type = 'error' })
    end

    -- Remove the item
    exports.ox_inventory:RemoveItem(src, drug, 1)

    -- Define pricing and payouts (Ransom is high-tier, Meth/Coke/Weed are standard)
    local payout = 0
    local isRansom = (drug == 'ransom_drug')
    
    if isRansom then
        payout = math.random(2500, 4500) -- High stakes payout in RC
    elseif drug == 'meth_baggy' then
        payout = math.random(600, 1000)
    elseif drug == 'coke_baggy' then
        payout = math.random(500, 800)
    else
        payout = math.random(300, 500) -- Weed, etc.
    end

    -- Threat Level Sales Payout Multiplier (Notoriety pricing up to 2.0x!)
    local threatMultiplier = exports['zh-oasis-core']:GetThreatSalesMultiplier(src)
    if threatMultiplier > 1.0 then
        payout = math.floor(payout * threatMultiplier)
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'NOTORIETY BONUS',
            description = 'Your syndicate wanted status increased transaction reward by +' .. math.floor((threatMultiplier - 1.0) * 100) .. '%!',
            type = 'warning'
        })
    end

    -- Payout clean/black money or Crypto
    if isRansom then
        local currentRC = player.PlayerData.metadata['zh_crypto_balance'] or 0
        player.Functions.SetMetaData('zh_crypto_balance', currentRC + payout)
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Ransom Transaction Secured',
            description = 'Secured +' .. payout .. ' Syndicate RC points.',
            type = 'success'
        })
    else
        player.Functions.AddMoney('cash', payout, "Clandestine Drug Sale")
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Transaction Secured',
            description = 'Sold drug dosage for $' .. payout .. ' cash.',
            type = 'success'
        })
    end

    -- Increase player threat level on clandestine transaction
    local threatGain = 8.0
    if isRansom then
        threatGain = 18.0
    end
    exports['zh-oasis-core']:IncreasePlayerThreat(src, threatGain)

    -- Reward XP
    local xpReward = isRansom and 500 or 150
    exports['zh-oasis-hub']:AddXP(src, xpReward, 'Clandestine Sales Operations')

    TriggerEvent('zh-oasis:server:syncAll', src)
end)

-- Clandestine Ransom Delivery Quest Completion
RegisterNetEvent('zh-oasis:server:completeRansomQuest', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local count = exports.ox_inventory:Search(src, 'count', 'ransom_drug')
    if not count or count <= 0 then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'Exchange Failed', description = 'You do not have the Ransom package to complete the drop.', type = 'error' })
    end

    exports.ox_inventory:RemoveItem(src, 'ransom_drug', 1)
    TriggerEvent('zh-oasis:server:completeMission', 'sell_ransom')
end)

-- Pickpocket Citizen Server Event
RegisterNetEvent('zh-oasis:server:pickpocketCitizen', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    -- 20% failure chance
    if math.random(1, 100) <= 20 then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Pickpocket Failed', description = 'The citizen noticed you and screamed!', type = 'error' })
        TriggerClientEvent('zh-oasis:client:pickpocketAlert', src)
        exports['zh-oasis-core']:IncreasePlayerThreat(src, 15.0)
        return
    end

    -- Pickpocket rewards!
    local roll = math.random(1, 100)
    if roll <= 45 then
        -- Clean cash payout
        local cashAmt = math.random(100, 350)
        player.Functions.AddMoney('cash', cashAmt, "Pickpocket citizen")
        TriggerClientEvent('ox_lib:notify', src, { title = 'Pickpocket Successful', description = 'Snatched $' .. cashAmt .. ' cash.', type = 'success' })
    elseif roll <= 75 then
        -- RC Payout (Crypto points)
        local rcAmt = math.random(50, 150)
        local currentRC = player.PlayerData.metadata['zh_crypto_balance'] or 0
        player.Functions.SetMetaData('zh_crypto_balance', currentRC + rcAmt)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Pickpocket Successful', description = 'Snatched a hardware wallet containing ' .. rcAmt .. ' RC.', type = 'success' })
    else
        -- High-tier crafting/industrial item!
        local items = {
            'scrap_metal', 'steel_refined', 'aluminum_powder', 'ceramic_powder',
            'titanium_ore', 'obsidian_fragment', 'butane_canister', 'electronic_parts'
        }
        local item = items[math.random(1, #items)]
        local added, err = exports.ox_inventory:AddItem(src, item, 1)
        if added then
            TriggerClientEvent('ox_lib:notify', src, { title = 'Pickpocket Successful', description = 'Snatched 1x ' .. item:upper() .. ' from their bag.', type = 'success' })
        else
            TriggerClientEvent('ox_lib:notify', src, { title = 'Pickpocket Successful', description = 'Their pockets were full but yours are too!', type = 'inform' })
        end
    end

    -- Small progression XP
    if exports['zh-oasis-hub'] then
        exports['zh-oasis-hub']:AddXP(src, 50, 'Clandestine Pickpocketing')
    end

    TriggerEvent('zh-oasis:server:syncAll', src)
end)
