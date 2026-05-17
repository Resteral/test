-- new-shit/server.lua
-- Persistent House Props System
-- Supports: crafting_bench, bitcoin_miner, drug_table
-- Props are saved to MySQL, synced to all clients, and respawned on boot.

local placedProps   = {} -- [id] = prop data
local minerBalances = {} -- [propId] = float BTC balance

-- ─────────────────────────────────────────────────
-- DB SETUP & BOOT LOAD
-- ─────────────────────────────────────────────────
CreateThread(function()
    -- Create table if it doesn't exist
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `house_props` (
            `id`         INT AUTO_INCREMENT PRIMARY KEY,
            `item_name`  VARCHAR(64)  NOT NULL,
            `house_id`   VARCHAR(64)  NOT NULL DEFAULT 'world',
            `x`          FLOAT        NOT NULL,
            `y`          FLOAT        NOT NULL,
            `z`          FLOAT        NOT NULL,
            `heading`    FLOAT        NOT NULL DEFAULT 0.0,
            `placed_by`  VARCHAR(64)  NOT NULL
        )
    ]])

    local rows = MySQL.query.await('SELECT * FROM house_props')
    for _, row in ipairs(rows) do
        placedProps[row.id] = {
            id       = row.id,
            item     = row.item_name,
            houseId  = row.house_id,
            coords   = { x = row.x, y = row.y, z = row.z },
            heading  = row.heading,
            placedBy = row.placed_by,
        }
        -- Initialise miner balance for any bitcoin miners
        if row.item_name == 'bitcoin_miner' then
            minerBalances[row.id] = minerBalances[row.id] or 0.0
        end
    end

    print(('[new-shit] Loaded %d persistent props from database.'):format(#rows))
end)

-- ─────────────────────────────────────────────────
-- BITCOIN MINER: Passive generation (by prop id)
-- ─────────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(60000) -- every 60 seconds
        for id, prop in pairs(placedProps) do
            if prop.item == 'bitcoin_miner' then
                minerBalances[id] = (minerBalances[id] or 0.0) + 0.05
            end
        end
    end
end)

-- ─────────────────────────────────────────────────
-- SEND ALL PROPS TO A NEWLY CONNECTING CLIENT
-- ─────────────────────────────────────────────────
RegisterNetEvent('new-shit:server:requestProps', function()
    local src = source
    TriggerClientEvent('new-shit:client:loadProps', src, placedProps)
end)

-- ─────────────────────────────────────────────────
-- PLACE PROP
-- ─────────────────────────────────────────────────
RegisterNetEvent('new-shit:server:placeProp', function(itemName, coords, heading, houseId)
    local src    = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local citizenId = player.PlayerData.citizenid

    -- Only remove item if it's not a command spawn (admin spawns don't consume items)
    local removed = exports.ox_inventory:RemoveItem(src, itemName, 1)
    if not removed then
        -- If the player doesn't have the item, allow admin-only fallback
        local isAdmin = player.PlayerData.metadata and player.PlayerData.metadata.admin
        if not isAdmin then
            TriggerClientEvent('ox_lib:notify', src, {
                title       = 'Placement Failed',
                description = 'You do not have a ' .. itemName .. ' in your inventory.',
                type        = 'error'
            })
            return
        end
    end

    local id = MySQL.insert.await(
        'INSERT INTO house_props (item_name, house_id, x, y, z, heading, placed_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { itemName, houseId or 'world', coords.x, coords.y, coords.z, heading or 0.0, citizenId }
    )

    local prop = {
        id       = id,
        item     = itemName,
        houseId  = houseId or 'world',
        coords   = { x = coords.x, y = coords.y, z = coords.z },
        heading  = heading or 0.0,
        placedBy = citizenId,
    }

    placedProps[id] = prop

    if itemName == 'bitcoin_miner' then
        minerBalances[id] = 0.0
    end

    -- Broadcast to all clients
    TriggerClientEvent('new-shit:client:spawnProp', -1, prop)

    TriggerClientEvent('ox_lib:notify', src, {
        title       = 'Placed',
        description = itemName .. ' saved and placed in the world.',
        type        = 'success'
    })
end)

-- ─────────────────────────────────────────────────
-- PICK UP PROP
-- ─────────────────────────────────────────────────
RegisterNetEvent('new-shit:server:pickupProp', function(propId)
    local src    = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local prop = placedProps[propId]
    if not prop then return end

    local citizenId = player.PlayerData.citizenid
    local isAdmin   = player.PlayerData.metadata and player.PlayerData.metadata.admin

    if prop.placedBy ~= citizenId and not isAdmin then
        TriggerClientEvent('ox_lib:notify', src, {
            title       = 'Access Denied',
            description = 'Only the owner can pick this up.',
            type        = 'error'
        })
        return
    end

    -- Return item
    exports.ox_inventory:AddItem(src, prop.item, 1)

    -- Clean up miner balance
    minerBalances[propId] = nil

    -- Remove from DB + memory
    MySQL.query('DELETE FROM house_props WHERE id = ?', { propId })
    placedProps[propId] = nil

    -- Tell all clients
    TriggerClientEvent('new-shit:client:deleteProp', -1, propId)

    TriggerClientEvent('ox_lib:notify', src, {
        title       = 'Picked Up',
        description = prop.item .. ' returned to your inventory.',
        type        = 'success'
    })
end)

