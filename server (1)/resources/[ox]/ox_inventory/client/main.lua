-- ============================================
-- CUSTOM INVENTORY - Client Core
-- Open/close, NUI communication, item use
-- ============================================
local isOpen = false
local cachedInventory = nil

-- ============================================
-- OPEN / CLOSE
-- ============================================
function OpenInventory()
    if isOpen then return end
    isOpen = true

    TriggerServerEvent('inventory:server:requestInventory')
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', data = cachedInventory })
end

function CloseInventory()
    if not isOpen then return end
    isOpen = false

    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- Exports
exports('OpenInventory', OpenInventory)
exports('CloseInventory', CloseInventory)
exports('openInventory', OpenInventory)
exports('closeInventory', CloseInventory)
exports('GetPlayerItems', function() return cachedInventory end)
exports('HasItem', function(itemName, count)
    count = count or 1
    if not cachedInventory or not cachedInventory.slots then return false end
    local total = 0
    for _, slot in pairs(cachedInventory.slots) do
        if slot and slot.item == itemName then
            total = total + slot.count
        end
    end
    return total >= count
end)
exports('GetItemDef', function(itemName)
    return INV.GetItemDef(itemName)
end)

-- ============================================
-- KEY BIND (TAB)
-- ============================================
CreateThread(function()
    while true do
        Wait(0)
        if IsControlJustPressed(0, INV.Config.OpenControl) then
            if isOpen then
                CloseInventory()
            else
                OpenInventory()
            end
        end
    end
end)

-- ============================================
-- RECEIVE INVENTORY DATA
-- ============================================
RegisterNetEvent('inventory:client:refresh', function(data)
    cachedInventory = data
    if isOpen then
        SendNUIMessage({ action = 'refresh', data = data })
    end
end)

-- ============================================
-- NUI CALLBACKS
-- ============================================

-- Close
RegisterNUICallback('close', function(data, cb)
    CloseInventory()
    cb('ok')
end)

-- Move item
RegisterNUICallback('moveSlot', function(data, cb)
    TriggerServerEvent('inventory:server:moveSlot', data.from, data.to)
    cb('ok')
end)

-- Split stack
RegisterNUICallback('splitStack', function(data, cb)
    TriggerServerEvent('inventory:server:splitStack', data.slot, data.amount)
    cb('ok')
end)

-- Use item
RegisterNUICallback('useItem', function(data, cb)
    TriggerServerEvent('inventory:server:useItem', data.slot)
    cb('ok')
end)

-- Drop item
RegisterNUICallback('dropItem', function(data, cb)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local dropCoords = coords + forward * 1.5

    TriggerServerEvent('inventory:server:dropItem', data.slot, data.amount, dropCoords)
    cb('ok')
end)

-- ============================================
-- ITEM USE HANDLING
-- ============================================
RegisterNetEvent('inventory:client:itemUsed', function(itemName, meta)
    -- Built-in consumables
    local ped = PlayerPedId()

    if itemName == 'bread' or itemName == 'burger' or itemName == 'canfood' then
        -- Eat animation
        TaskStartScenarioInPlace(ped, "PROP_HUMAN_BUM_BIN", 0, true)
        Wait(3000)
        ClearPedTasks(ped)
        -- Restore health
        local health = GetEntityHealth(ped)
        SetEntityHealth(ped, math.min(health + 25, GetEntityMaxHealth(ped)))

    elseif itemName == 'water' then
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_DRINKING", 0, true)
        Wait(3000)
        ClearPedTasks(ped)
        -- Restore stamina
        RestorePlayerStamina(PlayerId(), 30.0)

    elseif itemName == 'bandage' then
        TaskStartScenarioInPlace(ped, "CODE_HUMAN_MEDIC_TEND_TO_DEAD", 0, true)
        Wait(3000)
        ClearPedTasks(ped)
        local health = GetEntityHealth(ped)
        SetEntityHealth(ped, math.min(health + 15, GetEntityMaxHealth(ped)))

    elseif itemName == 'medkit' then
        TaskStartScenarioInPlace(ped, "CODE_HUMAN_MEDIC_TEND_TO_DEAD", 0, true)
        Wait(5000)
        ClearPedTasks(ped)
        SetEntityHealth(ped, GetEntityMaxHealth(ped))

    elseif itemName == 'painkillers' then
        local health = GetEntityHealth(ped)
        SetEntityHealth(ped, math.min(health + 10, GetEntityMaxHealth(ped)))
    end

    -- Remove item after use
    TriggerServerEvent('inventory:server:useItem', nil) -- server already handled this
end)

