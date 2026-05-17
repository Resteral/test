local clothingItems = {
    'clothing_top',
    'clothing_pants',
    'clothing_shoes',
    'clothing_mask',
    'clothing_hat',
    'clothing_glasses'
}

-- Default Pocket Stats
local defaultWeight = 10000 -- 10kg
local backpackWeight = 30000 -- 30kg

CreateThread(function()
    while GetResourceState('ox_inventory') ~= 'started' do
        Wait(500)
    end
    Wait(500)

    for _, itemName in ipairs(clothingItems) do
        exports.ox_inventory:registerHook('usingItem', function(payload)
            if payload.itemName == itemName then
                TriggerClientEvent('zh-clothing:client:useClothing', payload.source, payload.metadata, payload.itemName)
                return false 
            end
        end)
    end

    -- Backpack Logic
    exports.ox_inventory:registerHook('usingItem', function(payload)
        if payload.itemName == 'backpack' then
            local src = payload.source
            local player = exports.qbx_core:GetPlayer(src)
            
            -- Toggle Logic (simplified for simulation)
            local currentWeight = exports.ox_inventory:GetMaxWeight(src)
            
            if currentWeight <= defaultWeight then
                exports.ox_inventory:SetMaxWeight(src, backpackWeight)
                TriggerClientEvent('zh-clothing:client:useBackpack', src, true)
            else
                exports.ox_inventory:SetMaxWeight(src, defaultWeight)
                TriggerClientEvent('zh-clothing:client:useBackpack', src, false)
            end
            
            return false -- Don't consume
        end
    end)
end)

-- Initial Login Logic
AddEventHandler('qbx_core:server:onPlayerLoaded', function(src)
    exports.ox_inventory:SetMaxWeight(src, defaultWeight)
end)

RegisterNetEvent('zh-clothing:server:createItem', function(itemName, drawable, texture, label)
    local src = source
    local price = math.random(50, 500)
    local isLuxury = false
    if drawable > 50 or math.random(1, 10) > 8 then
        price = math.random(5000, 25000)
        isLuxury = true
    end

    local metadata = {
        drawable = drawable,
        texture = texture,
        label = (isLuxury and "💎 " or "") .. label,
        price = price,
        quality = isLuxury and "Luxury" or "Standard",
        description = ("Quality: %s\nValue: $%s\nDrawable: %s"):format(isLuxury and "Luxury" or "Standard", price, drawable)
    }
    
    exports.ox_inventory:AddItem(src, itemName, 1, metadata)
end)

-- ── Server Dumpster Sifting Loot Table & Generator ─────────────────
local trashLootChance = 45 -- 45% chance to find a piece of discarded clothes
local trashLootItems = {
    { item = 'clothing_top', label = 'Smelly Discarded Jacket', drawables = {5, 12, 14, 25, 41} },
    { item = 'clothing_pants', label = 'Ripped Cargo Pants', drawables = {5, 10, 12, 22, 38} },
    { item = 'clothing_shoes', label = 'Worn-out Sneakers', drawables = {5, 12, 34} },
    { item = 'clothing_mask', label = 'Dirty Face Bandana', drawables = {5, 12, 14} },
    { item = 'clothing_hat', label = 'Faded Beanie Hat', drawables = {5, 12} },
    { item = 'clothing_glasses', label = 'Scratched Aviators', drawables = {1, 5, 8} }
}

RegisterNetEvent('zh-clothing:server:searchTrashClothes', function()
    local src = source
    local roll = math.random(1, 100)
    
    if roll > trashLootChance then
        TriggerClientEvent('ox_lib:notify', src, { title = 'NOTHING FOUND', description = 'You sieved through, but only found empty containers.', type = 'error' })
        return
    end

    -- Pull random piece and values
    local loot = trashLootItems[math.random(1, #trashLootItems)]
    local drawable = loot.drawables[math.random(1, #loot.drawables)]
    local texture = math.random(0, 3)

    -- 8% chance to roll a high-end luxury piece!
    local isLuxury = math.random(1, 100) <= 8
    local label = loot.label
    local price = math.random(5, 20)
    
    if isLuxury then
        label = "💎 Luxury " .. loot.label:gsub("Smelly ", ""):gsub("Ripped ", ""):gsub("Worn-out ", ""):gsub("Dirty ", ""):gsub("Faded ", ""):gsub("Scratched ", "")
        price = math.random(800, 2500)
    end

    local metadata = {
        drawable = drawable,
        texture = texture,
        label = label,
        price = price,
        quality = isLuxury and "Luxury" or "Discarded",
        description = ("Quality: %s\nResale Value: $%s\nDrawable ID: %s\nRecovered from urban trash. Double click to wear."):format(isLuxury and "Luxury" or "Discarded", price, drawable)
    }

    exports.ox_inventory:AddItem(src, loot.item, 1, metadata)
    TriggerClientEvent('ox_lib:notify', src, { title = 'CLOTHES FOUND!', description = 'You retrieved a ' .. label .. ' from the garbage!', type = 'success' })
end)
