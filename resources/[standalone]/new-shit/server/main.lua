-- ============================================
-- DRUG SYSTEM - Server Side
-- Plant management, growth loop, processing, selling
-- ============================================

-- Plant storage: [plantId] = { owner, coords, stage, water, temp, health, ... }
local Plants = {}
local PlantIdCounter = 0

-- ============================================
-- INVENTORY HELPERS (uses custom-inventory)
-- ============================================
local invResource = 'custom-inventory'

local function HasItem(source, itemName, amount)
    amount = amount or 1
    return exports[invResource]:HasItem(source, itemName, amount)
end

local function RemoveItem(source, itemName, amount)
    amount = amount or 1
    return exports[invResource]:RemoveItem(source, itemName, amount)
end

local function AddItem(source, itemName, amount)
    amount = amount or 1
    return exports[invResource]:AddItem(source, itemName, amount)
end

local function GetPlayerNameSafe(source)
    local name = GetPlayerName(source)
    return name or "Unknown"
end

local function GetPoliceCount()
    -- Replace with your job system if you have one
    return 0
end

-- ============================================
-- PLANT A SEED
-- ============================================
RegisterNetEvent('drugs:server:checkSeed', function(coords)
    local source = source

    -- Check seed item
    if not HasItem(source, Config.Weed.SeedItem, 1) then
        TriggerClientEvent('drugs:client:showNotification', source, "~r~You need a weed seed!")
        return
    end

    -- Count existing plants
    local plantCount = 0
    for _, plant in pairs(Plants) do
        if plant.owner == source then
            plantCount = plantCount + 1
        end
    end

    if plantCount >= Config.Weed.MaxPlants then
        TriggerClientEvent('drugs:client:showNotification', source, "~r~You can't plant more! Max: " .. Config.Weed.MaxPlants)
        return
    end

    -- Remove seed
    RemoveItem(source, Config.Weed.SeedItem, 1)

    -- Create plant
    PlantIdCounter = PlantIdCounter + 1
    local plantId = "plant_" .. PlantIdCounter

    Plants[plantId] = {
        id = plantId,
        owner = source,
        ownerName = GetPlayerNameSafe(source),
        coords = { x = coords.x, y = coords.y, z = coords.z },
        stage = 1,
        growthProgress = 0,
        water = 80,
        temperature = 72,
        health = 100,
        hasHeater = false,
        hasFan = false,
        plantedAt = os.time(),
        lastUpdate = os.time(),
    }

    TriggerClientEvent('drugs:client:plantSeed', source, plantId, coords)
end)

-- ============================================
-- WATER PLANT
-- ============================================
RegisterNetEvent('drugs:server:waterPlant', function(plantId)
    local source = source
    local plant = Plants[plantId]

    if not plant then return end

    -- Check watering can
    if not HasItem(source, Config.Weed.Water.wateringCanItem, 1) then
        -- Allow watering without item, or require it
        TriggerClientEvent('drugs:client:showNotification', source, "~r~You need a watering can!")
        return
    end

    plant.water = math.min(100, plant.water + Config.Weed.Water.waterAmountPerUse)
    plant.lastUpdate = os.time()

    TriggerClientEvent('drugs:client:updatePlant', source, plantId, {
        water = plant.water,
        temperature = plant.temperature,
        health = plant.health,
        stage = plant.stage,
        growthProgress = plant.growthProgress,
        hasHeater = plant.hasHeater,
        hasFan = plant.hasFan,
    })

    TriggerClientEvent('drugs:client:showNotification', source, "~b~Watered plant! (" .. math.floor(plant.water) .. "%)")
end)

