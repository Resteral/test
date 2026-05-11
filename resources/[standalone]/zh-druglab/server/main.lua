-- ============================================================================
-- ZH-DRUGLAB: Server Main Controller (Free Placement)
-- Plants stored per-player with world coordinates, no fixed lab zones
-- ============================================================================

local QBX = exports['qbx_core']

-- All plants in the world: plantId -> plantData
local allPlants = {}
local nextPlantId = 1

-- ============================================================================
-- DATABASE INITIALIZATION
-- ============================================================================

CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `zh_druglabs` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `owner` VARCHAR(50) NOT NULL,
            `drug_type` VARCHAR(50) NOT NULL,
            `position_x` FLOAT NOT NULL,
            `position_y` FLOAT NOT NULL,
            `position_z` FLOAT NOT NULL,
            `current_stage` INT DEFAULT 0,
            `quality` INT DEFAULT 50,
            `needs_water` TINYINT DEFAULT 0,
            `fertilized` TINYINT DEFAULT 0,
            `planted_at` BIGINT NOT NULL,
            `last_stage_time` BIGINT NOT NULL,
            `last_watered` BIGINT NOT NULL,
            `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `zh_druglab_logs` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `action` VARCHAR(50) NOT NULL,
            `citizen_id` VARCHAR(50) DEFAULT NULL,
            `details` LONGTEXT DEFAULT NULL,
            `timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ]])

    -- Load existing plants from DB
    Wait(1000)
    LoadAllPlants()

    -- Register usable seed items
    RegisterSeedItems()

    -- Register lab_equipment as usable
    exports.qbx_core:CreateUseableItem('lab_equipment', function(source, item)
        local src = source
        TriggerClientEvent('zh-druglab:client:setupProcessingTable', src)
    end)

    -- Register plant_box as usable
    exports.ox_inventory:registerUsableItem('plant_box', function(playerData)
        local src = playerData.source
        -- Remove item immediately so it's consumed
        exports.ox_inventory:RemoveItem(src, 'plant_box', 1)
        TriggerClientEvent('zh-druglab:client:placePlanterBox', src)
    end)


    print('[ZH-DrugLab] ^2Server initialized (free-grow mode)^0')
end)

-- ============================================================================
-- REGISTER SEED ITEMS AS USABLE
-- ============================================================================

function RegisterSeedItems()
    for drugType, drugConfig in pairs(Config.DrugTypes) do
        if drugConfig.seedItem then
            local dt = drugType -- capture for closure
            exports.qbx_core:CreateUseableItem(drugConfig.seedItem, function(source, item)
                local src = source
                -- Tell client to start the planting animation
                TriggerClientEvent('zh-druglab:client:useSeed', src, dt)
            end)
        end
    end
end



-- ============================================================================
-- LOAD PLANTS FROM DATABASE
-- ============================================================================

function LoadAllPlants()
    local results = MySQL.query.await('SELECT * FROM zh_druglabs')

    if results then
        for _, row in pairs(results) do
            local plant = {
                id = row.id,
                owner = row.owner,
                drugType = row.drug_type,
                position = vector3(row.position_x, row.position_y, row.position_z),
                currentStage = row.current_stage,
                quality = row.quality,
                needsWater = row.needs_water == 1,
                fertilized = row.fertilized == 1,
                plantedAt = row.planted_at,
                lastStageTime = row.last_stage_time,
                lastWatered = row.last_watered,
            }
            allPlants[plant.id] = plant

            if plant.id >= nextPlantId then
                nextPlantId = plant.id + 1
            end
        end
    end

    local count = 0
    for _ in pairs(allPlants) do count = count + 1 end
    print('[ZH-DrugLab] Loaded ' .. count .. ' plants from database')
end

-- ============================================================================
-- SAVE / DELETE PLANT
-- ============================================================================

function SavePlant(plant)
    MySQL.update([[
        UPDATE zh_druglabs SET
            current_stage = ?,
            quality = ?,
            needs_water = ?,
            fertilized = ?,
            last_stage_time = ?,
            last_watered = ?
        WHERE id = ?
    ]], {
        plant.currentStage,
        plant.quality,
        plant.needsWater and 1 or 0,
        plant.fertilized and 1 or 0,
        plant.lastStageTime,
        plant.lastWatered,
        plant.id,
    })
end

