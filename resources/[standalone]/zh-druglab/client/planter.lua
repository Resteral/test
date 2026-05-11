-- ============================================================================
-- ZH-DRUGLAB: Client Planter Box System
-- Place soil mounds, plant up to 3 seeds in each
-- ============================================================================

local myPlanterBoxes = {}     -- entity handle -> { coords }
local planterTargets = {}     -- entity handle -> target ID

-- Global list so growing.lua can find placed planters
PlantedBoxes = PlantedBoxes or {}

-- Count how many plants exist near a position
function CountPlantsNear(pos, radius)
    local count = 0
    if spawnedProps then
        for _, prop in pairs(spawnedProps) do
            if DoesEntityExist(prop) then
                local dist = #(pos - GetEntityCoords(prop))
                if dist < (radius or 1.5) then
                    count = count + 1
                end
            end
        end
    end
    return count
end

-- Get next available plant offset for a mound
function GetNextPlantOffset(moundPos)
    local maxPlants = Config.PlanterBox.maxPlantsPerBox or 3
    local offsets = Config.PlantOffsets or {
        vector3(-0.35, 0.0, 0.0),
        vector3(0.18, 0.30, 0.0),
        vector3(0.18, -0.30, 0.0),
    }

    local usedCount = CountPlantsNear(moundPos, 1.5)
    if usedCount >= maxPlants then
        return nil
    end

    local idx = usedCount + 1
    if idx > #offsets then idx = #offsets end
    return offsets[idx]
end

-- Simple model loader (inline, no dependency on main.lua)
local function RequestAndLoadModel(name)
    local hash = GetHashKey(name)
    RequestModel(hash)
    local t = 0
    while not HasModelLoaded(hash) and t < 50 do
        Wait(100)
        t = t + 1
    end
    return hash, HasModelLoaded(hash)
end

-- ============================================================================
-- PLACE SOIL MOUND (triggered by using plant_box item)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:placePlanterBox', function()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    if IsPedInAnyVehicle(ped, false) then
        Notify('You can\'t place this in a vehicle!', 'error')
        return
    end

    -- Place in front of player
    local forward = GetEntityForwardVector(ped)
    local placePos = vector3(
        coords.x + forward.x * (Config.PlanterBox.placeDistance or 2.0),
        coords.y + forward.y * (Config.PlanterBox.placeDistance or 2.0),
        coords.z
    )

    -- Try main model
    local modelName = Config.PlanterBox.model or 'prop_flowerpot_01a'
    local model, loaded = RequestAndLoadModel(modelName)

    -- Try fallback
    if not loaded then
        local fallback = Config.PlanterBox.fallbackModel or 'prop_plant_int_01a'
        model, loaded = RequestAndLoadModel(fallback)
    end

    if not loaded then
        Notify('Failed to load planter model!', 'error')
        return
    end

    -- Create the soil mound
    local box = CreateObject(model, placePos.x, placePos.y, placePos.z - 0.5, true, true, false)

    if not box or box == 0 then
        Notify('Failed to place soil!', 'error')
        SetModelAsNoLongerNeeded(model)
        return
    end

    PlaceObjectOnGroundProperly(box)
    FreezeEntityPosition(box, true)
    SetEntityHeading(box, heading)
    SetEntityAsMissionEntity(box, true, true)
    SetModelAsNoLongerNeeded(model)

    local boxCoords = GetEntityCoords(box)
    myPlanterBoxes[box] = { coords = boxCoords }
    PlantedBoxes[#PlantedBoxes + 1] = box

    -- Add ox_target interactions
    local maxPlants = Config.PlanterBox.maxPlantsPerBox or 3
    local targetId = exports.ox_target:addLocalEntity(box, {
        {
            name = 'zh_planter_plant_' .. box,
            label = 'Plant Seed (0/' .. maxPlants .. ')',
            icon = 'fas fa-seedling',
            distance = 2.5,
            onSelect = function()
                local currentCount = CountPlantsNear(boxCoords, 1.5)
                if currentCount >= maxPlants then
                    Notify('This soil is full! (' .. maxPlants .. '/' .. maxPlants .. ')', 'error')
                    return
                end

                local options = {}
                for drugType, drugConfig in pairs(Config.DrugTypes) do
                    if drugConfig.seedItem then
                        local seedCount = exports.ox_inventory:Search('count', drugConfig.seedItem)
                        options[#options + 1] = {
                            title = drugConfig.label .. ' Seed',
                            description = string.format('Seeds: %d | Slots: %d/%d', seedCount or 0, currentCount, maxPlants),
                            icon = 'seedling',
                            disabled = (seedCount or 0) < 1,
                            onSelect = function()
                                TriggerEvent('zh-druglab:client:useSeedAtPlanter', drugType, box)
                            end,
                        }
                    end
                end

                if #options == 0 then
                    Notify('You don\'t have any seeds!', 'error')
                    return
                end

                lib.registerContext({
                    id = 'zh_planter_menu',
                    title = 'Plant Seed (' .. currentCount .. '/' .. maxPlants .. ')',
                    options = options,
                })
                lib.showContext('zh_planter_menu')
            end,
        },
        {
            name = 'zh_planter_pickup_' .. box,
            label = 'Pick Up Planter',
            icon = 'fas fa-hand-holding',
            distance = 2.5,
            onSelect = function()
                local plantCount = CountPlantsNear(boxCoords, 1.5)
                if plantCount > 0 then
                    Notify('Remove the plants first! (' .. plantCount .. ' growing)', 'error')
                    return
                end

                if planterTargets[box] then
                    exports.ox_target:removeLocalEntity(box, planterTargets[box])
                    planterTargets[box] = nil
                end
                if DoesEntityExist(box) then
                    DeleteEntity(box)
                end
                myPlanterBoxes[box] = nil
                for i, e in ipairs(PlantedBoxes) do
                    if e == box then
                        table.remove(PlantedBoxes, i)
                        break
                    end
                end
                TriggerServerEvent('zh-druglab:server:planterPickedUp')
                Notify('Planter picked up.', 'inform')
            end,
        },
    })

    planterTargets[box] = targetId
    Notify('Planter placed! Look at it to plant seeds (up to ' .. maxPlants .. ').', 'success')
end)

