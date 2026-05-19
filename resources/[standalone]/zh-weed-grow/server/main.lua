-- ============================================================
-- ZH WEED GROW: Server-Side Growth & Harvest Logic
-- ============================================================

local activePlants = {} -- plantId -> plant data
local nextPlantId = 1

-- Plant phases
local PHASE = {
    POT_EMPTY = 'pot_empty',
    POT_SOIL = 'pot_soil',
    SEEDLING = 'seedling',
    GROWING = 'growing',
    MATURE = 'mature',
    SEEDING = 'seeding',
    DEAD = 'dead'
}

-- ============================================================
-- PLACE POT
-- ============================================================
-- TEST SPAWN
-- ============================================================
RegisterNetEvent('zh-weed-grow:server:testSpawn', function(coords)
    local plantId = nextPlantId
    nextPlantId = nextPlantId + 1

    activePlants[plantId] = {
        coords = coords,
        phase = PHASE.SEEDLING,
        stats = {
            watered = true,
            fertilized = true,
            temp = math.random(70, 85)
        },
        plantedAt = os.time(),
        owner = source
    }

    TriggerClientEvent('zh-weed-grow:client:updatePlant', -1, plantId, activePlants[plantId])
end)
-- ============================================================
RegisterNetEvent('zh-weed-grow:server:placePot', function(coords)
    local src = source
    local item = exports.ox_inventory:GetItem(src, Config.PotItem, nil, false)
    if not item or item.count < 1 then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Missing Equipment', description = 'You need a pot to place.', type = 'error' })
        return
    end

    exports.ox_inventory:RemoveItem(src, Config.PotItem, 1)

    local plantId = nextPlantId
    nextPlantId = nextPlantId + 1

    activePlants[plantId] = {
        id = plantId,
        owner = src,
        phase = PHASE.POT_EMPTY,
        coords = coords,
        hasSoil = false,
        hasSeed = false,
        watered = false,
        fertilized = false,
        waterCount = 0,
        plantedAt = nil,
        lastWatered = nil,
        netId = nil
    }

    TriggerClientEvent('zh-weed-grow:client:spawnPlant', src, plantId, activePlants[plantId])
    TriggerClientEvent('ox_lib:notify', src, { title = 'Pot Placed', description = 'Your grow pot is ready. Add some soil.', type = 'success' })
end)

-- ============================================================
-- ADD SOIL
-- ============================================================
RegisterNetEvent('zh-weed-grow:server:addSoil', function(plantId)
    local src = source
    local plant = activePlants[plantId]
    if not plant or plant.phase ~= PHASE.POT_EMPTY then return end

    local item = exports.ox_inventory:GetItem(src, Config.SoilItem, nil, false)
    if not item or item.count < 1 then
        TriggerClientEvent('ox_lib:notify', src, { title = 'No Soil', description = 'You need a bag of soil.', type = 'error' })
        return
    end

    exports.ox_inventory:RemoveItem(src, Config.SoilItem, 1)
    plant.phase = PHASE.POT_SOIL
    plant.hasSoil = true

    TriggerClientEvent('zh-weed-grow:client:updatePlant', -1, plantId, plant)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Soil Added', description = 'Pot filled with soil. Now plant a seed.', type = 'success' })
end)

-- ============================================================
-- PLANT SEED
-- ============================================================
RegisterNetEvent('zh-weed-grow:server:plantSeed', function(plantId)
    local src = source
    local plant = activePlants[plantId]
    if not plant or plant.phase ~= PHASE.POT_SOIL then return end

    local item = exports.ox_inventory:GetItem(src, Config.SeedItem, nil, false)
    if not item or item.count < 1 then
        TriggerClientEvent('ox_lib:notify', src, { title = 'No Seeds', description = 'You need a weed seed to plant.', type = 'error' })
        return
    end

    exports.ox_inventory:RemoveItem(src, Config.SeedItem, 1)
    plant.phase = PHASE.SEEDLING
    plant.hasSeed = true
    plant.plantedAt = os.time()

    TriggerClientEvent('zh-weed-grow:client:updatePlant', -1, plantId, plant)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Seed Planted', description = 'Seed is in the soil. Water it to help it grow.', type = 'success' })
end)