-- ============================================
-- NOTIFICATION
-- ============================================
RegisterNetEvent('inventory:client:notify', function(msg, type)
    local prefix = type == 'error' and '~r~' or type == 'success' and '~g~' or '~w~'
    SetNotificationTextEntry("STRING")
    AddTextComponentSubstringPlayerName(prefix .. msg)
    DrawNotification(false, false)
end)

-- ============================================
-- REQUEST INVENTORY ON SPAWN
-- ============================================
CreateThread(function()
    Wait(3000)
    TriggerServerEvent('inventory:server:requestInventory')
end)

-- ============================================
-- DISABLE CONTROLS WHEN OPEN
-- ============================================
CreateThread(function()
    while true do
        if isOpen then
            DisableControlAction(0, 1, true)   -- look
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 24, true)  -- attack
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 142, true) -- melee
            DisableControlAction(0, 106, true)
        end
        Wait(0)
    end
end)

-- ============================================
-- OX_INVENTORY COMPATIBILITY LAYER
-- ============================================
exports('GetPlayerWeight', function()
    if not cachedInventory then return 0 end
    return (cachedInventory.weight or 0.0) * 1000
end)

exports('GetPlayerMaxWeight', function()
    if not cachedInventory then return 15000 end
    return (cachedInventory.maxWeight or 15.0) * 1000
end)

exports('Search', function(searchType, query)
    if searchType == 'count' then
        if not cachedInventory or not cachedInventory.slots then return 0 end
        local total = 0
        for _, slot in pairs(cachedInventory.slots) do
            if slot and slot.item == query then
                total = total + slot.count
            end
        end
        return total
    elseif searchType == 'slots' then
        local slots = {}
        if cachedInventory and cachedInventory.slots then
            for i, slot in pairs(cachedInventory.slots) do
                if slot and slot.item == query then
                    table.insert(slots, {
                        name = slot.item,
                        label = slot.item,
                        count = slot.count,
                        slot = i,
                        metadata = slot.meta or {}
                    })
                end
            end
        end
        return slots
    end
    return 0
end)

exports('GetItemCount', function(itemName, metadata, strict)
    if not cachedInventory or not cachedInventory.slots then return 0 end
    local total = 0
    for _, slot in pairs(cachedInventory.slots) do
        if slot and slot.item == itemName then
            total = total + slot.count
        end
    end
    return total
end)

exports('getCurrentWeapon', function()
    local ped = PlayerPedId()
    local currentWeaponHash = GetSelectedPedWeapon(ped)
    if currentWeaponHash == `WEAPON_UNARMED` then return nil end
    
    for itemName, def in pairs(INV.Items) do
        if def.category == 'weapon' then
            local hash = GetHashKey('WEAPON_' .. string.upper(itemName))
            if hash == currentWeaponHash then
                return {
                    name = itemName,
                    label = def.label,
                    count = 1,
                    metadata = {}
                }
            end
        end
    end
    
    return {
        name = "weapon_crowbar",
        label = "Crowbar",
        count = 1,
        metadata = {}
    }
end)

exports('displayMetadata', function(metadata)
    -- Stub to prevent crash
end)

exports('Items', function()
    return INV.Items
end)

print("[^2Custom Inventory^0] Client loaded with ox_inventory Compatibility Layer")
