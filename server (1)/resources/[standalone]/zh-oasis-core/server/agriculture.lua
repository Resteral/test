-- OASIS_UNIFIED_CORE // AGRICULTURAL_SERVER_LOGIC
-- Manages the persistence and growth manifest of clandestine assets.

RegisterServerEvent('zh-agriculture:server:createPlant', function(type, coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    MySQL.insert.await('INSERT INTO zh_agricultural_plants (citizenid, plant_type, coords) VALUES (?, ?, ?)', {
        player.PlayerData.citizenid,
        type,
        json.encode({x = coords.x, y = coords.y, z = coords.z})
    })

    exports.ox_inventory:RemoveItem(src, type, 1)
    lib.notify(src, { title = 'GROWTH_INITIATED', description = 'Seed planted successfully.', type = 'inform' })
end)

RegisterServerEvent('zh-agriculture:server:placeAnimal', function(animalType, coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    
    local cid = player.PlayerData.citizenid
    local currentCount = MySQL.scalar.await('SELECT COUNT(*) FROM zh_agricultural_animals WHERE citizenid = ? AND animal_type = ?', {cid, animalType})
    
    if animalType == 'cow' and currentCount >= 2 then
        lib.notify(src, { title = 'LIVESTOCK LIMIT', description = 'You can only manage 2 cows at a time.', type = 'error' })
        return
    elseif animalType == 'chicken' and currentCount >= 3 then
        lib.notify(src, { title = 'LIVESTOCK LIMIT', description = 'You can only manage 3 chickens at a time.', type = 'error' })
        return
    end

    MySQL.insert.await('INSERT INTO zh_agricultural_animals (citizenid, animal_type, coords) VALUES (?, ?, ?)', {
        cid,
        animalType,
        json.encode({x = coords.x, y = coords.y, z = coords.z})
    })

    exports.ox_inventory:RemoveItem(src, animalType .. '_entity', 1)
    lib.notify(src, { title = 'LIVESTOCK SECURED', description = animalType:upper() .. ' placed in the field.', type = 'success' })
end)

AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS zh_agricultural_animals (
            id INT AUTO_INCREMENT PRIMARY KEY,
            citizenid VARCHAR(50),
            animal_type VARCHAR(50),
            coords TEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
    ]])
end)

-- Background Growth Tick: Every 10 Minutes
Citizen.CreateThread(function()
    while true do
        Wait(600000) 
        local plants = MySQL.query.await('SELECT * FROM zh_agricultural_plants')
        
        for _, plant in ipairs(plants) do
            if plant.water_level > 0 and plant.growth_level < 100.0 then
                local newGrowth = plant.growth_level + 5.0
                local newWater = plant.water_level - 10.0
                
                MySQL.update.await('UPDATE zh_agricultural_plants SET growth_level = ?, water_level = ?, last_tick = CURRENT_TIMESTAMP WHERE id = ?', {
                    newGrowth, newWater, plant.id
                })
            end
        end
    end
end)

RegisterServerEvent('zh-agriculture:server:sellHarvest', function(itemType)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local count = exports.ox_inventory:Search(src, 'count', itemType)
    if count > 0 then
        local prices = {
            ['tomato'] = 25,
            ['corn'] = 30,
            ['farm_milk'] = 40,
            ['farm_egg'] = 15,
            ['raw_beef'] = 120,
            ['raw_chicken'] = 80
        }
        
        local price = prices[itemType] or 10
        local totalPayout = count * price
        
        exports.ox_inventory:RemoveItem(src, itemType, count)
        player.Functions.AddMoney('bank', totalPayout, "Business Wholesale Supply")
        
        lib.notify(src, { title = 'WHOLESALE COMPLETE', description = 'You supplied local businesses and earned $' .. totalPayout, type = 'success' })
    else
        lib.notify(src, { title = 'INVENTORY EMPTY', description = 'You have no ' .. itemType .. ' to sell.', type = 'error' })
    end
end)

RegisterServerEvent('zh-agriculture:server:slaughterAnimal', function(animalType)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    
    local itemToGive = 'raw_chicken'
    local amount = math.random(1, 2)
    
    if animalType == 'cow' then
        itemToGive = 'raw_beef'
        amount = math.random(2, 4)
    end
    
    exports.ox_inventory:AddItem(src, itemToGive, amount)
    lib.notify(src, { title = 'HARVEST COMPLETE', description = 'You butchered the animal and received meat.', type = 'success' })
end)