-- ============================================================================
-- PLANT SEED AT PLANTER (with offset for multi-plant support)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:useSeedAtPlanter', function(drugType, planterEntity)
    local drugConfig = Config.DrugTypes[drugType]
    if not drugConfig then
        Notify('Invalid seed type', 'error')
        return
    end

    local ped = cache.ped
    if IsPedInAnyVehicle(ped, false) then
        Notify('You can\'t plant seeds in a vehicle!', 'error')
        return
    end

    if not planterEntity or not DoesEntityExist(planterEntity) then
        Notify('Planter not found!', 'error')
        return
    end

    local moundPos = GetEntityCoords(planterEntity)
    local maxPlants = Config.PlanterBox.maxPlantsPerBox or 3
    local currentCount = CountPlantsNear(moundPos, 1.5)

    if currentCount >= maxPlants then
        Notify('This planter is full! (' .. maxPlants .. '/' .. maxPlants .. ')', 'error')
        return
    end

    -- Get offset position for the new plant
    local offset = GetNextPlantOffset(moundPos)
    if not offset then
        Notify('No room left!', 'error')
        return
    end

    local plantPos = vector3(moundPos.x + offset.x, moundPos.y + offset.y, moundPos.z + offset.z)

    -- Planting animation
    local success = DoProgressBar('Planting ' .. drugConfig.label .. ' seed...', Config.Anims.planting.duration, Config.Anims.planting)
    if not success then
        Notify('Planting cancelled', 'error')
        return
    end

    -- Growing minigame
    if Config.GrowMinigame and Config.GrowMinigame.enabled then
        local gameResult = StartGrowMinigame('planting')
        if not gameResult then
            Notify('Failed to plant properly!', 'error')
            return
        end
    end

    PlayConfigSound(Config.Sounds.plantSeed)
    TriggerServerEvent('zh-druglab:server:plantSeed', drugType, plantPos)
end)

-- ============================================================================
-- CLEANUP ON RESOURCE STOP
-- ============================================================================

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for box, _ in pairs(myPlanterBoxes) do
        if planterTargets[box] then
            exports.ox_target:removeLocalEntity(box, planterTargets[box])
        end
        if DoesEntityExist(box) then
            DeleteEntity(box)
        end
    end
    myPlanterBoxes = {}
    planterTargets = {}
    PlantedBoxes = {}
end)
