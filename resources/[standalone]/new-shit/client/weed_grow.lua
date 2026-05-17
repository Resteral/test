-- ============================================
-- WEED GROWING - Client Side
-- Handles planting, growth, watering, temperature
-- ============================================
ActivePlants = ActivePlants or {}

local isPlanting = false

-- ============================================
-- PLANT A SEED
-- ============================================
RegisterCommand('plantweed', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    -- Check if player has seeds
    TriggerServerEvent('drugs:server:checkSeed', coords)
end, false)

-- Receive plant from server after validation
RegisterNetEvent('drugs:client:plantSeed', function(plantId, coords)
    if isPlanting then return end
    isPlanting = true

    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_GARDENER_PLANT", 0, true)
    Wait(3000)
    ClearPedTasks(ped)

    -- Request model
    local modelHash = GetHashKey(Config.Weed.Models[1])
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        Wait(100)
    end

    -- Spawn plant
    local plant = CreateObject(modelHash, coords.x, coords.y, coords.z - 1.0, false, false, false)
    PlaceObjectOnGroundProperly(plant)
    FreezeEntityPosition(plant, true)

    ActivePlants[plantId] = {
        entity = plant,
        coords = GetEntityCoords(plant),
        stage = 1,
        growthProgress = 0,
        water = 80,
        temperature = 72,
        health = 100,
        hasHeater = false,
        hasFan = false,
    }

    SetModelAsNoLongerNeeded(modelHash)
    isPlanting = false
end)

-- ============================================
-- WATER PLANT
-- ============================================
local function WaterPlant(plantId)
    local plant = ActivePlants[plantId]
    if not plant then return end

    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_GARDENER_PLANT", 0, true)
    Wait(2000)
    ClearPedTasks(ped)

    TriggerServerEvent('drugs:server:waterPlant', plantId)
end

-- ============================================
-- TEMPERATURE CONTROL
-- ============================================
local function ToggleHeater(plantId)
    TriggerServerEvent('drugs:server:toggleHeater', plantId)
end

local function ToggleFan(plantId)
    TriggerServerEvent('drugs:server:toggleFan', plantId)
end

-- ============================================
-- INTERACTION LOOP (E to water, R for temp)
-- ============================================
CreateThread(function()
    while true do
        local sleep = 500
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)

        for plantId, plant in pairs(ActivePlants) do
            if plant and plant.entity and DoesEntityExist(plant.entity) then
                local dist = #(pCoords - plant.coords)
                if dist < 2.5 then
                    sleep = 0

                    -- E = Water
                    if IsControlJustPressed(0, 51) then -- INPUT_CONTEXT (E)
                        if plant.water < 100 then
                            WaterPlant(plantId)
                        else
                            ShowNotification("~g~Plant is fully watered!")
                        end
                    end

                    -- R = Temp control menu
                    if IsControlJustPressed(0, 191) then -- INPUT_FRONTEND_RRIGHT (R)
                        OpenTempControl(plantId)
                    end

                    -- Harvest if ready
                    if plant.stage >= 3 and IsControlJustPressed(0, 51) then
                        TriggerMinigame(plantId)
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

-- Simple temp control dialog
function OpenTempControl(plantId)
    local plant = ActivePlants[plantId]
    if not plant then return end

    -- Toggle heater/fan
    local options = {}
    if not plant.hasHeater then
        table.insert(options, "Place Heater (+temp)")
    else
        table.insert(options, "Remove Heater")
    end
    if not plant.hasFan then
        table.insert(options, "Place Fan (-temp)")
    else
        table.insert(options, "Remove Fan")
    end
    table.insert(options, "Cancel")

    -- Use simple notification-based selection for now
    ShowNotification("~b~Temperature: " .. math.floor(plant.temperature) .. "F")
    ShowNotification("~y~1 = Toggle Heater  |  2 = Toggle Fan")

    -- Listen for key press
    CreateThread(function()
        local timeout = 5000
        local start = GetGameTimer()
        while GetGameTimer() - start < timeout do
            if IsControlJustPressed(0, 157) then -- 1 key
                ToggleHeater(plantId)
                return
            elseif IsControlJustPressed(0, 158) then -- 2 key
                ToggleFan(plantId)
                return
            end
            Wait(0)
        end
    end)