-- ============================================================
-- WATER PLANT
-- ============================================================
RegisterNetEvent('zh-weed-grow:server:waterPlant', function(plantId)
    local src = source
    local plant = activePlants[plantId]
    if not plant then return end
    if plant.phase == PHASE.POT_EMPTY or plant.phase == PHASE.POT_SOIL or plant.phase == PHASE.DEAD then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Cannot Water', description = 'This plant doesn\'t need water right now.', type = 'error' })
        return
    end

    local item = exports.ox_inventory:GetItem(src, Config.WaterItem, nil, false)
    if not item or item.count < 1 then
        TriggerClientEvent('ox_lib:notify', src, { title = 'No Water', description = 'You need a water bottle.', type = 'error' })
        return
    end

    exports.ox_inventory:RemoveItem(src, Config.WaterItem, 1)
    plant.watered = true
    plant.waterCount = plant.waterCount + 1
    plant.lastWatered = os.time()

    TriggerClientEvent('zh-weed-grow:client:updatePlant', -1, plantId, plant)
    TriggerClientEvent('zh-weed-grow:client:waterEffect', -1, plantId)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Watered', description = 'Plant has been watered. Keep it hydrated!', type = 'success' })
end)

-- ============================================================
-- FERTILIZE PLANT
-- ============================================================
RegisterNetEvent('zh-weed-grow:server:fertilizePlant', function(plantId)
    local src = source
    local plant = activePlants[plantId]
    if not plant then return end
    if plant.phase == PHASE.POT_EMPTY or plant.phase == PHASE.POT_SOIL or plant.phase == PHASE.DEAD then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Cannot Fertilize', description = 'Nothing to fertilize yet.', type = 'error' })
        return
    end
    if plant.fertilized then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Already Fertilized', description = 'This plant has already been fertilized.', type = 'inform' })
        return
    end

    local item = exports.ox_inventory:GetItem(src, Config.FertilizerItem, nil, false)
    if not item or item.count < 1 then
        TriggerClientEvent('ox_lib:notify', src, { title = 'No Fertilizer', description = 'You need fertilizer.', type = 'error' })
        return
    end

    exports.ox_inventory:RemoveItem(src, Config.FertilizerItem, 1)
    plant.fertilized = true

    TriggerClientEvent('zh-weed-grow:client:updatePlant', -1, plantId, plant)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Fertilized', description = 'Growth boosted! Expect a bigger harvest.', type = 'success' })
end)

-- ============================================================
-- HARVEST PLANT
-- ============================================================
RegisterNetEvent('zh-weed-grow:server:harvestPlant', function(plantId)
    local src = source
    local plant = activePlants[plantId]
    if not plant then return end

    if plant.phase == PHASE.POT_EMPTY or plant.phase == PHASE.POT_SOIL or plant.phase == PHASE.DEAD then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Nothing to Harvest', description = 'This plant isn\'t ready.', type = 'error' })
        return
    end

    if not plant.plantedAt then return end

    local elapsed = os.time() - plant.plantedAt
    local budAmount = 0
    local seedAmount = 0
    local harvestType = ''

    if elapsed >= Config.SeedTime then
        -- 20+ minutes: seed harvest
        seedAmount = math.random(Config.SeedHarvestMin, Config.SeedHarvestMax)
        budAmount = math.random(math.floor(Config.FullBudMin * 0.5), math.floor(Config.FullBudMax * 0.5)) -- Some buds too
        harvestType = 'seed'
    elseif elapsed >= Config.GrowTime then
        -- 15-20 minutes: full bud harvest
        budAmount = math.random(Config.FullBudMin, Config.FullBudMax)
        harvestType = 'full'
    else
        -- Early harvest: penalty
        local progress = elapsed / Config.GrowTime -- 0.0 to 1.0
        local earlyMax = math.max(1, math.floor(Config.FullBudMax * progress * Config.EarlyPenaltyFactor))
        local earlyMin = math.max(1, math.floor(Config.FullBudMin * progress * Config.EarlyPenaltyFactor))
        budAmount = math.random(earlyMin, earlyMax)
        harvestType = 'early'
    end

    -- Fertilizer bonus
    if plant.fertilized then
        budAmount = math.floor(budAmount * Config.FertilizerBonus)
        seedAmount = math.floor(seedAmount * Config.FertilizerBonus)
    end

    -- Drought penalty: if never watered after planting
    if not plant.watered then
        budAmount = math.max(1, math.floor(budAmount * Config.DroughtPenalty))
        seedAmount = math.max(0, math.floor(seedAmount * Config.DroughtPenalty))
    end

    -- Give rewards
    if budAmount > 0 then
        exports.ox_inventory:AddItem(src, Config.BudItem, budAmount)
    end
    if seedAmount > 0 then
        exports.ox_inventory:AddItem(src, Config.SeedReward, seedAmount)
    end

    -- Return the pot
    exports.ox_inventory:AddItem(src, Config.PotItem, 1)

    -- Notify based on harvest type
    if harvestType == 'seed' then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Seed Harvest',
            description = 'Collected ' .. seedAmount .. ' seeds and ' .. budAmount .. ' buds. Plant went to seed.',
            type = 'success'
        })
    elseif harvestType == 'full' then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Full Harvest',
            description = 'Perfect timing! Harvested ' .. budAmount .. ' premium buds.',
            type = 'success'
        })
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Early Harvest',
            description = 'Harvested early... only got ' .. budAmount .. ' small buds.',
            type = 'warning'
        })
    end

    -- Remove plant
    TriggerClientEvent('zh-weed-grow:client:removePlant', -1, plantId)
    activePlants[plantId] = nil
