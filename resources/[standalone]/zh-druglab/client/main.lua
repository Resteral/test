-- ============================================================================
-- ZH-DRUGLAB: Client Main Controller
-- Free-placement drug growing system - plant anywhere, process anywhere
-- ============================================================================

local QBX = exports['qbx_core']
local ox_inv = exports.ox_inventory

-- Local state
local myPlants = {}          -- Plants owned by this player (synced from server)
local nearbyPlants = {}      -- All plants near the player (for robbery)
local spawnedProps = {}       -- prop handle -> plantId mapping
local plantTargets = {}      -- Track ox_target IDs for cleanup
local processingProp = nil   -- Current processing table prop

-- ============================================================================
-- UTILITY FUNCTIONS
-- ============================================================================

---Play an animation from config
---@param animData table Animation data from Config.Anims
---@param cb? function Callback when done
function PlayConfigAnim(animData, cb)
    local ped = cache.ped
    lib.requestAnimDict(animData.dict)
    TaskPlayAnim(ped, animData.dict, animData.anim, 8.0, -8.0, animData.duration, 1, 0, false, false, false)
    if cb then
        SetTimeout(animData.duration, function()
            ClearPedTasks(ped)
            cb()
        end)
    end
end

---Play a sound from config
---@param soundData table Sound data from Config.Sounds
function PlayConfigSound(soundData)
    PlaySoundFrontend(-1, soundData.name, soundData.set, true)
end

---Show a notification
---@param msg string
---@param type string 'success' | 'error' | 'inform'
function Notify(msg, type)
    if Config.NotificationSystem == 'ox' then
        lib.notify({ title = 'Drug Lab', description = msg, type = type })
    else
        QBX:Notify(msg, type)
    end
end

---Show a progress bar with animation
---@param label string
---@param duration number in ms
---@param animData? table
---@param prop? table
---@return boolean success
function DoProgressBar(label, duration, animData, prop)
    local options = {
        duration = duration,
        label = label,
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true,
            combat = true,
        },
    }

    if animData then
        options.anim = {
            dict = animData.dict,
            clip = animData.anim,
        }
    end

    if prop then
        options.prop = prop
    end

    return lib.progressBar(options)
end

-- ============================================================================
-- PLANT PROP MANAGEMENT
-- ============================================================================

