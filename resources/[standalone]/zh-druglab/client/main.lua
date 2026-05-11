-- ============================================================================
-- ZH-DRUGLAB: Client Main Controller
-- Free-placement drug growing system - plant anywhere, process anywhere
-- ============================================================================

local QBX = exports['qbx_core']
local ox_inv = exports.ox_inventory

-- Local state
local myPlants = {}          -- Plants owned by this player (synced from server)
local nearbyPlants = {}      -- All plants near the player (for robbery)
spawnedProps = {}              -- prop handle -> plantId mapping (global for planter.lua access)
plantTargets = {}             -- Track ox_target IDs for cleanup (global for planter.lua access)
local processingProp = nil   -- Current processing table prop
local carriedPlant = nil     -- Entity being carried in hands
local carriedPlantData = nil -- Data of the carried plant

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

---Try to load a model, with fallback
---@param modelName string
---@param fallback? string
---@return number hash The loaded model hash
function LoadModel(modelName, fallback)
    local model = GetHashKey(modelName)
    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 50 do
        Wait(100)
        timeout = timeout + 1
    end
    if not HasModelLoaded(model) and fallback then
        model = GetHashKey(fallback)
        RequestModel(model)
        timeout = 0
        while not HasModelLoaded(model) and timeout < 50 do
            Wait(100)
            timeout = timeout + 1
        end
    end
    return model
end

---Spawn a plant prop in the world and add ox_target to it
---@param plant table Plant data from server
function SpawnPlantProp(plant)
    if not plant or not plant.position then return end
    local drugConfig = Config.DrugTypes[plant.drugType]
    if not drugConfig then return end

    -- Pick model based on growth stage (each stage is a different-sized model)
    local modelName
    if drugConfig.stageModels and #drugConfig.stageModels > 0 then
        local stageIdx = math.min(plant.currentStage + 1, #drugConfig.stageModels)
        modelName = drugConfig.stageModels[stageIdx]
    else
        local stagePercent = plant.currentStage / drugConfig.growthStages
        if stagePercent < 0.5 then
            modelName = drugConfig.seedlingPropModel or 'bkr_prop_weed_01_small_01a'
        else
            modelName = drugConfig.grownPropModel or 'bkr_prop_weed_lrg_01a'
        end
    end

    -- Load model with fallback to prop_weed_01
    local model = LoadModel(modelName, 'prop_weed_01')
    if not HasModelLoaded(model) then return end

    local pos = plant.position
    local prop = CreateObject(model, pos.x, pos.y, pos.z - 1.0, false, true, false)
    PlaceObjectOnGroundProperly(prop)
    FreezeEntityPosition(prop, true)
    SetEntityAsMissionEntity(prop, true, true)
    SetModelAsNoLongerNeeded(model)

    -- Fade in effect for growth transitions
    SetEntityAlpha(prop, 0, false)
    CreateThread(function()
        for alpha = 0, 255, 15 do
            if not DoesEntityExist(prop) then return end
            SetEntityAlpha(prop, alpha, false)
            Wait(30)
        end
        if DoesEntityExist(prop) then
            ResetEntityAlpha(prop)
        end
    end)

    -- Dying visual: lower alpha if needs water
    if plant.needsWater then
        SetEntityAlpha(prop, 180, false)
    end

    spawnedProps[plant.id] = prop

    -- Build target options
    local targetOptions = {
        {
            name = 'zh_check_' .. plant.id,
            label = 'Check Plant',
            icon = 'fas fa-search',
            distance = 3.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:checkPlant', plant.id)
            end,
        },
        {
            name = 'zh_water_' .. plant.id,
            label = 'Water Plant',
            icon = 'fas fa-tint',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:waterPlant', plant.id)
            end,
        },
        {
            name = 'zh_fertilize_' .. plant.id,
            label = 'Fertilize',
            icon = 'fas fa-flask',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:fertilizePlant', plant.id)
            end,
        },
        {
            name = 'zh_carry_' .. plant.id,
            label = 'Pick Up Plant',
            icon = 'fas fa-hand-holding',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:carryPlant', plant.id)
            end,
        },
        {
            name = 'zh_destroy_' .. plant.id,
            label = 'Destroy Plant',
            icon = 'fas fa-trash',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:destroyPlant', plant.id)
            end,
        },
        {
            name = 'zh_rob_plant_' .. plant.id,
            label = 'Steal Plant',
            icon = 'fas fa-hand-fist',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:stealPlant', plant.id)
            end,
        },
    }

    -- Add harvest only when fully grown
    if plant.currentStage >= drugConfig.growthStages then
        table.insert(targetOptions, 2, {
            name = 'zh_harvest_' .. plant.id,
            label = 'Harvest',
            icon = 'fas fa-cut',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('zh-druglab:client:harvestPlant', plant.id)
            end,
        })
    end

    local targetId = exports.ox_target:addLocalEntity(prop, targetOptions)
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

    -- Store plant data locally for 3D labels
    nearbyPlants = {}
    if plants then
        for _, plant in pairs(plants) do
            nearbyPlants[plant.id] = plant
            SpawnPlantProp(plant)
        end
    end
end)