-- ─────────────────────────────────────────────────
-- BITCOIN MINER: Collect
-- ─────────────────────────────────────────────────
lib.callback.register('zh-oasis:server:getMinerStats', function(source, propId)
    -- Support legacy netId lookups AND new propId lookups
    if not minerBalances[propId] then
        minerBalances[propId] = 0.0
    end
    return { balance = minerBalances[propId] }
end)

RegisterNetEvent('zh-oasis:server:collectBitcoin', function(propId)
    local src = source
    if minerBalances[propId] and minerBalances[propId] > 0 then
        local amt = minerBalances[propId]
        exports.ox_inventory:AddItem(src, 'bitcoin', math.floor(amt * 100) / 100)
        minerBalances[propId] = 0.0
        TriggerClientEvent('ox_lib:notify', src, {
            title       = 'Assets Recovered',
            description = ('Collected %.2f BTC.'):format(amt),
            type        = 'success'
        })
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title       = 'Empty Wallet',
            description = 'No BTC to collect yet.',
            type        = 'error'
        })
    end
end)

-- ─────────────────────────────────────────────────
-- BITCOIN MINER: Steal (USB exploit)
-- ─────────────────────────────────────────────────
RegisterNetEvent('new-shit:server:stealMiner', function(propId)
    local src     = source
    local hasUsb  = exports.ox_inventory:Search(src, 'count', 'usb_tier1')
    if hasUsb == 0 then hasUsb = exports.ox_inventory:Search(src, 'count', 'usb_tier2') end
    if hasUsb == 0 then hasUsb = exports.ox_inventory:Search(src, 'count', 'usb_tier3') end

    if hasUsb > 0 and minerBalances[propId] and minerBalances[propId] > 0 then
        local amt = minerBalances[propId]
        exports.ox_inventory:AddItem(src, 'bitcoin', math.floor(amt * 100) / 100)
        minerBalances[propId] = 0.0
        TriggerClientEvent('ox_lib:notify', src, {
            title       = 'System Breached',
            description = ('Siphoned %.2f BTC.'):format(amt),
            type        = 'success'
        })
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title       = 'Hack Failed',
            description = hasUsb == 0 and 'No USB drive found.' or 'The miner wallet was empty.',
            type        = 'error'
        })
    end
end)

-- ─────────────────────────────────────────────────
-- EXPORT: get all props for a given house id
-- ─────────────────────────────────────────────────
exports('GetHouseProps', function(houseId)
    local result = {}
    for _, prop in pairs(placedProps) do
        if prop.houseId == tostring(houseId) then
            result[#result + 1] = prop
        end
    end
    return result
end)

-- ─────────────────────────────────────────────────
-- WEED GROWTH & HARVESTING
-- ─────────────────────────────────────────────────
RegisterNetEvent('new-shit:server:upgradeWeed', function(propId, currentStage)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local prop = placedProps[propId]
    if not prop or prop.item ~= currentStage then return end

    local nextStage = (currentStage == 'weed_stage1') and 'weed_stage2' or 'weed_stage3'

    -- Update DB
    MySQL.update.await('UPDATE house_props SET item_name = ? WHERE id = ?', { nextStage, propId })
    
    -- Update Memory
    prop.item = nextStage
    
    -- Tell clients to delete old prop and spawn new one
    TriggerClientEvent('new-shit:client:deleteProp', -1, propId)
    Wait(100)
    TriggerClientEvent('new-shit:client:spawnProp', -1, prop)

    TriggerClientEvent('ox_lib:notify', src, { title = 'Crop Tended', description = 'The plant has grown into ' .. nextStage, type = 'success' })
end)

RegisterNetEvent('new-shit:server:harvestWeed', function(propId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local prop = placedProps[propId]
    if not prop or prop.item ~= 'weed_stage3' then return end

    -- Give yield
    local yield = math.random(3, 6)
    exports.ox_inventory:AddItem(src, 'weed_brick', yield)
    
    -- Remove from DB
    MySQL.query('DELETE FROM house_props WHERE id = ?', { propId })
    placedProps[propId] = nil

    -- Tell clients
    TriggerClientEvent('new-shit:client:deleteProp', -1, propId)

    TriggerClientEvent('ox_lib:notify', src, { title = 'Harvest Complete', description = 'Yielded ' .. yield .. 'x Weed Bricks.', type = 'success' })
end)
