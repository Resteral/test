-- ============================================
-- CUSTOM INVENTORY - Server Core
-- Slot-based inventory with weight, stacking, persistence
-- ============================================

-- Player inventories: [source] = { slots = { [1..N] = {item, count, meta} }, identifier = "..." }
local PlayerInventories = {}

-- Ground drops: [dropId] = { coords, slots, createdAt }
local GroundDrops = {}
local DropIdCounter = 0

-- ============================================
-- IDENTIFIER
-- ============================================
local function GetIdentifier(source)
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if string.find(id, "license:") then
            return id
        end
    end
    return "unknown_" .. tostring(source)
end

-- ============================================
-- CREATE EMPTY INVENTORY
-- ============================================
local function CreateEmptyInventory()
    local slots = {}
    for i = 1, INV.Config.MaxSlots do
        slots[i] = nil -- empty slot
    end
    return { slots = slots }
end

-- ============================================
-- CALCULATE WEIGHT
-- ============================================
local function CalcWeight(inventory)
    local total = 0
    for _, slot in pairs(inventory.slots) do
        if slot then
            local def = INV.GetItemDef(slot.item)
            if def then
                total = total + (def.weight * slot.count)
            end
        end
    end
    return total
end

-- ============================================
-- FIND SLOT WITH ITEM (for stacking)
-- ============================================
local function FindSlotWithItem(inventory, itemName)
    for i, slot in pairs(inventory.slots) do
        if slot and slot.item == itemName then
            local def = INV.GetItemDef(itemName)
            local maxStack = def and def.maxStack or INV.Config.DefaultMaxStack
            if slot.count < maxStack then
                return i
            end
        end
    end
    return nil
end

-- ============================================
-- FIND EMPTY SLOT
-- ============================================
local function FindEmptySlot(inventory)
    for i = 1, INV.Config.MaxSlots do
        if not inventory.slots[i] then
            return i
        end
    end
    return nil
end

-- ============================================
-- ADD ITEM
-- ============================================
function AddItem(source, itemName, count, meta)
    count = count or 1
    meta = meta or {}

    local inv = PlayerInventories[source]
    if not inv then return false, "No inventory" end

    local def = INV.GetItemDef(itemName)
    if not def then return false, "Unknown item: " .. itemName end

    -- Check weight
    local addWeight = def.weight * count
    local currentWeight = CalcWeight(inv)
    if currentWeight + addWeight > INV.Config.MaxWeight then
        return false, "Too heavy"
    end

    local remaining = count
    local maxStack = def.maxStack or INV.Config.DefaultMaxStack

    -- Try to stack into existing slots first
    while remaining > 0 do
        local slotIdx = FindSlotWithItem(inv, itemName)
        if slotIdx then
            local slot = inv.slots[slotIdx]
            local canAdd = math.min(remaining, maxStack - slot.count)
            slot.count = slot.count + canAdd
            remaining = remaining - canAdd
        else
            break
        end
    end

    -- Put rest into empty slots
    while remaining > 0 do
        local slotIdx = FindEmptySlot(inv)
        if not slotIdx then
            return false, "Inventory full"
        end

        local toAdd = math.min(remaining, maxStack)
        inv.slots[slotIdx] = {
            item = itemName,
            count = toAdd,
            meta = meta,
        }
        remaining = remaining - toAdd
    end

    -- Notify client
    TriggerClientEvent('inventory:client:refresh', source, SerializeInventory(inv))
    return true
end

-- ============================================
-- REMOVE ITEM
-- ============================================
function RemoveItem(source, itemName, count)
    count = count or 1
    local inv = PlayerInventories[source]
    if not inv then return false, "No inventory" end

    -- Check if enough
    local total = GetItemCount(source, itemName)
    if total < count then return false, "Not enough" end

    local remaining = count

    -- Remove from slots (last to first to preserve hotbar)
    for i = INV.Config.MaxSlots, 1, -1 do
        if remaining <= 0 then break end
        local slot = inv.slots[i]
        if slot and slot.item == itemName then
            local remove = math.min(remaining, slot.count)
            slot.count = slot.count - remove
            remaining = remaining - remove

            if slot.count <= 0 then
                inv.slots[i] = nil
            end
        end
    end

    TriggerClientEvent('inventory:client:refresh', source, SerializeInventory(inv))
    return true
end

-- ============================================
-- HAS ITEM
-- ============================================
function HasItem(source, itemName, count)
    count = count or 1
    return GetItemCount(source, itemName) >= count
end

-- ============================================
-- GET ITEM COUNT
-- ============================================
function GetItemCount(source, itemName)
    local inv = PlayerInventories[source]
    if not inv then return 0 end

    local total = 0
    for _, slot in pairs(inv.slots) do
        if slot and slot.item == itemName then
            total = total + slot.count
        end
    end
    return total