-- A single plant was added
RegisterNetEvent('zh-druglab:client:plantAdded', function(plant)
    nearbyPlants[plant.id] = plant
    SpawnPlantProp(plant)
end)

-- A single plant was removed
RegisterNetEvent('zh-druglab:client:plantRemoved', function(plantId)
    nearbyPlants[plantId] = nil
    RemovePlantProp(plantId)
end)

-- Plant updated (growth stage changed, etc)
RegisterNetEvent('zh-druglab:client:plantUpdated', function(plant)
    nearbyPlants[plant.id] = plant
    RemovePlantProp(plant.id)
    SpawnPlantProp(plant)
end)

-- ============================================================================
-- PLANT STATUS LABELS (3D text above plants)
-- ============================================================================

CreateThread(function()
    while not LocalPlayer.state.isLoggedIn do
        Wait(500)
    end
    Wait(3000)

    while true do
        local pedCoords = GetEntityCoords(cache.ped)
        for plantId, prop in pairs(spawnedProps) do
            if DoesEntityExist(prop) then
                local propCoords = GetEntityCoords(prop)
                local dist = #(pedCoords - propCoords)
                if dist < 8.0 then
                    -- Find the plant data for this prop
                    local plantData = nil
                    -- Check nearbyPlants or myPlants
                    for _, p in pairs(nearbyPlants) do
                        if p.id == plantId then plantData = p break end
                    end
                    if not plantData then
                        for _, p in pairs(myPlants) do
                            if p.id == plantId then plantData = p break end
                        end
                    end

                    if plantData then
                        local drugConfig = Config.DrugTypes[plantData.drugType]
                        if drugConfig then
                            local stagePct = math.floor((plantData.currentStage / drugConfig.growthStages) * 100)
                            local label = drugConfig.label .. ' ' .. stagePct .. '%'

                            -- Color based on status
                            if plantData.needsWater then
                                label = '~r~NEEDS WATER~s~ ' .. label
                            elseif plantData.currentStage >= drugConfig.growthStages then
                                label = '~g~READY~s~ ' .. label
                            end

                            -- Quality indicator
                            local qualityColor = '~w~'
                            if plantData.quality >= 75 then qualityColor = '~g~'
                            elseif plantData.quality >= 50 then qualityColor = '~y~'
                            else qualityColor = '~r~' end
                            label = label .. '\n' .. qualityColor .. 'Q:' .. plantData.quality .. '~s~'

                            local abovePos = vector3(propCoords.x, propCoords.y, propCoords.z + 1.2)
                            SetDrawOrigin(abovePos.x, abovePos.y, abovePos.z)
                            SetTextScale(0.35, 0.35)
                            SetTextFont(4)
                            SetTextCentre(true)
                            SetTextOutline()
                            BeginTextCommandDisplayText('STRING')
                            AddTextComponentSubstringPlayerName(label)
                            EndTextCommandDisplayText(0.0, 0.0)
                            ClearDrawOrigin()
                        end
                    end
                end
            end
        end
        Wait(500)
    end
end)

