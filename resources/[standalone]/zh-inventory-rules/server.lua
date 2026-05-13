local POCKET_SLOTS = 5
local BACKPACK_SLOTS = 15
local DUFFLE_SLOTS = 25

local POCKET_WEIGHT = 10000 -- 10kg base
local BACKPACK_WEIGHT = 30000 -- 30kg
local DUFFLE_WEIGHT = 50000 -- 50kg

local WEIGHT_PER_STRENGTH = 100 -- 100g per strength point (Max 100 strength = +10kg)

-- Function to update player capacity
local function updatePlayerCapacity(source)
    -- Get strength metadata from qbx
    local playerData = exports.qbx_core:GetPlayer(source)
    local strength = 0
    if playerData and playerData.PlayerData.metadata.strength then
        strength = playerData.PlayerData.metadata.strength
    end

    if duffle > 0 then
        slots = DUFFLE_SLOTS
        weight = DUFFLE_WEIGHT
    elseif backpack > 0 then
        slots = BACKPACK_SLOTS
        weight = BACKPACK_WEIGHT
    end

    -- Add strength bonus (Max +10kg at 100 strength)
    local bonusWeight = strength * WEIGHT_PER_STRENGTH
    weight = weight + bonusWeight

    -- Update inventory properties
    -- Note: ox_inventory doesn't have a direct "SetSlots" export for players easily
    -- We might need to use the hook 'swapItems' to block slots if they exceed the limit
    -- But we can definitely set MaxWeight
    exports.ox_inventory:SetMaxWeight(source, weight)
    
    -- We store the current slot limit in a state bag or local table for the hook to use
    Player(source).state.maxSlots = slots
end

-- Hook into item swaps to enforce slot limits
exports.ox_inventory:registerHook('swapItems', function(payload)
    -- payload: { source, fromInventory, toInventory, fromSlot, toSlot, fromItem, toItem, count }
    
    -- We only care about moves TO the player's inventory
    if type(payload.toInventory) == 'number' then
        local maxSlots = Player(payload.toInventory).state.maxSlots or POCKET_SLOTS
        
        -- If the target slot is beyond the current capacity, block it
        if payload.toSlot > maxSlots then
            TriggerClientEvent('ox_lib:notify', payload.toInventory, {
                type = 'error',
                description = 'You don\'t have enough pockets/space for that!'
            })
            return false
        end
    end
    return true
end, {})

-- Update when inventory changes
AddEventHandler('ox_inventory:updateInventory', function(source, inventory)
    if type(source) == 'number' then
        updatePlayerCapacity(source)
    end
end)

-- Workout Event (called from client)
RegisterNetEvent('zh-inventory-rules:server:workout', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local currentStrength = player.PlayerData.metadata.strength or 0
    if currentStrength < 100 then
        local newStrength = math.min(100, currentStrength + 1)
        player.Functions.SetMetaData('strength', newStrength)
        
        TriggerClientEvent('ox_lib:notify', src, {
            type = 'success',
            description = ('Your strength is increasing! (%d/100)'):format(newStrength)
        })
        
        -- Update capacity immediately
        updatePlayerCapacity(src)
    else
        TriggerClientEvent('ox_lib:notify', src, {
            type = 'inform',
            description = 'You are already at peak physical condition!'
        })
    end
end)

-- Update on join
AddEventHandler('qbx_core:server:onPlayerLoaded', function(source)
    -- Initialize strength if it doesn't exist
    local player = exports.qbx_core:GetPlayer(source)
    if player and not player.PlayerData.metadata.strength then
        player.Functions.SetMetaData('strength', 0)
    end
    updatePlayerCapacity(source)
end)