end

-- ============================================
-- GET FULL INVENTORY
-- ============================================
function GetInventory(source)
    return PlayerInventories[source]
end

-- ============================================
-- SET FULL INVENTORY
-- ============================================
function SetInventory(source, data)
    PlayerInventories[source] = data
    TriggerClientEvent('inventory:client:refresh', source, SerializeInventory(data))
end

-- ============================================
-- CLEAR INVENTORY
-- ============================================
function ClearInventory(source)
    PlayerInventories[source] = CreateEmptyInventory()
    TriggerClientEvent('inventory:client:refresh', source, SerializeInventory(PlayerInventories[source]))
end

-- ============================================
-- SERIALIZE FOR CLIENT
-- ============================================
function SerializeInventory(inv)
    local data = {
        slots = {},
        weight = CalcWeight(inv),
        maxWeight = INV.Config.MaxWeight,
        maxSlots = INV.Config.MaxSlots,
    }

    for i = 1, INV.Config.MaxSlots do
        local slot = inv.slots[i]
        if slot then
            local def = INV.GetItemDef(slot.item)
            data.slots[i] = {
                item = slot.item,
                count = slot.count,
                label = def and def.label or slot.item,
                weight = def and def.weight or 0,
                category = def and def.category or 'misc',
                description = def and def.description or '',
                image = def and def.image or slot.item,
                usable = def and def.usable or false,
                maxStack = def and def.maxStack or INV.Config.DefaultMaxStack,
                meta = slot.meta or {},
            }
        end
    end

    return data
end

-- ============================================
-- SAVE / LOAD (JSON file-based)
-- ============================================
local savePath = GetResourcePath(GetCurrentResourceName()) .. '/' .. INV.Config.SavePath

local function EnsureSaveDir()
    os.execute('mkdir "' .. savePath .. '" 2>nul')
end

local function SavePlayerInventory(source)
    local inv = PlayerInventories[source]
    if not inv then return end

    local identifier = inv.identifier
    if not identifier then return end

    EnsureSaveDir()

    local cleanId = identifier:gsub('[^%w_]', '_')
    local filePath = savePath .. cleanId .. '.json'

    local saveData = {}
    for i, slot in pairs(inv.slots) do
        if slot then
            saveData[tostring(i)] = {
                item = slot.item,
                count = slot.count,
                meta = slot.meta or {},
            }
        end
    end

    local file = io.open(filePath, 'w')
    if file then
        file:write(json.encode(saveData))
        file:close()
    end
end

local function LoadPlayerInventory(identifier)
    EnsureSaveDir()

    local cleanId = identifier:gsub('[^%w_]', '_')
    local filePath = savePath .. cleanId .. '.json'

    local file = io.open(filePath, 'r')
    if not file then return nil end

    local content = file:read('*a')
    file:close()

    if not content or content == '' then return nil end

    local ok, saveData = pcall(json.decode, content)
    if not ok or not saveData then return nil end

    local inv = CreateEmptyInventory()
    for slotStr, slot in pairs(saveData) do
        local i = tonumber(slotStr)
        if i and slot.item then
            inv.slots[i] = {
                item = slot.item,
                count = slot.count or 1,
                meta = slot.meta or {},
            }
        end
    end

    return inv
end

-- ============================================
-- PLAYER CONNECT / DISCONNECT
-- ============================================
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local source = source
    -- Inventory loaded in playerJoining or first request
end)

RegisterNetEvent('inventory:server:requestInventory', function()
    local source = source
    local identifier = GetIdentifier(source)

    if not PlayerInventories[source] then
        local loaded = LoadPlayerInventory(identifier)
        if loaded then
            loaded.identifier = identifier
            PlayerInventories[source] = loaded
        else
            local inv = CreateEmptyInventory()
            inv.identifier = identifier
            PlayerInventories[source] = inv
        end
    end

    TriggerClientEvent('inventory:client:refresh', source, SerializeInventory(PlayerInventories[source]))
end)

AddEventHandler('playerDropped', function(reason)
    local source = source
    if PlayerInventories[source] then
        SavePlayerInventory(source)
        PlayerInventories[source] = nil
    end
end)

-- ============================================
-- SLOT OPERATIONS (from client)
-- ============================================