end)

-- ============================================================
-- DESTROY / PICK UP POT
-- ============================================================
RegisterNetEvent('zh-weed-grow:server:destroyPlant', function(plantId)
    local src = source
    local plant = activePlants[plantId]
    if not plant then return end

    -- Return pot if it was just empty or soil stage
    if plant.phase == PHASE.POT_EMPTY or plant.phase == PHASE.POT_SOIL or plant.phase == PHASE.DEAD then
        exports.ox_inventory:AddItem(src, Config.PotItem, 1)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Pot Retrieved', description = 'You picked up your pot.', type = 'success' })
    else
        -- Plant is growing, confirm destruction
        exports.ox_inventory:AddItem(src, Config.PotItem, 1)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Plant Destroyed', description = 'You ripped out the plant and took the pot.', type = 'warning' })
    end

    TriggerClientEvent('zh-weed-grow:client:removePlant', -1, plantId)
    activePlants[plantId] = nil
end)

-- ============================================================
-- CHECK PLANT STATUS (client requests info)
-- ============================================================
lib.callback.register('zh-weed-grow:server:getPlantStats', function(source, plantId)
    local plant = activePlants[plantId]
    if not plant or not plant.plantedAt then
        return nil
    end

    local elapsed = os.time() - plant.plantedAt
    local minutes = math.floor(elapsed / 60)
    local seconds = elapsed % 60
    local statusText = ''
    local progress = 0

    if elapsed >= Config.DeathTime then
        statusText = 'DEAD - Left too long!'
        progress = 0
    elseif elapsed >= Config.SeedTime then
        statusText = 'GONE TO SEED - Harvest now for seeds!'
        progress = 100
    elseif elapsed >= Config.GrowTime then
        statusText = 'FULLY MATURE - Harvest for max buds!'
        progress = 100
    else
        progress = math.floor((elapsed / Config.GrowTime) * 100)
        statusText = progress .. '% grown'
    end

    return {
        statusText = statusText,
        progress = progress,
        minutes = minutes,
        seconds = seconds,
        watered = plant.watered,
        fertilized = plant.fertilized
    }
end)

-- ============================================================
-- GROWTH TICK - Update plant phases over time
-- ============================================================
CreateThread(function()
    while true do
        Wait(10000) -- Check every 10 seconds

        local now = os.time()
        for plantId, plant in pairs(activePlants) do
            if plant.plantedAt then
                local elapsed = now - plant.plantedAt
                local oldPhase = plant.phase

                if elapsed >= Config.DeathTime then
                    plant.phase = PHASE.DEAD
                elseif elapsed >= Config.SeedTime then
                    plant.phase = PHASE.SEEDING
                elseif elapsed >= Config.GrowTime then
                    plant.phase = PHASE.MATURE
                elseif elapsed >= (Config.GrowTime * 0.5) then
                    plant.phase = PHASE.GROWING
                elseif elapsed >= 30 then
                    plant.phase = PHASE.SEEDLING
                end

                -- Broadcast phase change to all clients
                if oldPhase ~= plant.phase then
                    TriggerClientEvent('zh-weed-grow:client:updatePlant', -1, plantId, plant)

                    -- Notify owner of key milestones
                    if plant.phase == PHASE.MATURE then
                        TriggerClientEvent('ox_lib:notify', plant.owner, {
                            title = 'Plant Ready!',
                            description = 'Your weed plant is fully mature. Harvest now for max buds, or wait for seeds.',
                            type = 'success',
                            duration = 10000
                        })
                    elseif plant.phase == PHASE.SEEDING then
                        TriggerClientEvent('ox_lib:notify', plant.owner, {
                            title = 'Gone to Seed',
                            description = 'Your plant has gone to seed. Harvest now for seeds + some buds!',
                            type = 'inform',
                            duration = 10000
                        })
                    elseif plant.phase == PHASE.DEAD then
                        TriggerClientEvent('ox_lib:notify', plant.owner, {
                            title = 'Plant Died',
                            description = 'Your weed plant withered and died. You left it too long.',
                            type = 'error',
                            duration = 10000
                        })
                    end
                end
            end
        end
    end
end)

-- Clean up on player drop (don't remove plants, they persist)
AddEventHandler('playerDropped', function()
    -- Plants stay in the world, they don't belong to a session
end)

-- Clean up all plants on resource stop
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for plantId, _ in pairs(activePlants) do
            TriggerClientEvent('zh-weed-grow:client:removePlant', -1, plantId)
        end
        activePlants = {}
    end
end)
