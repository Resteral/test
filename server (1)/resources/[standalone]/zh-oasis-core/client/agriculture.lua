-- OASIS_UNIFIED_CORE // AGRICULTURAL_INTERACTION
-- Synchronizes physical animation and neural skill checks for planting.

exports('useSeed', function(data, slot)
    local ped = PlayerPedId()
    
    -- 1. Tactical Animation: Pottery Stance
    lib.requestAnimDict("amb@world_human_gardener_plant@male@enter")
    TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@enter", "enter", 8.0, -8.0, -1, 1, 0, false, false, false)
    
    -- 2. Neural Minigame: Skill Check Manifest
    local success = lib.skillCheck({'easy', 'medium', 'easy'}, {'w', 'a', 's', 'd'})
    
    if success then
        if lib.progressBar({
            duration = 5000,
            label = 'Seating Seed in Soil Manifest...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, car = true }
        }) then
            ClearPedTasks(ped)
            local coords = GetEntityCoords(ped)
            -- Trigger server-side plant creation using the seed item name
            TriggerServerEvent('zh-agriculture:server:createPlant', data.name, coords)
            lib.notify({ title = 'PLANT_ESTABLISHED', description = 'Crop seed planted successfully.', type = 'success' })
        end
    else
        ClearPedTasks(ped)
        lib.notify({ title = 'SIGNAL_LOST', description = 'Seed corrupted during planting manifest.', type = 'error' })
    end
end)

exports('placeWeed', function(data, slot)
    local ped = PlayerPedId()
    local forward = GetEntityForwardVector(ped)
    local coords = GetEntityCoords(ped) + forward * 1.0
    local heading = GetEntityHeading(ped)
    
    lib.requestAnimDict("amb@world_human_gardener_plant@male@enter")
    TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@enter", "enter", 8.0, -8.0, -1, 1, 0, false, false, false)
    
    if lib.progressBar({
        duration = 3000,
        label = 'Planting Seedling...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true }
    }) then
        ClearPedTasks(ped)
        -- Delegate to new-shit to spawn the persistent prop
        TriggerServerEvent('new-shit:server:placeProp', 'weed_stage1', {x=coords.x, y=coords.y, z=coords.z}, heading, 'world')
    else
        ClearPedTasks(ped)
    end
end)

-- Visual Sync: Rendering Plants from the Database
RegisterNetEvent('zh-agriculture:client:syncPlants', function(plants)
    -- Logic to spawn plant props (prop_weed_01 etc) would go here
    print("AGRICULTURAL_SYNC: " .. #plants .. " biological entities detected.")
end)

exports('useAnimal', function(data, slot)
    local ped = PlayerPedId()
    
    -- Extract animal type from item name (e.g. 'cow_entity' -> 'cow')
    local animalType = string.gsub(data.name, "_entity", "")
    
    if lib.progressBar({
        duration = 3000,
        label = 'Deploying Livestock...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true },
        anim = { dict = "pickup_object", clip = "putdown_low" }
    }) then
        local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.5, 0.0)
        TriggerServerEvent('zh-agriculture:server:placeAnimal', animalType, coords)
    end
end)

-- Farmer's Market Buyer (Sells to Businesses)
CreateThread(function()
    exports.ox_target:addModel(`cs_old_man2`, {
        {
            name = 'sell_crops',
            icon = 'fas fa-wheat-awn',
            label = 'Sell Harvest to Local Businesses',
            onSelect = function()
                local options = {
                    { title = 'Sell Tomatoes', serverEvent = 'zh-agriculture:server:sellHarvest', args = 'tomato' },
                    { title = 'Sell Corn', serverEvent = 'zh-agriculture:server:sellHarvest', args = 'corn' },
                    { title = 'Sell Milk', serverEvent = 'zh-agriculture:server:sellHarvest', args = 'farm_milk' },
                    { title = 'Sell Eggs', serverEvent = 'zh-agriculture:server:sellHarvest', args = 'farm_egg' },
                    { title = 'Sell Raw Beef', serverEvent = 'zh-agriculture:server:sellHarvest', args = 'raw_beef' },
                    { title = 'Sell Raw Chicken', serverEvent = 'zh-agriculture:server:sellHarvest', args = 'raw_chicken' }
                }
                lib.registerContext({
                    id = 'farmers_market_sell',
                    title = 'Commercial Supply Market',
                    options = options
                })
                lib.showContext('farmers_market_sell')
            end
        }
    })

    -- Animal Slaughtering Logic
    exports.ox_target:addModel({'a_c_cow', 'a_c_hen'}, {
        {
            name = 'slaughter_animal',
            icon = 'fas fa-drumstick-bite',
            label = 'Slaughter Livestock',
            distance = 2.0,
            canInteract = function(entity, distance, coords, name, bone)
                local currentWeapon = GetSelectedPedWeapon(PlayerPedId())
                return currentWeapon == `WEAPON_HATCHET` or currentWeapon == `WEAPON_BATTLEAXE`
            end,
            onSelect = function(data)
                local ped = PlayerPedId()
                local model = GetEntityModel(data.entity)
                
                lib.progressCircle({
                    duration = 5000,
                    position = 'bottom',
                    useWhileDead = false,
                    canCancel = true,
                    disable = { move = true, combat = true },
                    anim = { dict = 'amb@medic@standing@kneel@base', clip = 'base' },
                    label = 'Harvesting Meat...'
                })
                
                -- Determine type
                local animalType = "chicken"
                if model == `a_c_cow` then animalType = "cow" end

                -- Trigger Server
                TriggerServerEvent('zh-agriculture:server:slaughterAnimal', animalType)
                
                -- Delete the entity
                SetEntityAsMissionEntity(data.entity, true, true)
                DeleteEntity(data.entity)
            end
        }
    })
end)