-- Move item between slots
RegisterNetEvent('inventory:server:moveSlot', function(fromSlot, toSlot)
    local source = source
    local inv = PlayerInventories[source]
    if not inv then return end

    fromSlot = tonumber(fromSlot)
    toSlot = tonumber(toSlot)

    if not fromSlot or not toSlot then return end
    if fromSlot < 1 or fromSlot > INV.Config.MaxSlots then return end
    if toSlot < 1 or toSlot > INV.Config.MaxSlots then return end
    if fromSlot == toSlot then return end

    local fromItem = inv.slots[fromSlot]
    local toItem = inv.slots[toSlot]

    -- If same item, try to stack
    if fromItem and toItem and fromItem.item == toItem.item then
        local def = INV.GetItemDef(fromItem.item)
        local maxStack = def and def.maxStack or INV.Config.DefaultMaxStack

        local canMove = math.min(fromItem.count, maxStack - toItem.count)
        if canMove > 0 then
            toItem.count = toItem.count + canMove
            fromItem.count = fromItem.count - canMove
            if fromItem.count <= 0 then
                inv.slots[fromSlot] = nil
            end
        end
    else
        -- Swap
        inv.slots[fromSlot] = toItem
        inv.slots[toSlot] = fromItem
    end

    TriggerClientEvent('inventory:client:refresh', source, SerializeInventory(inv))
end)

-- Split stack
RegisterNetEvent('inventory:server:splitStack', function(fromSlot, amount)
    local source = source
    local inv = PlayerInventories[source]
    if not inv then return end

    fromSlot = tonumber(fromSlot)
    amount = tonumber(amount)
    if not fromSlot or not amount then return end

    local slot = inv.slots[fromSlot]
    if not slot or slot.count <= amount or amount < 1 then return end

    local emptySlot = FindEmptySlot(inv)
    if not emptySlot then return end

    -- Split
    inv.slots[emptySlot] = {
        item = slot.item,
        count = amount,
        meta = slot.meta,
    }
    slot.count = slot.count - amount

    TriggerClientEvent('inventory:client:refresh', source, SerializeInventory(inv))
end)

-- Use item
RegisterNetEvent('inventory:server:useItem', function(slotIdx)
    local source = source
    local inv = PlayerInventories[source]
    if not inv then return end

    slotIdx = tonumber(slotIdx)
    if not slotIdx then return end

    local slot = inv.slots[slotIdx]
    if not slot then return end

    local def = INV.GetItemDef(slot.item)
    if not def or not def.usable then return end

    -- Fire use event for other resources to listen to
    TriggerEvent('inventory:server:itemUsed', source, slot.item, slot.count, slot.meta)
    TriggerClientEvent('inventory:client:itemUsed', source, slot.item, slot.meta)
end)

-- Drop item on ground
RegisterNetEvent('inventory:server:dropItem', function(slotIdx, amount, coords)
    local source = source
    local inv = PlayerInventories[source]
    if not inv then return end

    slotIdx = tonumber(slotIdx)
    amount = tonumber(amount)
    if not slotIdx or not amount then return end

    local slot = inv.slots[slotIdx]
    if not slot or slot.count < amount then return end

    -- Remove from inventory
    slot.count = slot.count - amount
    if slot.count <= 0 then
        inv.slots[slotIdx] = nil
    end

    -- Create ground drop
    DropIdCounter = DropIdCounter + 1
    local dropId = DropIdCounter

    GroundDrops[dropId] = {
        coords = { x = coords.x, y = coords.y, z = coords.z },
        item = slot.item,
        count = amount,
        meta = slot.meta or {},
        createdAt = os.time(),
    }

    -- Tell all clients about the drop
    TriggerClientEvent('inventory:client:createDrop', -1, dropId, GroundDrops[dropId])
    TriggerClientEvent('inventory:client:refresh', source, SerializeInventory(inv))
end)

-- Pick up ground drop
RegisterNetEvent('inventory:server:pickupDrop', function(dropId)
    local source = source
    local drop = GroundDrops[dropId]
    if not drop then return end

    local ok, err = AddItem(source, drop.item, drop.count, drop.meta)
    if ok then
        GroundDrops[dropId] = nil
        TriggerClientEvent('inventory:client:removeDrop', -1, dropId)
    else
        TriggerClientEvent('inventory:client:notify', source, err, 'error')
    end
end)

-- ============================================
-- AUTO-SAVE LOOP
-- ============================================
CreateThread(function()
    while true do
        Wait(INV.Config.SaveInterval * 1000)
        for source, inv in pairs(PlayerInventories) do
            if GetPlayerPing(source) > 0 then
                SavePlayerInventory(source)
            else
                PlayerInventories[source] = nil
            end
        end
    end
end)

-- ============================================
-- DROP CLEANUP LOOP
-- ============================================
CreateThread(function()
    while true do
        Wait(30000) -- check every 30s
        local now = os.time()
        for dropId, drop in pairs(GroundDrops) do
            if now - drop.createdAt > INV.Config.DropDespawnTime then
                GroundDrops[dropId] = nil
                TriggerClientEvent('inventory:client:removeDrop', -1, dropId)
            end
        end
    end
end)

-- Save all on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for source, _ in pairs(PlayerInventories) do
        SavePlayerInventory(source)
    end
end)

print("[^2Custom Inventory^0] Server loaded")