-- ============================================================================
-- CARRY PLANT SYSTEM (pick up and hold in hands)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:carryPlant', function(plantId)
    if carriedPlant then
        Notify('You are already carrying something!', 'error')
        return
    end

    local prop = spawnedProps[plantId]
    if not prop or not DoesEntityExist(prop) then
        Notify('Plant not found!', 'error')
        return
    end

    -- Get the plant model info
    local model = GetEntityModel(prop)
    local propCoords = GetEntityCoords(prop)

    -- Store what we're carrying
    carriedPlantData = { plantId = plantId, model = model }

    -- Remove from world and target
    RemovePlantProp(plantId)

    -- Create new prop attached to player's hand
    local ped = cache.ped
    carriedPlant = CreateObject(model, 0, 0, 0, true, true, true)
    SetEntityAsMissionEntity(carriedPlant, true, true)

    -- Attach to right hand bone
    local boneIndex = GetPedBoneIndex(ped, 57005) -- right hand
    AttachEntityToEntity(carriedPlant, ped, boneIndex, 0.15, 0.0, 0.1, -90.0, 0.0, 0.0, true, true, false, true, 1, true)

    -- Play carrying animation
    lib.requestAnimDict('anim@amb@clubhouse@tutorial@bkr_tut_ig3@')
    TaskPlayAnim(ped, 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', 'machinic_loop_mechandplayer', 6.0, -6.0, -1, 49, 0, false, false, false)

    Notify('You picked up the plant. Press [G] to place it down.', 'inform')

    -- Thread to monitor and handle placing down
    CreateThread(function()
        local currentPlant = carriedPlant
        local currentData = carriedPlantData

        -- Wait for G press or movement cancel
        while carriedPlant == currentPlant do
            Wait(0)
            if IsControlJustPressed(0, 58) then -- G key = INPUT_VEH_SELECT_WEAPON / Interaction
                -- Place down in front of player
                local ped2 = cache.ped
                local fwd = GetEntityForwardVector(ped2)
                local pCoords = GetEntityCoords(ped2)
                local newPos = vector3(pCoords.x + fwd.x * 1.5, pCoords.y + fwd.y * 1.5, pCoords.z)

                -- Detach and place
                DetachEntity(currentPlant, false, false)
                SetEntityCoords(currentPlant, newPos.x, newPos.y, newPos.z - 0.5)
                PlaceObjectOnGroundProperly(currentPlant)
                FreezeEntityPosition(currentPlant, true)

                -- Stop anim
                StopAnimTask(ped2, 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', 'machinic_loop_mechandplayer', 1.0)
                ClearPedTasks(ped2)

                -- Tell server to update the plant position
                TriggerServerEvent('zh-druglab:server:movePlant', currentData.plantId, newPos)

                -- Add target back
                local newTargetId = exports.ox_target:addLocalEntity(currentPlant, {
                    {
                        name = 'zh_check_' .. currentData.plantId,
                        label = 'Check Plant',
                        icon = 'fas fa-search',
                        distance = 3.0,
                        onSelect = function()
                            TriggerEvent('zh-druglab:client:checkPlant', currentData.plantId)
                        end,
                    },
                    {
                        name = 'zh_water_' .. currentData.plantId,
                        label = 'Water Plant',
                        icon = 'fas fa-tint',
                        distance = 2.0,
                        onSelect = function()
                            TriggerEvent('zh-druglab:client:waterPlant', currentData.plantId)
                        end,
                    },
                    {
                        name = 'zh_fertilize_' .. currentData.plantId,
                        label = 'Fertilize',
                        icon = 'fas fa-flask',
                        distance = 2.0,
                        onSelect = function()
                            TriggerEvent('zh-druglab:client:fertilizePlant', currentData.plantId)
                        end,
                    },
                    {
                        name = 'zh_carry_' .. currentData.plantId,
                        label = 'Pick Up Plant',
                        icon = 'fas fa-hand-holding',
                        distance = 2.0,
                        onSelect = function()
                            TriggerEvent('zh-druglab:client:carryPlant', currentData.plantId)
                        end,
                    },
                    {
                        name = 'zh_destroy_' .. currentData.plantId,
                        label = 'Destroy Plant',
                        icon = 'fas fa-trash',
                        distance = 2.0,
                        onSelect = function()
                            TriggerEvent('zh-druglab:client:destroyPlant', currentData.plantId)
                        end,
                    },
                })
                plantTargets[currentData.plantId] = newTargetId
                spawnedProps[currentData.plantId] = currentPlant

                carriedPlant = nil
                carriedPlantData = nil
                Notify('Plant placed down.', 'success')
                break
            end
        end
    end)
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