function InsertPlant(plant)
    local id = MySQL.insert.await([[
        INSERT INTO zh_druglabs (owner, drug_type, position_x, position_y, position_z,
            current_stage, quality, needs_water, fertilized, planted_at, last_stage_time, last_watered)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]], {
        plant.owner, plant.drugType,
        plant.position.x, plant.position.y, plant.position.z,
        plant.currentStage, plant.quality,
        plant.needsWater and 1 or 0, plant.fertilized and 1 or 0,
        plant.plantedAt, plant.lastStageTime, plant.lastWatered,
    })
    return id
end

function DeletePlantFromDB(plantId)
    MySQL.query('DELETE FROM zh_druglabs WHERE id = ?', { plantId })
end

function LogAction(action, citizenId, details)
    MySQL.insert('INSERT INTO zh_druglab_logs (action, citizen_id, details) VALUES (?, ?, ?)', {
        action, citizenId, details,
    })
end

-- ============================================================================
-- GET NEARBY PLANTS (client sync)
-- ============================================================================

RegisterNetEvent('zh-druglab:server:getNearbyPlants', function(playerCoords)
    local src = source
    local syncRadius = Config.PlantSyncRadius or 100.0

    local nearby = {}
    for _, plant in pairs(allPlants) do
        local dist = #(playerCoords - plant.position)
        if dist <= syncRadius then
            nearby[#nearby + 1] = {
                id = plant.id,
                owner = plant.owner,
                drugType = plant.drugType,
                position = plant.position,
                currentStage = plant.currentStage,
                quality = plant.quality,
                needsWater = plant.needsWater,
                fertilized = plant.fertilized,
            }
        end
    end

    TriggerClientEvent('zh-druglab:client:syncPlants', src, nearby)
end)

-- ============================================================================
-- GET PLAYER PLANT COUNT
-- ============================================================================

function GetPlayerPlantCount(citizenId)
    local count = 0
    for _, plant in pairs(allPlants) do
        if plant.owner == citizenId then
            count = count + 1
        end
    end
    return count
end

-- ============================================================================
-- GROWTH TICK SYSTEM
-- ============================================================================

CreateThread(function()
    while true do
        Wait(30000) -- Check every 30 seconds

        local updated = false

        for plantId, plant in pairs(allPlants) do
            local drugConfig = Config.DrugTypes[plant.drugType]
            if not drugConfig then goto continue end

            local now = os.time()

            -- Advance growth stage
            if plant.currentStage < drugConfig.growthStages then
                local timeSinceLastStage = now - plant.lastStageTime
                if timeSinceLastStage >= drugConfig.growthTimePerStage then
                    plant.currentStage = plant.currentStage + 1
                    plant.lastStageTime = now
                    SavePlant(plant)
                    updated = true

                    -- Notify nearby clients to update the prop
                    TriggerClientEvent('zh-druglab:client:plantUpdated', -1, {
                        id = plant.id,
                        owner = plant.owner,
                        drugType = plant.drugType,
                        position = plant.position,
                        currentStage = plant.currentStage,
                        quality = plant.quality,
                        needsWater = plant.needsWater,
                        fertilized = plant.fertilized,
                    })

                    if Config.Debug then
                        print(string.format('[ZH-DrugLab] Plant %d: %s advanced to stage %d/%d',
                            plantId, drugConfig.label, plant.currentStage, drugConfig.growthStages))
                    end
                end
            end

            -- Check water status
            if drugConfig.waterNeeded then
                local timeSinceWater = now - plant.lastWatered
                if timeSinceWater >= drugConfig.waterInterval and not plant.needsWater then
                    plant.needsWater = true
                    plant.quality = math.max(0, plant.quality - Config.Quality.droughtPenalty)
                    SavePlant(plant)
                    updated = true
                end
            end

            ::continue::
        end
    end
end)

-- ============================================================================
-- PLANTER BOX EVENTS
-- ============================================================================

-- Called when client confirms planter was placed (item already removed above)
RegisterNetEvent('zh-druglab:server:planterPlaced', function()
    local src = source
    if Config.Debug then
        print('[ZH-DrugLab] Player ' .. src .. ' placed a planter box')
    end
end)

-- Called when player picks up a planter box
RegisterNetEvent('zh-druglab:server:planterPickedUp', function()
    local src = source
    exports.ox_inventory:AddItem(src, 'plant_box', 1)
end)

-- ============================================================================
-- EXPORTS
-- ============================================================================

exports('GetAllPlants', function() return allPlants end)
exports('GetPlayerPlantCount', GetPlayerPlantCount)