-- ============================================
-- TEMPERATURE CONTROL
-- ============================================
RegisterNetEvent('drugs:server:toggleHeater', function(plantId)
    local source = source
    local plant = Plants[plantId]
    if not plant then return end

    if not plant.hasHeater then
        if not HasItem(source, Config.Weed.Temperature.heaterItem, 1) then
            TriggerClientEvent('drugs:client:showNotification', source, "~r~You need a space heater!")
            return
        end
        RemoveItem(source, Config.Weed.Temperature.heaterItem, 1)
        plant.hasHeater = true
        TriggerClientEvent('drugs:client:showNotification', source, "~o~Heater placed! Temperature will rise.")
    else
        plant.hasHeater = false
        AddItem(source, Config.Weed.Temperature.heaterItem, 1)
        TriggerClientEvent('drugs:client:showNotification', source, "~o~Heater removed.")
    end

    TriggerClientEvent('drugs:client:updatePlant', source, plantId, {
        water = plant.water,
        temperature = plant.temperature,
        health = plant.health,
        stage = plant.stage,
        growthProgress = plant.growthProgress,
        hasHeater = plant.hasHeater,
        hasFan = plant.hasFan,
    })
end)

RegisterNetEvent('drugs:server:toggleFan', function(plantId)
    local source = source
    local plant = Plants[plantId]
    if not plant then return end

    if not plant.hasFan then
        if not HasItem(source, Config.Weed.Temperature.fanItem, 1) then
            TriggerClientEvent('drugs:client:showNotification', source, "~r~You need a fan!")
            return
        end
        RemoveItem(source, Config.Weed.Temperature.fanItem, 1)
        plant.hasFan = true
        TriggerClientEvent('drugs:client:showNotification', source, "~b~Fan placed! Temperature will drop.")
    else
        plant.hasFan = false
        AddItem(source, Config.Weed.Temperature.fanItem, 1)
        TriggerClientEvent('drugs:client:showNotification', source, "~b~Fan removed.")
    end

    TriggerClientEvent('drugs:client:updatePlant', source, plantId, {
        water = plant.water,
        temperature = plant.temperature,
        health = plant.health,
        stage = plant.stage,
        growthProgress = plant.growthProgress,
        hasHeater = plant.hasHeater,
        hasFan = plant.hasFan,
    })
end)

-- ============================================
-- GROWTH LOOP (runs every minute)
-- ============================================
CreateThread(function()
    while true do
        Wait(60000) -- every minute

        local now = os.time()
        for plantId, plant in pairs(Plants) do
            if plant then
                local dt = (now - plant.lastUpdate) / 60  -- minutes passed

                -- Water drain
                plant.water = math.max(0, plant.water - (Config.Weed.Water.drainPerMinute * dt))

                -- Temperature drift
                local outsideTemp = 65 -- base outside temp
                local targetTemp = outsideTemp
                if plant.hasHeater then
                    targetTemp = targetTemp + Config.Weed.Temperature.heaterBoost * 10
                end
                if plant.hasFan then
                    targetTemp = targetTemp - Config.Weed.Temperature.fanReduction * 10
                end

                -- Drift toward target
                if plant.temperature < targetTemp then
                    plant.temperature = math.min(targetTemp, plant.temperature + Config.Weed.Temperature.heaterBoost * dt)
                elseif plant.temperature > targetTemp then
                    plant.temperature = math.max(targetTemp, plant.temperature - Config.Weed.Temperature.fanReduction * dt)
                end

                -- Health changes
                local tempConfig = Config.Weed.Temperature
                if plant.temperature < tempConfig.damageBelow or plant.temperature > tempConfig.damageAbove then
                    plant.health = math.max(0, plant.health - tempConfig.healthDamagePerMinute * dt)
                elseif plant.water <= 0 then
                    plant.health = math.max(0, plant.health - 3 * dt) -- lose health fast without water
                end

                -- Growth (only if alive and watered)
                if plant.health > 0 and plant.water > 10 and plant.stage < 3 then
                    local tempOk = plant.temperature >= tempConfig.idealMin and plant.temperature <= tempConfig.idealMax
                    local growthRate = tempOk and 1.0 or 0.3 -- grow slower in bad temp

                    local stageTime = Config.Weed.GrowthTime[plant.stage] or 600
                    local growthPerMinute = (100 / stageTime) * growthRate
                    plant.growthProgress = math.min(100, plant.growthProgress + growthPerMinute * dt)

                    -- Stage up
                    if plant.growthProgress >= 100 then
                        plant.stage = plant.stage + 1
                        plant.growthProgress = 0
                    end
                end

                plant.lastUpdate = now

                -- Send update to owner
                local playerId = tonumber(plant.owner)
                if playerId and GetPlayerPing(playerId) > 0 then
                    TriggerClientEvent('drugs:client:updatePlant', playerId, plantId, {
                        water = plant.water,
                        temperature = plant.temperature,
                        health = plant.health,
                        stage = plant.stage,
                        growthProgress = plant.growthProgress,
                        hasHeater = plant.hasHeater,
                        hasFan = plant.hasFan,
                    })
                end

                -- Remove dead plants
                if plant.health <= 0 then
                    Plants[plantId] = nil
                    local pid = tonumber(plant.owner)
                    if pid and GetPlayerPing(pid) > 0 then
                        TriggerClientEvent('drugs:client:updatePlant', pid, plantId, {
                            health = 0, stage = plant.stage,
                            water = plant.water, temperature = plant.temperature,
                            growthProgress = plant.growthProgress,
                            hasHeater = plant.hasHeater, hasFan = plant.hasFan,
                        })
                    end
                end
            end
        end
    end
end)

