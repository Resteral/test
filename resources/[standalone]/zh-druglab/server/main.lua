-- ZH-Druglab: Ransom Production Server Logic
local inventory = exports.ox_inventory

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

    -- plant_box is handled via client export (items.lua client.export + consume=1)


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
                position = vector3(tonumber(row.position_x) or 0.0, tonumber(row.position_y) or 0.0, tonumber(row.position_z) or 0.0),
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
            last_watered = ?,
            position_x = ?,
            position_y = ?,
            position_z = ?
        WHERE id = ?
    ]], {
        plant.currentStage,
        plant.quality,
        plant.needsWater and 1 or 0,
        plant.fertilized and 1 or 0,
        plant.lastStageTime,
        plant.lastWatered,
        plant.position.x,
        plant.position.y,
        plant.position.z,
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
    -- This event was likely intended to return plant data to the client
end)

-- ============================================================================
-- RANSOM PRODUCTION (Manual Chemistry)
-- ============================================================================

RegisterNetEvent('zh-druglab:server:completeRansomStep', function(stage)
    local src = source
    
    if stage == "extract" then
        -- Requires Acetone (1) + Pseudoephedrine (2)
        if inventory:RemoveItem(src, 'acetone', 1) and inventory:RemoveItem(src, 'pseudoephedrine', 2) then
            inventory:AddItem(src, 'ransom_base', 1)
            exports.qbx_core:Notify(src, "Extraction successful. Ransom Base secured.", "success")
        else
            exports.qbx_core:Notify(src, "Missing chemicals for extraction.", "error")
        end
    elseif stage == "refine" then
        -- Requires Ransom Base (1)
        if inventory:RemoveItem(src, 'ransom_base', 1) then
            inventory:AddItem(src, 'pure_ransom', 1)
            exports.qbx_core:Notify(src, "Refinement complete. High-purity Ransom liquid produced.", "success")
        else
            exports.qbx_core:Notify(src, "Missing Ransom Base.", "error")
        end
    elseif stage == "package" then
        -- Requires Pure Ransom (1) + Empty Baggy (5)
        if inventory:RemoveItem(src, 'pure_ransom', 1) and inventory:RemoveItem(src, 'empty_baggy', 5) then
            inventory:AddItem(src, 'ransom_baggy', 5)
            exports.qbx_core:Notify(src, "Packaging complete. 5x Ransom Doses added to inventory.", "success")
        else
            exports.qbx_core:Notify(src, "Missing pure compound or baggies.", "error")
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
exports('GetPlayerPlantCount', function(citizenId)
    local count = 0
    for _, plant in pairs(allPlants) do
        if plant.owner == citizenId then
            count = count + 1
        end
    end
    return count
end)
