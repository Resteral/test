-- ============================================================================
-- ZH-DRUGLAB: Server Growing System (Free Placement)
-- Handles planting, watering, fertilizing, harvesting, destroying, stealing
-- ============================================================================

local QBX = exports['qbx_core']

-- ============================================================================
-- PLANTING
-- ============================================================================

RegisterNetEvent('zh-druglab:server:plantSeed', function(drugType, plantPos)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local citizenId = player.PlayerData.citizenid
    local drugConfig = Config.DrugTypes[drugType]

    if not drugConfig or not drugConfig.seedItem then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'Invalid drug type', type = 'error' })
        return
    end

    -- Check max plants per player
    local plantCount = exports['zh-druglab']:GetPlayerPlantCount(citizenId)
    if plantCount >= (Config.MaxPlantsPerPlayer or 20) then
        TriggerClientEvent('zh-druglab:client:maxPlants', src)
        return
    end

    -- Remove seed from inventory
    local removed = exports.ox_inventory:RemoveItem(src, drugConfig.seedItem, 1)
    if not removed then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'You don\'t have a seed', type = 'error' })
        return
    end


    -- Create plant
    local now = os.time()
    local plant = {
        owner = citizenId,
        drugType = drugType,
        position = plantPos,
        currentStage = 0,
        quality = drugConfig.baseQuality,
        needsWater = false,
        fertilized = false,
        plantedAt = now,
        lastStageTime = now,
        lastWatered = now,
    }

    -- Insert into DB and get the ID
    local id = InsertPlant(plant)
    plant.id = id

    -- Add to memory
    local allPlants = exports['zh-druglab']:GetAllPlants()
    allPlants[id] = plant

    LogAction('plant', citizenId, string.format('%s at %.1f, %.1f, %.1f', drugConfig.label, plantPos.x, plantPos.y, plantPos.z))

    -- Tell ALL nearby clients to spawn the prop
    TriggerClientEvent('zh-druglab:client:plantAdded', -1, {
        id = plant.id,
        owner = plant.owner,
        drugType = plant.drugType,
        position = plant.position,
        currentStage = plant.currentStage,
        quality = plant.quality,
        needsWater = plant.needsWater,
        fertilized = plant.fertilized,
    })

    TriggerClientEvent('zh-druglab:client:plantSuccess', src, drugType)

    print(string.format('[ZH-DrugLab] %s planted %s (id: %d)', citizenId, drugConfig.label, id))
end)

-- ============================================================================
-- WATERING
-- ============================================================================

RegisterNetEvent('zh-druglab:server:waterPlant', function(plantId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local allPlants = exports['zh-druglab']:GetAllPlants()
    local plant = allPlants[plantId]
    if not plant then return end

    -- Remove water
    local removed = exports.ox_inventory:RemoveItem(src, 'water_bottle', 1)
    if not removed then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'You need a water bottle', type = 'error' })
        return
    end

    plant.lastWatered = os.time()
    plant.needsWater = false
    SavePlant(plant)

    TriggerClientEvent('zh-druglab:client:waterSuccess', src)
    LogAction('water', player.PlayerData.citizenid, 'Plant ' .. plantId)
end)

-- ============================================================================
-- FERTILIZING
-- ============================================================================

RegisterNetEvent('zh-druglab:server:fertilizePlant', function(plantId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local allPlants = exports['zh-druglab']:GetAllPlants()
    local plant = allPlants[plantId]
    if not plant then return end

    if plant.fertilized then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'Already fertilized', type = 'inform' })
        return
    end

    local removed = exports.ox_inventory:RemoveItem(src, 'fertilizer', 1)
    if not removed then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'You need fertilizer', type = 'error' })
        return
    end

    plant.quality = math.min(Config.Quality.maxQuality, plant.quality + Config.Quality.fertilizerBonus)
    plant.fertilized = true
    SavePlant(plant)

    TriggerClientEvent('zh-druglab:client:fertilizeSuccess', src)
    LogAction('fertilize', player.PlayerData.citizenid, 'Plant ' .. plantId)
end)

-- ============================================================================
-- HARVESTING
-- ============================================================================