-- ============================================
-- HARVEST PLANT (after minigame)
-- ============================================
RegisterNetEvent('drugs:server:harvestPlant', function(plantId, quality)
    local source = source
    local plant = Plants[plantId]

    if not plant then return end
    if plant.stage < 3 then
        TriggerClientEvent('drugs:client:showNotification', source, "~r~This plant isn't ready yet!")
        return
    end

    -- Calculate yield based on health and minigame quality
    local healthMult = plant.health / 100
    local baseYield = Config.Weed.Harvest.minYield + math.random(0, Config.Weed.Harvest.maxYield - Config.Weed.Harvest.minYield)
    local finalYield = math.floor(baseYield * healthMult * quality)
    finalYield = math.max(1, finalYield)

    -- Give buds
    AddItem(source, Config.Weed.Harvest.item, finalYield)

    -- Chance to get seed back
    if math.random() < Config.Weed.Harvest.seedReturnChance then
        AddItem(source, Config.Weed.Harvest.seedItem, 1)
        TriggerClientEvent('drugs:client:showNotification', source, "~g~You found a seed!")
    end

    -- Remove plant
    Plants[plantId] = nil

    TriggerClientEvent('drugs:client:harvestResult', source, finalYield, quality)
end)

RegisterNetEvent('drugs:server:harvestFailed', function(plantId)
    local source = source
    local plant = Plants[plantId]

    if not plant then return end

    -- Still get a small amount even on failure
    local smallYield = math.random(1, 2)
    AddItem(source, Config.Weed.Harvest.item, smallYield)

    Plants[plantId] = nil
    TriggerClientEvent('drugs:client:minigameFail', source)
end)

-- ============================================
-- DRUG PROCESSING
-- ============================================
RegisterNetEvent('drugs:server:processDrug', function(recipeIndex)
    local source = source
    local recipe = Config.Processing[recipeIndex]

    if not recipe then
        TriggerClientEvent('drugs:client:processFailed', source, "Unknown recipe")
        return
    end

    -- Check input items
    if not HasItem(source, recipe.input.item, recipe.input.amount) then
        TriggerClientEvent('drugs:client:processFailed', source, "Not enough " .. Config.Items[recipe.input.item].label)
        return
    end

    -- Check required tools
    for _, req in ipairs(recipe.requires) do
        if not HasItem(source, req.item, req.amount) then
            TriggerClientEvent('drugs:client:processFailed', source, "Missing " .. Config.Items[req.item].label)
            return
        end
    end

    -- Remove items
    RemoveItem(source, recipe.input.item, recipe.input.amount)
    for _, req in ipairs(recipe.requires) do
        RemoveItem(source, req.item, req.amount)
    end

    -- Start processing animation
    TriggerClientEvent('drugs:client:startProcessing', source, recipeIndex)
end)