---Spawn a plant prop in the world and add ox_target to it
---@param plant table Plant data from server
function SpawnPlantProp(plant)
    if not plant or not plant.position then return end
    local drugConfig = Config.DrugTypes[plant.drugType]
    if not drugConfig then return end

    -- Pick model based on growth stage (use stageModels if available)
    local modelName
    local modelScale = 1.0

    if drugConfig.stageModels and #drugConfig.stageModels > 0 then
        local stageIdx = math.min(plant.currentStage + 1, #drugConfig.stageModels)
        modelName = drugConfig.stageModels[stageIdx]
        if drugConfig.stageScales then
            modelScale = drugConfig.stageScales[stageIdx] or 1.0
        end
    else
        -- Legacy fallback
        local stagePercent = plant.currentStage / drugConfig.growthStages
        if stagePercent < 0.5 then
            modelName = drugConfig.seedlingPropModel or 'prop_plant_01a'
        else
            modelName = drugConfig.grownPropModel or 'prop_weed_01'
        end
    end

    local model = GetHashKey(modelName)
    lib.requestModel(model)

    local pos = plant.position
    local prop = CreateObject(model, pos.x, pos.y, pos.z - 1.0, false, true, false)
    PlaceObjectOnGroundProperly(prop)
    FreezeEntityPosition(prop, true)

    -- Apply scale for growth stage
    if modelScale ~= 1.0 then
        SetEntityScale(prop, modelScale, modelScale, modelScale)
    end

    spawnedProps[plant.id] = prop

    -- Add ox_target to the plant prop
    local targetId = exports.ox_target:addLocalEntity(prop, {
        {
            name = 'zh_water_' .. plant.id,
            label = '💧 Water Plant',
            icon = 'fas fa-tint',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:waterPlant', plant.id)
            end,
        },
        {
            name = 'zh_fertilize_' .. plant.id,
            label = '🧪 Fertilize',
            icon = 'fas fa-flask',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:fertilizePlant', plant.id)
            end,
        },
        {
            name = 'zh_harvest_' .. plant.id,
            label = '✂️ Harvest',
            icon = 'fas fa-cut',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:harvestPlant', plant.id)
            end,
        },
        {
            name = 'zh_check_' .. plant.id,
            label = '🔍 Check Plant',
            icon = 'fas fa-search',
            distance = 3.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:checkPlant', plant.id)
            end,
        },
        {
            name = 'zh_destroy_' .. plant.id,
            label = '🗑️ Destroy Plant',
            icon = 'fas fa-trash',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:destroyPlant', plant.id)
            end,
        },
        {
            name = 'zh_rob_plant_' .. plant.id,
            label = '💀 Steal Plant',
            icon = 'fas fa-hand-fist',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:stealPlant', plant.id)
            end,
        },
    })

    plantTargets[plant.id] = targetId
end

---Remove a plant prop from the world
---@param plantId string|number
function RemovePlantProp(plantId)
    -- Remove ox_target
    if plantTargets[plantId] then
        exports.ox_target:removeLocalEntity(spawnedProps[plantId], plantTargets[plantId])
        plantTargets[plantId] = nil
    end

    -- Delete prop
    if spawnedProps[plantId] and DoesEntityExist(spawnedProps[plantId]) then
        DeleteEntity(spawnedProps[plantId])
    end
    spawnedProps[plantId] = nil
end

---Clean up ALL spawned props
function CleanupAllProps()
    for plantId, _ in pairs(spawnedProps) do
        RemovePlantProp(plantId)
    end
    spawnedProps = {}
    plantTargets = {}
end

-- ============================================================================
-- SYNC PLANTS FROM SERVER
-- ============================================================================

-- Receive full plant list (own + nearby)
RegisterNetEvent('zh-druglab:client:syncPlants', function(plants)
    -- Clean up old props
    CleanupAllProps()

    -- Spawn new ones
    if plants then
        for _, plant in pairs(plants) do
            SpawnPlantProp(plant)
        end
    end
end)

-- A single plant was added
RegisterNetEvent('zh-druglab:client:plantAdded', function(plant)
    SpawnPlantProp(plant)
end)

-- A single plant was removed
RegisterNetEvent('zh-druglab:client:plantRemoved', function(plantId)
    RemovePlantProp(plantId)
end)

-- Plant updated (growth stage changed, etc)
RegisterNetEvent('zh-druglab:client:plantUpdated', function(plant)
    RemovePlantProp(plant.id)
    SpawnPlantProp(plant)
end)

-- ============================================================================
-- NEARBY PLANT SYNC LOOP
-- Periodically ask server for plants near the player
-- ============================================================================

CreateThread(function()
    while not LocalPlayer.state.isLoggedIn do
        Wait(500)
    end
    Wait(2000)

    while true do
        local coords = GetEntityCoords(cache.ped)
        TriggerServerEvent('zh-druglab:server:getNearbyPlants', coords)
        Wait(Config.PlantSyncInterval or 10000) -- Sync every 10 seconds
    end
end)

-- ============================================================================
-- PROCESSING TABLE (portable - use lab_equipment item)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:setupProcessingTable', function()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    -- Place table in front of player
    local forward = GetEntityForwardVector(ped)
    local tablePos = coords + forward * 1.5

    -- Spawn table prop
    local tableModel = GetHashKey(Config.ProcessingProps.table)
    lib.requestModel(tableModel)
    processingProp = CreateObject(tableModel, tablePos.x, tablePos.y, tablePos.z - 1.0, false, true, false)
    PlaceObjectOnGroundProperly(processingProp)
    FreezeEntityPosition(processingProp, true)

    -- Spawn scale on table
    local scaleModel = GetHashKey(Config.ProcessingProps.scale)
    lib.requestModel(scaleModel)
    local scaleProp = CreateObject(scaleModel, tablePos.x + 0.3, tablePos.y, tablePos.z, false, true, false)
    PlaceObjectOnGroundProperly(scaleProp)
    FreezeEntityPosition(scaleProp, true)

    -- Add ox_target to the table
    exports.ox_target:addLocalEntity(processingProp, {
        {
            name = 'zh_process_drugs',
            label = '⚗️ Process Drugs',
            icon = 'fas fa-mortar-pestle',
            distance = 2.5,
            onSelect = function()
                TriggerEvent('zh-druglab:client:openProcessMenu', 'portable')
            end,
        },
        {
            name = 'zh_cook_meth',
            label = '🔥 Cook Meth',
            icon = 'fas fa-fire',
            distance = 2.5,
            onSelect = function()
                TriggerEvent('zh-druglab:client:cookMeth', 'portable')
            end,
        },
        {
            name = 'zh_pickup_table',
            label = '📦 Pick Up Table',
            icon = 'fas fa-box',
            distance = 2.5,
            onSelect = function()
                if DoesEntityExist(processingProp) then
                    DeleteEntity(processingProp)
                    processingProp = nil
                end
                if DoesEntityExist(scaleProp) then
                    DeleteEntity(scaleProp)
                end
                Notify('Processing table picked up', 'inform')
            end,
        },
    })

    Notify('Processing table set up! Interact with it to process drugs.', 'success')
end)

-- ============================================================================
-- USABLE ITEMS (register with ox_inventory)
-- ============================================================================

-- When player uses a seed, plant at their feet
for drugType, drugConfig in pairs(Config.DrugTypes) do
    if drugConfig.seedItem then
        exports.ox_inventory:displayMetadata(drugConfig.seedItem, { label = drugConfig.label .. ' Seed' })
    end
end

-- ============================================================================
-- INITIALIZATION
-- ============================================================================

CreateThread(function()
    while not LocalPlayer.state.isLoggedIn do
        Wait(500)
    end
    Wait(2000)

    if Config.Debug then
        Notify('ZH Drug Lab system loaded (free-grow mode)', 'success')
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    CleanupAllProps()
    if processingProp and DoesEntityExist(processingProp) then
        DeleteEntity(processingProp)
    end
    SendNUIMessage({ action = 'hideAll' })
end)

-- ============================================================================
-- NUI CALLBACKS
-- ============================================================================

RegisterNUICallback('closeUI', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)