end

-- ============================================
-- GROWTH STAGE UPDATE
-- ============================================
RegisterNetEvent('drugs:client:updatePlant', function(plantId, data)
    local plant = ActivePlants[plantId]
    if not plant then return end

    -- Update values
    plant.water = data.water
    plant.temperature = data.temperature
    plant.health = data.health
    plant.growthProgress = data.growthProgress
    plant.hasHeater = data.hasHeater
    plant.hasFan = data.hasFan

    -- Check if stage changed
    if data.stage ~= plant.stage then
        local oldStage = plant.stage
        plant.stage = data.stage

        -- Swap model
        local modelHash = GetHashKey(Config.Weed.Models[data.stage])
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Wait(100)
        end

        local coords = plant.coords
        DeleteEntity(plant.entity)

        local newEntity = CreateObject(modelHash, coords.x, coords.y, coords.z - 0.5, false, false, false)
        PlaceObjectOnGroundProperly(newEntity)
        FreezeEntityPosition(newEntity, true)

        plant.entity = newEntity
        plant.coords = GetEntityCoords(newEntity)
        SetModelAsNoLongerNeeded(modelHash)

        local stageNames = { [1] = "Seedling", [2] = "Vegetative", [3] = "Flowering" }
        ShowNotification("~g~Plant is now " .. (stageNames[data.stage] or "Growing") .. "!")
    end

    -- Check if dead
    if data.health <= 0 then
        ShowNotification("~r~Your plant died!")
        if plant.entity and DoesEntityExist(plant.entity) then
            DeleteEntity(plant.entity)
        end
        ActivePlants[plantId] = nil
    end
end)

-- ============================================
-- SYNC PLANTS ON JOIN
-- ============================================
RegisterNetEvent('drugs:client:syncPlants', function(plants)
    ActivePlants = {}

    for plantId, data in pairs(plants) do
        local modelHash = GetHashKey(Config.Weed.Models[data.stage])
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Wait(100)
        end

        local plant = CreateObject(modelHash, data.coords.x, data.coords.y, data.coords.z - 1.0, false, false, false)
        PlaceObjectOnGroundProperly(plant)
        FreezeEntityPosition(plant, true)

        ActivePlants[plantId] = {
            entity = plant,
            coords = GetEntityCoords(plant),
            stage = data.stage,
            growthProgress = data.growthProgress,
            water = data.water,
            temperature = data.temperature,
            health = data.health,
            hasHeater = data.hasHeater,
            hasFan = data.hasFan,
        }

        SetModelAsNoLongerNeeded(modelHash)
    end
end)

-- ============================================
-- HARVEST RESULT
-- ============================================
RegisterNetEvent('drugs:client:harvestResult', function(amount, quality)
    local qualityLabel = quality >= 1.3 and "~g~Premium" or quality >= 1.0 and "~y~Good" or "~r~Low Quality"
    ShowNotification(qualityLabel .. " ~w~Harvest! Got ~g~" .. amount .. "x Weed Buds~w~!")
end)

RegisterNetEvent('drugs:client:minigameFail', function()
    ShowNotification("~r~You fumbled the buds and lost some!")
end)

-- ============================================
-- NOTIFICATION HELPER
-- ============================================
function ShowNotification(msg)
    SetNotificationTextEntry("STRING")
    AddTextComponentSubstringPlayerName(msg)
    DrawNotification(false, false)
end

-- ============================================
-- CLEANUP ON RESOURCE STOP
-- ============================================
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for _, plant in pairs(ActivePlants) do
        if plant.entity and DoesEntityExist(plant.entity) then
            DeleteEntity(plant.entity)
        end
    end
    ActivePlants = {}
end)

-- Request plant sync on load
CreateThread(function()
    Wait(2000)
    TriggerServerEvent('drugs:server:requestSync')
end)
