-- ============================================================================
-- ZH-DRUGLAB: Client Growing System (Free Placement)
-- Use a seed item anywhere → plant grows at your feet
-- ============================================================================

-- ============================================================================
-- PLANT SEED (triggered via usable item from server)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:useSeed', function(drugType)
    local drugConfig = Config.DrugTypes[drugType]
    if not drugConfig then
        Notify('Invalid seed type', 'error')
        return
    end

    -- Check if player is in a valid location (not in vehicle, not swimming, etc.)
    local ped = cache.ped
    if IsPedInAnyVehicle(ped, false) then
        Notify('You can\'t plant seeds in a vehicle!', 'error')
        return
    end

    if IsPedSwimming(ped) then
        Notify('You can\'t plant seeds in water!', 'error')
        return
    end

    -- Planting animation + progress bar
    local success = DoProgressBar('Planting ' .. drugConfig.label .. ' seed...', Config.Anims.planting.duration, Config.Anims.planting)
    if not success then
        Notify('Planting cancelled', 'error')
        return
    end

    -- Growing minigame: planting
    if Config.GrowMinigame and Config.GrowMinigame.enabled then
        local gameResult = StartGrowMinigame('planting')
        if not gameResult then
            Notify('Failed to plant properly — seed wasted!', 'error')
            return
        end
    end

    PlayConfigSound(Config.Sounds.plantSeed)

    -- Get position at player's feet with small random offset
    local coords = GetEntityCoords(ped)
    local offset = vector3(
        math.random(-15, 15) / 10.0,
        math.random(-15, 15) / 10.0,
        0.0
    )
    local plantPos = vector3(coords.x + offset.x, coords.y + offset.y, coords.z)

    -- Send to server
    TriggerServerEvent('zh-druglab:server:plantSeed', drugType, plantPos)
end)

-- ============================================================================
-- WATER PLANT
-- ============================================================================

RegisterNetEvent('zh-druglab:client:waterPlant', function(plantId)
    -- Check for water
    local hasWater = exports.ox_inventory:Search('count', 'water_bottle')
    if not hasWater or hasWater < 1 then
        Notify('You need a water bottle', 'error')
        return
    end

    -- Watering animation
    local success = DoProgressBar('Watering plant...', Config.Anims.watering.duration, Config.Anims.watering)
    if not success then
        Notify('Watering cancelled', 'error')
        return
    end

    -- Growing minigame: watering
    if Config.GrowMinigame and Config.GrowMinigame.enabled then
        local gameResult = StartGrowMinigame('watering')
        if not gameResult then
            Notify('You spilled the water! Try again.', 'error')
            return
        end
    end

    PlayConfigSound(Config.Sounds.waterPlant)
    TriggerServerEvent('zh-druglab:server:waterPlant', plantId)
end)

-- ============================================================================
-- FERTILIZE PLANT
-- ============================================================================

RegisterNetEvent('zh-druglab:client:fertilizePlant', function(plantId)
    local hasFertilizer = exports.ox_inventory:Search('count', 'fertilizer')
    if not hasFertilizer or hasFertilizer < 1 then
        Notify('You need fertilizer', 'error')
        return
    end

    local success = DoProgressBar('Applying fertilizer...', 5000, Config.Anims.planting)
    if not success then
        Notify('Fertilizing cancelled', 'error')
        return
    end

    TriggerServerEvent('zh-druglab:server:fertilizePlant', plantId)
end)

-- ============================================================================
-- HARVEST PLANT
-- ============================================================================

RegisterNetEvent('zh-druglab:client:harvestPlant', function(plantId)
    local success = DoProgressBar('Harvesting plant...', Config.Anims.harvesting.duration, Config.Anims.harvesting)
    if not success then
        Notify('Harvesting cancelled', 'error')
        return
    end

    -- Growing minigame: harvesting (quality depends on it)
    if Config.GrowMinigame and Config.GrowMinigame.enabled then
        local gameResult = StartGrowMinigame('harvesting')
        if not gameResult then
            Notify('You damaged some of the crop during harvest!', 'error')
            -- Still harvest but with reduced quality
            TriggerServerEvent('zh-druglab:server:harvestPlant', plantId, true) -- true = damaged harvest
            return
        end
    end

    PlayConfigSound(Config.Sounds.harvest)
    TriggerServerEvent('zh-druglab:server:harvestPlant', plantId)
end)

-- ============================================================================
-- CHECK PLANT
-- ============================================================================

RegisterNetEvent('zh-druglab:client:checkPlant', function(plantId)
    local success = DoProgressBar('Inspecting plant...', 3000, Config.Anims.searching)
    if not success then return end

    TriggerServerEvent('zh-druglab:server:checkPlant', plantId)
end)