RegisterNetEvent('zh-druglab:server:harvestPlant', function(plantId, damaged)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local citizenId = player.PlayerData.citizenid
    local allPlants = exports['zh-druglab']:GetAllPlants()
    local plant = allPlants[plantId]
    if not plant then return end

    -- Only owner can harvest (others must steal)
    if plant.owner ~= citizenId then
        TriggerClientEvent('zh-druglab:client:notYourPlant', src)
        return
    end

    local drugConfig = Config.DrugTypes[plant.drugType]
    if not drugConfig then return end

    -- Check if fully grown
    if plant.currentStage < drugConfig.growthStages then
        TriggerClientEvent('zh-druglab:client:notReady', src)
        return
    end

    -- Calculate harvest amount
    local amount = math.random(drugConfig.harvestAmount.min, drugConfig.harvestAmount.max)
    if plant.quality >= 90 then
        amount = amount + 1
    end

    -- Reduce amount if damaged during harvest minigame
    if damaged then
        amount = math.max(1, math.floor(amount * 0.6))
    end

    -- Give items
    exports.ox_inventory:AddItem(src, drugConfig.harvestItem, amount, { quality = plant.quality })

    -- Remove plant
    allPlants[plantId] = nil
    DeletePlantFromDB(plantId)

    -- Tell clients to remove the prop
    TriggerClientEvent('zh-druglab:client:plantRemoved', -1, plantId)
    TriggerClientEvent('zh-druglab:client:harvestSuccess', src, plant.drugType, amount, plant.quality)

    LogAction('harvest', citizenId, string.format('Plant %d: %dx %s (q:%d)', plantId, amount, drugConfig.harvestItem, plant.quality))
    print(string.format('[ZH-DrugLab] %s harvested plant %d: %dx %s', citizenId, plantId, amount, drugConfig.harvestItem))
end)

-- ============================================================================
-- CHECK PLANT
-- ============================================================================

RegisterNetEvent('zh-druglab:server:checkPlant', function(plantId)
    local src = source
    local allPlants = exports['zh-druglab']:GetAllPlants()
    local plant = allPlants[plantId]
    if not plant then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'Plant not found', type = 'error' })
        return
    end

    TriggerClientEvent('zh-druglab:client:showPlantInfo', src, {
        drugType = plant.drugType,
        currentStage = plant.currentStage,
        quality = plant.quality,
        needsWater = plant.needsWater,
        fertilized = plant.fertilized,
    })
end)

-- ============================================================================
-- DESTROY PLANT (owner only)
-- ============================================================================

RegisterNetEvent('zh-druglab:server:destroyPlant', function(plantId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local citizenId = player.PlayerData.citizenid
    local allPlants = exports['zh-druglab']:GetAllPlants()
    local plant = allPlants[plantId]
    if not plant then return end

    if plant.owner ~= citizenId then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'This isn\'t your plant', type = 'error' })
        return
    end

    allPlants[plantId] = nil
    DeletePlantFromDB(plantId)

    TriggerClientEvent('zh-druglab:client:plantRemoved', -1, plantId)
    TriggerClientEvent('zh-druglab:client:plantDestroyed', src)

    LogAction('destroy', citizenId, 'Plant ' .. plantId)
end)

-- ============================================================================
-- STEAL PLANT (non-owner robbery)
-- ============================================================================

RegisterNetEvent('zh-druglab:server:stealPlant', function(plantId, damaged)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local citizenId = player.PlayerData.citizenid
    local allPlants = exports['zh-druglab']:GetAllPlants()
    local plant = allPlants[plantId]
    if not plant then return end

    -- Can't steal your own plant
    if plant.owner == citizenId then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'This is your plant, use harvest instead', type = 'error' })
        return
    end

    local drugConfig = Config.DrugTypes[plant.drugType]
    if not drugConfig or not drugConfig.harvestItem then return end

    -- Calculate stolen amount
    local amount = 1
    if plant.currentStage >= drugConfig.growthStages then
        amount = math.random(drugConfig.harvestAmount.min, drugConfig.harvestAmount.max)
    end

    -- If damaged during steal, reduce amount
    if damaged then
        amount = math.max(1, math.floor(amount / 2))
    end

    -- Give stolen goods
    exports.ox_inventory:AddItem(src, drugConfig.harvestItem, amount)

    -- Notify owner if online
    local ownerPlayer = exports.qbx_core:GetPlayerByCitizenId(plant.owner)
    if ownerPlayer then
        TriggerClientEvent('zh-druglab:client:plantRobbed', ownerPlayer.PlayerData.source, plantId)
    end

    -- Remove plant from world
    allPlants[plantId] = nil
    DeletePlantFromDB(plantId)

    TriggerClientEvent('zh-druglab:client:plantRemoved', -1, plantId)
    TriggerClientEvent('zh-druglab:client:stealSuccess', src, plant.drugType, amount)

    LogAction('steal', citizenId, string.format('Stole plant %d from %s: %dx %s', plantId, plant.owner, amount, drugConfig.harvestItem))
    print(string.format('[ZH-DrugLab] %s stole plant %d from %s', citizenId, plantId, plant.owner))
end)

-- ============================================================================
-- MOVE PLANT (carried and placed down)
-- ============================================================================

RegisterNetEvent('zh-druglab:server:movePlant', function(plantId, newPos)
    local src = source
    local allPlants = exports['zh-druglab']:GetAllPlants()
    local plant = allPlants[plantId]
    if not plant then return end

    plant.position = newPos
    SavePlant(plant)

    -- Notify all clients to update
    TriggerClientEvent('zh-druglab:client:plantUpdated', -1, {
        id = plant.id,
        owner = plant.owner,
        drugType = plant.drugType,
        position = newPos,
        currentStage = plant.currentStage,
        quality = plant.quality,
        needsWater = plant.needsWater,
        fertilized = plant.fertilized,
    })
end)
