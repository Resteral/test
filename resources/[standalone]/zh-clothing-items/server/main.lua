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