RegisterNetEvent('drugs:server:completeProcess', function(recipeIndex)
    local source = source
    local recipe = Config.Processing[recipeIndex]

    if not recipe then return end

    -- Give output
    AddItem(source, recipe.output.item, recipe.output.amount)
    TriggerClientEvent('drugs:client:processComplete', source, recipe.output.item, recipe.output.amount)
end)

-- ============================================
-- SELLING
-- ============================================
RegisterNetEvent('drugs:server:sellDrugs', function(dealerName)
    local source = source

    -- Find dealer
    local dealer = nil
    for _, d in ipairs(Config.Selling.Dealers) do
        if d.name == dealerName then
            dealer = d
            break
        end
    end

    if not dealer then return end

    -- Check police online for hard drugs
    local hardDrugs = { 'cocaine', 'meth' }
    for _, item in ipairs(dealer.buys) do
        if HasItem(source, item, 1) then
            local isHard = false
            for _, hd in ipairs(hardDrugs) do
                if item == hd then isHard = true break end
            end

            if isHard and GetPoliceCount() < Config.Selling.MinPoliceForHard then
                TriggerClientEvent('drugs:client:showNotification', source, "~r~Not enough heat in the city to move this product.")
                return
            end

            -- How many does player have
            local sellAmount = 1 -- sell 1 at a time for simplicity
            local price = dealer.prices[item] or 100

            RemoveItem(source, item, sellAmount)

            -- Add money - replace with your framework
            -- xPlayer.addMoney(price * sellAmount)
            print(("[Drugs] Player %s sold %sx %s for $%s"):format(source, sellAmount, item, price))

            TriggerClientEvent('drugs:client:showNotification', source, "~g~Sold for $" .. price)

            -- Police alert
            if math.random() < Config.Selling.PoliceAlertChance then
                -- Alert police
                -- TriggerClientEvent('drugs:client:policeAlert', -1, GetEntityCoords(GetPlayerPed(source)))
                print("[Drugs] Police alert triggered for deal by player " .. source)
            end

            return -- Only sell one item at a time
        end
    end

    TriggerClientEvent('drugs:client:showNotification', source, "~r~You don't have anything this dealer wants.")
end)

-- ============================================
-- USE DRUGS
-- ============================================
RegisterNetEvent('drugs:server:useDrug', function(drugType)
    local source = source

    if not HasItem(source, drugType, 1) then
        TriggerClientEvent('drugs:client:showNotification', source, "~r~You don't have that!")
        return
    end

    RemoveItem(source, drugType, 1)
    TriggerClientEvent('drugs:client:useDrug', source, drugType)
end)

-- ============================================
-- SYNC ON JOIN
-- ============================================
RegisterNetEvent('drugs:server:requestSync', function()
    local source = source
    local playerPlants = {}

    for plantId, plant in pairs(Plants) do
        if plant.owner == source then
            playerPlants[plantId] = {
                coords = plant.coords,
                stage = plant.stage,
                growthProgress = plant.growthProgress,
                water = plant.water,
                temperature = plant.temperature,
                health = plant.health,
                hasHeater = plant.hasHeater,
                hasFan = plant.hasFan,
            }
        end
    end

    TriggerClientEvent('drugs:client:syncPlants', source, playerPlants)
end)

-- ============================================
-- CLEANUP ON DISCONNECT
-- ============================================
AddEventHandler('playerDropped', function()
    local source = source
    -- Keep plants alive but owner is gone - they'll still grow
    -- Optionally remove dead owner plants:
    -- for plantId, plant in pairs(Plants) do
    --     if plant.owner == source then
    --         Plants[plantId] = nil
    --     end
    -- end
end)

-- ============================================
-- NOTIFICATION HELPER
-- ============================================
RegisterNetEvent('drugs:client:showNotification', function(msg)
    SetNotificationTextEntry("STRING")
    AddTextComponentSubstringPlayerName(msg)
    DrawNotification(false, false)
end)
