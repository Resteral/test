-- ============================================================================
-- ZH-DRUGLAB: Server Robbery System
-- Handles robbery validation, cooldowns, police alerts, and loot distribution
-- ============================================================================

local QBX = exports['qbx_core']
local robberyCooldowns = {} -- labId -> timestamp

-- ============================================================================
-- ROBBERY COOLDOWN CHECK
-- ============================================================================

RegisterNetEvent('zh-druglab:server:checkRobberyCooldown', function(labId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local citizenId = player.PlayerData.citizenid

    -- Check if player owns this lab (can't rob your own lab)
    local labOwner = exports['zh-druglab']:GetLabOwner(labId)
    if labOwner and labOwner == citizenId then
        TriggerClientEvent('zh-druglab:client:robberyDenied', src, 'You can\'t rob your own lab!')
        return
    end

    -- Check minimum players online
    if Config.Robbery.minPlayersOnline > 0 then
        local playerCount = #GetPlayers()
        if playerCount < Config.Robbery.minPlayersOnline then
            TriggerClientEvent('zh-druglab:client:robberyDenied', src,
                string.format('Not enough players online (need %d)', Config.Robbery.minPlayersOnline))
            return
        end
    end

    -- Check cooldown
    local now = os.time()
    local lastRobbery = robberyCooldowns[labId] or 0
    local remaining = Config.Robbery.cooldown - (now - lastRobbery)

    if remaining > 0 then
        local minutes = math.ceil(remaining / 60)
        TriggerClientEvent('zh-druglab:client:robberyDenied', src,
            string.format('This lab was recently robbed. Try again in %d minutes.', minutes))
        return
    end

    -- Check if player has required item
    if Config.Robbery.requiredItem then
        local hasItem = exports.ox_inventory:Search('count', Config.Robbery.requiredItem)
        if (hasItem or 0) < 1 then
            TriggerClientEvent('zh-druglab:client:robberyDenied', src,
                'You need a ' .. Config.Robbery.requiredItem)
            return
        end
    end

    -- Approved! Notify owner if online
    if labOwner then
        local ownerPlayer = exports.qbx_core:GetPlayerByCitizenId(labOwner)
        if ownerPlayer then
            TriggerClientEvent('zh-druglab:client:labRobbed', ownerPlayer.PlayerData.source, labId)
        end
    end

    TriggerClientEvent('zh-druglab:client:robberyApproved', src, labId)

    LogAction(labId, 'robbery_started', citizenId, 'Robbery initiated')
    print(string.format('[ZH-DrugLab] %s started robbing lab %s', citizenId, labId))
end)

-- ============================================================================
-- CONSUME LOCKPICK ON FAILURE
-- ============================================================================

RegisterNetEvent('zh-druglab:server:consumeLockpick', function()
    local src = source
    if Config.Robbery.requiredItem then
        exports.ox_inventory:RemoveItem(src, Config.Robbery.requiredItem, 1)
    end
end)

-- ============================================================================
-- POLICE ALERT
-- ============================================================================

RegisterNetEvent('zh-druglab:server:alertPolice', function(labId, urgent)
    local src = source

    -- Random chance to alert police
    local roll = math.random(1, 100)
    if roll > Config.Robbery.policeAlertChance and not urgent then
        return -- Lucky, no alert
    end

    -- Find lab coords
    local labCoords = nil
    local labLabel = 'Unknown Location'
    for _, lab in pairs(Config.LabLocations) do
        if lab.id == labId then
            labCoords = lab.coords
            labLabel = lab.label
            break
        end
    end

    if not labCoords then return end

    -- Alert all police players
    local players = exports.qbx_core:GetQBPlayers()
    for _, qbPlayer in pairs(players) do
        if qbPlayer and qbPlayer.PlayerData.job.name == 'police' and qbPlayer.PlayerData.job.onduty then
            local policeSrc = qbPlayer.PlayerData.source

            -- Send police alert
            TriggerClientEvent('ox_lib:notify', policeSrc, {
                title = urgent and '🚨 URGENT ALERT' or '📡 Dispatch Alert',
                description = string.format('[%s] %s near %s',
                    Config.Robbery.policeAlertCode,
                    Config.Robbery.policeAlertMessage,
                    labLabel),
                type = 'error',
                duration = 10000,
            })

            -- Set blip for police
            TriggerClientEvent('zh-druglab:client:policeBlip', policeSrc, labCoords, urgent)
        end
    end

    LogAction(labId, 'police_alert', nil,
        string.format('Police alerted (urgent: %s)', tostring(urgent or false)))
end)



-- ============================================================================
-- COMPLETE ROBBERY - DISTRIBUTE LOOT
-- ============================================================================

RegisterNetEvent('zh-druglab:server:completeRobbery', function(labId, grabCount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local citizenId = player.PlayerData.citizenid
    local state = exports['zh-druglab']:GetLabState(labId)
    if not state then return end

    -- Set cooldown
    robberyCooldowns[labId] = os.time()

    -- Build loot table from lab contents
    local loot = {}

    -- Steal plants (destroy them, give raw materials)
    local plantsToSteal = math.min(grabCount, #state.plants)
    local stolenPlants = 0

    if plantsToSteal > 0 then
        for i = 1, plantsToSteal do
            local plant = state.plants[1] -- Always take from front
            if plant then
                local drugConfig = Config.DrugTypes[plant.drugType]
                if drugConfig and drugConfig.harvestItem then
                    local amount = 1
                    if plant.currentStage >= drugConfig.growthStages then
                        amount = math.random(drugConfig.harvestAmount.min, drugConfig.harvestAmount.max)
                    end

                    -- Add to inventory
                    local success = exports.ox_inventory:AddItem(src, drugConfig.harvestItem, amount)
                    if success then
                        loot[#loot + 1] = {
                            item = drugConfig.harvestItem,
                            amount = amount,
                            label = drugConfig.label .. ' (raw)',
                        }
                    end
                end

                -- Remove the plant
                table.remove(state.plants, 1)
                stolenPlants = stolenPlants + 1
            end
        end
    end

    -- Also steal from the lab storage stash
    local remainingGrabs = grabCount - stolenPlants
    if remainingGrabs > 0 then
        local stashId = 'zh_druglab_' .. labId
        local stashItems = exports.ox_inventory:GetInventoryItems(stashId)

        if stashItems then
            local grabbedFromStash = 0
            for _, stashItem in pairs(stashItems) do
                if grabbedFromStash >= remainingGrabs then break end

                local stealAmount = math.min(stashItem.count, math.random(1, 3))
                local moved = exports.ox_inventory:RemoveItem(stashId, stashItem.name, stealAmount)

                if moved then
                    exports.ox_inventory:AddItem(src, stashItem.name, stealAmount)
                    loot[#loot + 1] = {
                        item = stashItem.name,
                        amount = stealAmount,
                        label = stashItem.label or stashItem.name,
                    }
                    grabbedFromStash = grabbedFromStash + 1
                end
            end
        end
    end

    -- Update lab state
    state.totalRobberies = (state.totalRobberies or 0) + 1
    state.lastRobbery = os.time()
    SaveLabState(labId)

    -- Log and notify
    LogAction(labId, 'robbery_complete', citizenId,
        string.format('Stole %d items (%d plants, rest from stash)', #loot, stolenPlants))

    TriggerClientEvent('zh-druglab:client:robberyComplete', src, loot)

    -- Notify owner again with damage report
    local labOwner = exports['zh-druglab']:GetLabOwner(labId)
    if labOwner then
        local ownerPlayer = exports.qbx_core:GetPlayerByCitizenId(labOwner)
        if ownerPlayer then
            TriggerClientEvent('ox_lib:notify', ownerPlayer.PlayerData.source, {
                title = '⚠️ Lab Robbed!',
                description = string.format('Someone robbed your lab! %d plants stolen, %d items taken.',
                    stolenPlants, #loot - stolenPlants),
                type = 'error',
                duration = 15000,
            })
        end
    end

    print(string.format('[ZH-DrugLab] %s completed robbery of lab %s - stole %d items',
        citizenId, labId, #loot))
end)
