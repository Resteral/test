-- ============================================================================
-- ZH-DRUGLAB: Client Planter Box System
-- Place planter boxes in the world, plant seeds inside them via ox_target
-- ============================================================================

local myPlanterBoxes = {}     -- entity handle -> { coords }
local planterTargets = {}     -- entity handle -> target ID

-- Global list so growing.lua can find placed planters
PlantedBoxes = PlantedBoxes or {}

-- Export so other files can check for nearby planters
function GetNearbyPlanter(maxDist)
    local ped = cache.ped
    local pedCoords = GetEntityCoords(ped)
    local closest = nil
    local closestDist = maxDist or 3.0

    for _, entity in ipairs(PlantedBoxes) do
        if DoesEntityExist(entity) then
            local dist = #(pedCoords - GetEntityCoords(entity))
            if dist < closestDist then
                closestDist = dist
                closest = entity
            end
        end
    end

    return closest, closestDist
end

-- ============================================================================
-- PLACE PLANTER BOX (triggered by using plant_box item)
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

    -- Load the model properly
    local modelName = Config.PlanterBox.model or 'prop_pot_plant_01a'
    local model = GetHashKey(modelName)

    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 50 do
        Wait(100)
        timeout = timeout + 1
    end

    if not HasModelLoaded(model) then
        Notify('Failed to load planter model!', 'error')
        return
    end

    -- Create the object
    local box = CreateObject(model, placePos.x, placePos.y, placePos.z - 0.5, true, true, false)

    if not box or box == 0 then
        Notify('Failed to place planter box!', 'error')
        SetModelAsNoLongerNeeded(model)
        return
    end

    -- Place it on the ground properly
    PlaceObjectOnGroundProperly(box)
    FreezeEntityPosition(box, true)
    SetEntityHeading(box, heading)
    SetEntityAsMissionEntity(box, true, true)
    SetModelAsNoLongerNeeded(model)

    -- ox_inventory removes the item via consume=1 in items.lua

    myPlanterBoxes[box] = {
        coords = GetEntityCoords(box),
    }

    -- Add to global list so seeds can find this planter
    PlantedBoxes[#PlantedBoxes + 1] = box

    -- Add ox_target interactions to this planter box
    local targetId = exports.ox_target:addLocalEntity(box, {
        {
            name = 'zh_planter_plant_' .. box,
            label = 'Plant Seed',
            icon = 'fas fa-seedling',
            distance = 2.5,
            onSelect = function()
                -- Show a menu to pick which seed to plant
                local options = {}
                for drugType, drugConfig in pairs(Config.DrugTypes) do
                    if drugConfig.seedItem then
                        local seedCount = exports.ox_inventory:Search('count', drugConfig.seedItem)
                        options[#options + 1] = {
                            title = drugConfig.label .. ' Seed',
                            description = string.format('You have: %d seeds', seedCount or 0),
                            icon = 'seedling',
                            disabled = (seedCount or 0) < 1,
                            onSelect = function()
                                TriggerEvent('zh-druglab:client:useSeedAtPlanter', drugType, box)
                            end,
                        }
                    end
                end

                if #options == 0 then
                    Notify('You don\'t have any seeds to plant!', 'error')
                    return
                end

                lib.registerContext({
                    id = 'zh_planter_menu',
                    title = 'Plant Seed in Planter',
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
                -- Remove the planter box
                if planterTargets[box] then
                    exports.ox_target:removeLocalEntity(box, planterTargets[box])
                    planterTargets[box] = nil
                end
                if DoesEntityExist(box) then
                    DeleteEntity(box)
                end
                myPlanterBoxes[box] = nil
                -- Remove from global list
                for i, e in ipairs(PlantedBoxes) do
                    if e == box then
                        table.remove(PlantedBoxes, i)
                        break
                    end
                end
                -- Give item back
                TriggerServerEvent('zh-druglab:server:planterPickedUp')
                Notify('Planter box picked up', 'inform')
            end,
        },
    })

    planterTargets[box] = targetId

    Notify('Planter box placed! Look at it and interact to plant seeds.', 'success')
end)

-- ============================================================================
-- PLANT SEED AT PLANTER BOX
-- Same as useSeed but the plant position is the planter box location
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

    -- Get the planter box position as the plant position
    local plantPos
    if planterEntity and DoesEntityExist(planterEntity) then
        plantPos = GetEntityCoords(planterEntity)
    else
        Notify('Planter box not found!', 'error')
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

    -- Send to server with the planter box position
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
