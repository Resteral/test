-- ZH Tactical Backpacks: Server Operations
local activeBackpacks = {}

-- Register the backpack stashes
exports.ox_inventory:RegisterStash('backpack_', 'Tactical Backpack', 30, 50000)

-- Handle physical object usage
local function createThrowable(itemName, propModel, stashSize, stashWeight)
    exports.qbx_core:CreateUseableItem(itemName, function(source, item)
        local src = source
        local containerId = item.metadata.containerId
        
        if not containerId then
            containerId = 'obj_' .. math.random(111111, 999999)
            exports.ox_inventory:SetMetadata(src, item.slot, { containerId = containerId })
        end

        if stashSize then
            exports.ox_inventory:RegisterStash(containerId, item.label, stashSize, stashWeight)
            exports.ox_inventory:forceOpenInventory(src, 'stash', containerId)
        else
            -- Non-stashable object (just throw it)
            TriggerClientEvent('zh-backpacks:client:startToss', src, itemName, containerId, propModel)
        end
    end)
end

createThrowable('tactical_backpack', `p_michael_backpack_s`, 30, 50000)
createThrowable('heavy_crate', `prop_boxpile_06b`, 50, 100000)
createThrowable('industrial_tire', `prop_wheel_tire_01`, nil, nil)

RegisterNetEvent('zh-backpacks:server:dropBackpack', function(containerId, coords, heading, propModel)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Remove the item from inventory (Search for the item name associated with containerId)
    -- For simplicity, we assume the client sends the correct model and we just remove one tactical_backpack or crate
    -- In a real scenario, you'd check which item has this containerId.
    if exports.ox_inventory:RemoveItem(src, 'tactical_backpack', 1, { containerId = containerId }) or 
       exports.ox_inventory:RemoveItem(src, 'heavy_crate', 1, { containerId = containerId }) or
       exports.ox_inventory:RemoveItem(src, 'industrial_tire', 1, { containerId = containerId }) then
        
        TriggerClientEvent('zh-backpacks:client:spawnBackpack', -1, containerId, coords, heading, propModel)
        activeBackpacks[containerId] = true
    end
end)

RegisterNetEvent('zh-backpacks:server:pickupBackpack', function(containerId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if activeBackpacks[containerId] then
        if exports.ox_inventory:AddItem(src, 'tactical_backpack', 1, { containerId = containerId }) then
            activeBackpacks[containerId] = nil
            TriggerClientEvent('zh-backpacks:client:removeBackpack', -1, containerId)
            exports.qbx_core:Notify(src, "Tactical Backpack secured.", "success")
        end
    end
end)

RegisterNetEvent('zh-backpacks:server:openGroundBackpack', function(containerId)
    local src = source
    exports.ox_inventory:RegisterStash(containerId, 'Tactical Backpack', 30, 50000)
    exports.ox_inventory:forceOpenInventory(src, 'stash', containerId)
end)

-- Update Player Max Weight based on Backpack status
RegisterNetEvent('zh-backpacks:server:updateCapacity', function(hasBackpack)
    local src = source
    local baseWeight = 15000 -- 15kg
    local bonusWeight = 35000 -- +35kg (Total 50kg)
    
    local newMaxWeight = hasBackpack and (baseWeight + bonusWeight) or baseWeight
    exports.ox_inventory:SetMaxWeight(src, newMaxWeight)
end)