-- Receive plant info from server
RegisterNetEvent('zh-druglab:client:showPlantInfo', function(plant)
    if not plant then
        Notify('Could not inspect this plant', 'error')
        return
    end

    local drugConfig = Config.DrugTypes[plant.drugType]
    if not drugConfig then return end

    local stagePercent = math.floor((plant.currentStage / drugConfig.growthStages) * 100)
    local qualityLabel = 'Unknown'

    for _, q in pairs(Config.Quality.qualityMultipliers) do
        if plant.quality >= q.min and plant.quality <= q.max then
            qualityLabel = q.label
            break
        end
    end

    local waterStatus = plant.needsWater and '🏜️ NEEDS WATER!' or '💧 Hydrated'
    local readyStatus = plant.currentStage >= drugConfig.growthStages and ' ✅ READY!' or ''

    lib.registerContext({
        id = 'zh_plant_info',
        title = '🔍 ' .. drugConfig.label .. ' Plant',
        options = {
            {
                title = 'Growth: ' .. stagePercent .. '%' .. readyStatus,
                description = string.format('Stage %d / %d', plant.currentStage, drugConfig.growthStages),
                icon = 'seedling',
                progress = stagePercent,
                colorScheme = 'green',
            },
            {
                title = 'Quality: ' .. qualityLabel .. ' (' .. plant.quality .. '/100)',
                icon = 'star',
                progress = plant.quality,
                colorScheme = plant.quality >= 75 and 'green' or plant.quality >= 50 and 'yellow' or 'red',
            },
            {
                title = waterStatus,
                icon = plant.needsWater and 'exclamation-triangle' or 'tint',
            },
            {
                title = plant.fertilized and '✅ Fertilized' or '❌ Not Fertilized',
                icon = 'flask',
            },
        },
    })
    lib.showContext('zh_plant_info')
end)

-- ============================================================================
-- DESTROY PLANT (owner only)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:destroyPlant', function(plantId)
    local confirm = lib.alertDialog({
        header = '🗑️ Destroy Plant',
        content = 'Are you sure? This will permanently remove this plant.',
        centered = true,
        cancel = true,
    })

    if confirm ~= 'confirm' then return end

    local success = DoProgressBar('Destroying plant...', 3000, Config.Anims.harvesting)
    if not success then return end

    TriggerServerEvent('zh-druglab:server:destroyPlant', plantId)
end)

-- ============================================================================
-- STEAL PLANT (robbery - non-owner)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:stealPlant', function(plantId)
    -- Quick skillcheck to grab it
    Notify('Ripping the plant out...', 'inform')
    Wait(500)

    local rip = lib.skillCheck({'easy', 'medium'}, {'w', 'a', 's', 'd'})
    if not rip then
        Notify('You damaged the plant trying to steal it!', 'error')
        PlayConfigSound(Config.Sounds.minigameFail)
        TriggerServerEvent('zh-druglab:server:stealPlant', plantId, true) -- damaged
        return
    end

    local success = DoProgressBar('Stealing plant...', Config.Anims.robbing.duration, Config.Anims.robbing)
    if not success then
        Notify('Theft interrupted!', 'error')
        return
    end

    PlayConfigSound(Config.Sounds.robberySuccess)
    TriggerServerEvent('zh-druglab:server:stealPlant', plantId, false) -- clean steal
end)

-- ============================================================================
-- SERVER FEEDBACK EVENTS
-- ============================================================================

RegisterNetEvent('zh-druglab:client:plantSuccess', function(drugType)
    local drugConfig = Config.DrugTypes[drugType]
    Notify('🌱 ' .. drugConfig.label .. ' planted! Remember to water it.', 'success')
end)

RegisterNetEvent('zh-druglab:client:waterSuccess', function()
    Notify('💧 Plant watered! Quality maintained.', 'success')
end)

RegisterNetEvent('zh-druglab:client:fertilizeSuccess', function()
    Notify('🧪 Fertilizer applied! Quality boosted.', 'success')
end)

RegisterNetEvent('zh-druglab:client:harvestSuccess', function(drugType, amount, quality)
    local drugConfig = Config.DrugTypes[drugType]
    local qualityLabel = 'Unknown'
    for _, q in pairs(Config.Quality.qualityMultipliers) do
        if quality >= q.min and quality <= q.max then
            qualityLabel = q.label
            break
        end
    end
    Notify(string.format('✂️ Harvested %dx %s (%s quality)!', amount, drugConfig.harvestItem, qualityLabel), 'success')

    SendNUIMessage({
        action = 'harvestEffect',
        drugType = drugType,
        amount = amount,
        quality = quality,
    })
end)

RegisterNetEvent('zh-druglab:client:plantDestroyed', function()
    Notify('🗑️ Plant destroyed.', 'inform')
end)

RegisterNetEvent('zh-druglab:client:stealSuccess', function(drugType, amount)
    local drugConfig = Config.DrugTypes[drugType]
    Notify(string.format('💀 Stole %dx %s!', amount, drugConfig.harvestItem), 'success')
end)

RegisterNetEvent('zh-druglab:client:notReady', function()
    Notify('This plant is not ready for harvest yet!', 'error')
end)

RegisterNetEvent('zh-druglab:client:notYourPlant', function()
    Notify('This isn\'t your plant! Use "Steal Plant" instead.', 'error')
end)

RegisterNetEvent('zh-druglab:client:maxPlants', function()
    Notify('You have too many plants! Harvest or destroy some first.', 'error')
end)

RegisterNetEvent('zh-druglab:client:plantRobbed', function(plantId)
    Notify('⚠️ Someone is stealing one of your plants!', 'error')
    SendNUIMessage({ action = 'robberyAlert', labName = 'Your grow spot' })
end)
