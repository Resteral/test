-- new-shit/client.lua
-- Persistent House Props System
-- Handles: crafting_bench, bitcoin_miner, drug_table
-- Props are saved to DB, synced to all players, and respawn on resource start.

-- ─────────────────────────────────────────────────
-- PROP DEFINITIONS
-- item_name -> { model hash, ox_target options }
-- ─────────────────────────────────────────────────
local PROP_DEFS = {
    crafting_bench = {
        model  = `crafting_bench`,
        label  = 'Crafting Bench',
        targets = {
            {
                name  = 'ns_craft_bench',
                icon  = 'fas fa-hammer',
                label = 'Access Assembly Workbench',
                onSelect = function()
                    exports['zh-oasis-core']:OpenCategoryMenu()
                end
            },
            {
                name  = 'ns_pickup_crafting_bench',
                icon  = 'fas fa-hand-holding',
                label = 'Pick Up Bench',
                onSelect = function(data)
                    PickupPersistentProp(data.entity)
                end
            }
        }
    },
    bitcoin_miner = {
        model  = `bitcoin_miner`,
        label  = 'Bitcoin Miner',
        targets = {
            {
                name  = 'ns_manage_miner',
                icon  = 'fab fa-bitcoin',
                label = 'Manage BTC Farm',
                onSelect = function(data)
                    local entity = data.entity
                    local propId = GetPropIdFromEntity(entity)
                    lib.callback('zh-oasis:server:getMinerStats', false, function(stats)
                        if stats then
                            SendNUIMessage({
                                action  = 'openMinerUI',
                                payload = { balance = stats.balance }
                            })
                            SetNuiFocus(true, true)
                            SetResourceKvp('active_miner_prop', tostring(propId))
                        end
                    end, propId)
                end
            },
            {
                name  = 'ns_hack_miner',
                icon  = 'fas fa-usb',
                label = 'Insert USB (Steal BTC)',
                items = { 'usb_tier1', 'usb_tier2', 'usb_tier3' },
                onSelect = function(data)
                    local propId = GetPropIdFromEntity(data.entity)
                    if lib.progressBar({
                        duration    = 8000,
                        label       = 'Deploying Malicious Payload...',
                        useWhileDead = false,
                        canCancel   = true,
                        disable     = { move = true, combat = true },
                        anim        = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle' }
                    }) then
                        TriggerServerEvent('new-shit:server:stealMiner', propId)
                    end
                end
            },
            {
                name  = 'ns_pickup_bitcoin_miner',
                icon  = 'fas fa-hand-holding',
                label = 'Pick Up Miner',
                onSelect = function(data)
                    PickupPersistentProp(data.entity)
                end
            }
        }
    },
    drug_table = {
        model  = `bkr_prop_weed_table_01a`,
        label  = 'Weed Table',
        targets = {
            {
                name  = 'ns_use_drug_table',
                icon  = 'fas fa-cannabis',
                label = 'Use Grow Table',
                onSelect = function(data)
                    TriggerEvent('zh-druglab:client:openGrowTable')
                end
            },
            {
                name  = 'ns_pickup_drug_table',
                icon  = 'fas fa-hand-holding',
                label = 'Pick Up Table',
                onSelect = function(data)
                    PickupPersistentProp(data.entity)
                end
            }
        }
    },
    weed_stage1 = {
        model = `weed_stage1`,
        label = 'Weed Seedling',
        targets = {
            {
                name = 'ns_water_weed',
                icon = 'fas fa-droplet',
                label = 'Water Seedling',
                onSelect = function(data)
                    local propId = GetPropIdFromEntity(data.entity)
                    if lib.progressBar({ duration = 5000, label = 'Watering Seedling...', anim = { dict = 'amb@world_human_gardener_plant@male@base', clip = 'base' }}) then
                        TriggerServerEvent('new-shit:server:upgradeWeed', propId, 'weed_stage1')
                    end
                end
            },
            {
                name = 'ns_pickup_weed1',
                icon = 'fas fa-hand-holding',
                label = 'Uproot Seedling',
                onSelect = function(data)
                    PickupPersistentProp(data.entity)
                end
            }
        }
    },
    weed_stage2 = {
        model = `weed_stage2`,
        label = 'Growing Weed',
        targets = {
            {
                name = 'ns_fertilize_weed',
                icon = 'fas fa-flask',
                label = 'Apply Fertilizer',
                onSelect = function(data)
                    local propId = GetPropIdFromEntity(data.entity)
                    if lib.progressBar({ duration = 5000, label = 'Fertilizing Crop...', anim = { dict = 'amb@world_human_gardener_plant@male@base', clip = 'base' }}) then
                        TriggerServerEvent('new-shit:server:upgradeWeed', propId, 'weed_stage2')
                    end
                end
            },
            {
                name = 'ns_pickup_weed2',
                icon = 'fas fa-hand-holding',
                label = 'Uproot Plant',
                onSelect = function(data)
                    PickupPersistentProp(data.entity)
                end
            }
        }
    },
    weed_stage3 = {
        model = `weed_stage3`,
        label = 'Mature Weed',
        targets = {
            {
                name = 'ns_harvest_weed',
                icon = 'fas fa-scissors',
                label = 'Harvest Crop',
                onSelect = function(data)
                    local propId = GetPropIdFromEntity(data.entity)
                    if lib.progressBar({ duration = 8000, label = 'Harvesting Buds...', anim = { dict = 'amb@world_human_gardener_plant@male@base', clip = 'base' }}) then
                        TriggerServerEvent('new-shit:server:harvestWeed', propId)
                    end
                end
            }
        }
    },
    digital_scale = {
        model = `digital_scale`,
        label = 'Digital Scale',
        targets = {
            {
                name = 'ns_use_scale',
                icon = 'fas fa-weight-scale',
                label = 'Weigh Narcotics',
                onSelect = function(data)
                    exports['zh-oasis-core']:useDigitalScale()
                end
            },
            {
                name = 'ns_pickup_scale',
                icon = 'fas fa-hand-holding',
                label = 'Pick Up Scale',
                onSelect = function(data)
                    PickupPersistentProp(data.entity)
                end
            }
        }
    }
}

-- ─────────────────────────────────────────────────
-- LOCAL STATE
-- ─────────────────────────────────────────────────

-- [propId] = entity handle
local spawnedEntities = {}

-- [entity handle] = propId  (reverse lookup)
local entityToPropId  = {}

-- Track the prop a player is currently about to place (carry flow)
local pendingPlacement = nil  -- { item, model }
local carryingEntity   = nil

-- ─────────────────────────────────────────────────
-- HELPERS
-- ─────────────────────────────────────────────────

function GetPropIdFromEntity(entity)
    return entityToPropId[entity]
end

local function SpawnPropLocally(prop)
    if spawnedEntities[prop.id] and DoesEntityExist(spawnedEntities[prop.id]) then return end

    local def = PROP_DEFS[prop.item]
    if not def then return end

    RequestModel(def.model)
    local t = GetGameTimer()
    while not HasModelLoaded(def.model) do
        Wait(10)
        if GetGameTimer() - t > 5000 then
            print('[new-shit] Model failed to load: ' .. prop.item)
            return
        end
    end

    local c   = prop.coords
    local obj = CreateObject(def.model, c.x, c.y, c.z, false, false, false)
    PlaceObjectOnGroundProperly(obj)
    FreezeEntityPosition(obj, true)
    SetEntityHeading(obj, prop.heading or 0.0)
    SetModelAsNoLongerNeeded(def.model)

    spawnedEntities[prop.id] = obj
    entityToPropId[obj]       = prop.id

    -- Register ox_target on this specific entity
    exports.ox_target:addLocalEntity(obj, def.targets)
end

local function DeletePropLocally(propId)
    local entity = spawnedEntities[propId]
    if entity and DoesEntityExist(entity) then
        exports.ox_target:removeLocalEntity(entity)
        entityToPropId[entity] = nil
        DeleteObject(entity)
    end
    spawnedEntities[propId] = nil
end

-- ─────────────────────────────────────────────────
-- SERVER EVENTS
-- ─────────────────────────────────────────────────

-- Load all saved props on connect / resource start
RegisterNetEvent('new-shit:client:loadProps', function(props)
    for id, prop in pairs(props) do
        CreateThread(function() SpawnPropLocally(prop) end)
    end
end)

-- A new prop was placed by someone; spawn it here too
RegisterNetEvent('new-shit:client:spawnProp', function(prop)
    CreateThread(function() SpawnPropLocally(prop) end)
end)

-- A prop was picked up; delete it here
RegisterNetEvent('new-shit:client:deleteProp', function(propId)
    DeletePropLocally(propId)
end)

-- ─────────────────────────────────────────────────
-- REQUEST PROPS ON SPAWN
-- ─────────────────────────────────────────────────
CreateThread(function()
    -- Wait until the player is fully loaded
    while not LocalPlayer.state.isLoggedIn do Wait(500) end
    Wait(1000)
    TriggerServerEvent('new-shit:server:requestProps')
end)

-- ─────────────────────────────────────────────────
-- PICK UP FLOW
-- When a player selects "Pick Up" from ox_target
-- ─────────────────────────────────────────────────
function PickupPersistentProp(entity)
    local propId = GetPropIdFromEntity(entity)
    if not propId then
        lib.notify({ title = 'Error', description = 'Cannot identify prop.', type = 'error' })
        return
    end

    if lib.progressBar({
        duration     = 4000,
        label        = 'Packing up...',
        useWhileDead = false,
        canCancel    = true,
        disable      = { move = true, combat = true },
        anim         = { dict = 'anim@heists@box_carry@', clip = 'idle' }
    }) then
        TriggerServerEvent('new-shit:server:pickupProp', propId)
    end
end

-- ─────────────────────────────────────────────────
-- CARRY & PLACE FLOW
-- Triggered from zh-oasis-core carry.lua via PlaceHeavyProp hook
-- We intercept placement of persistable items and save them.
-- ─────────────────────────────────────────────────

-- Override PlaceHeavyProp to also save to DB when the item is a persistable prop
-- zh-oasis-core carry.lua calls PlaceHeavyProp() → this event fires after placement
RegisterNetEvent('new-shit:client:placePersistent', function(itemName, coords, heading, houseId)
    TriggerServerEvent('new-shit:server:placeProp', itemName, coords, heading, houseId)
end)

-- ─────────────────────────────────────────────────
-- MANUAL SPAWN COMMANDS (admin / test)
-- ─────────────────────────────────────────────────
RegisterCommand('spawnbench', function()
    local ped     = PlayerPedId()
    local forward = GetEntityForwardVector(ped)
    local coords  = GetEntityCoords(ped) + forward * 1.5
    local heading = GetEntityHeading(ped)
    TriggerServerEvent('new-shit:server:placeProp', 'crafting_bench',
        { x = coords.x, y = coords.y, z = coords.z }, heading, 'world')
end, false)

RegisterCommand('spawnminer', function()
    local ped     = PlayerPedId()
    local forward = GetEntityForwardVector(ped)
    local coords  = GetEntityCoords(ped) + forward * 1.5
    local heading = GetEntityHeading(ped)
    TriggerServerEvent('new-shit:server:placeProp', 'bitcoin_miner',
        { x = coords.x, y = coords.y, z = coords.z }, heading, 'world')
end, false)

RegisterCommand('spawnweed', function()
    local ped     = PlayerPedId()
    local forward = GetEntityForwardVector(ped)
    local coords  = GetEntityCoords(ped) + forward * 1.5
    local heading = GetEntityHeading(ped)
    TriggerServerEvent('new-shit:server:placeProp', 'drug_table',
        { x = coords.x, y = coords.y, z = coords.z }, heading, 'world')
end, false)

RegisterCommand('delbench', function()
    local ped    = PlayerPedId()
    local coords = GetEntityCoords(ped)
    -- Find the closest spawned entity and pick it up
    local closest, closestDist = nil, 10.0
    for propId, entity in pairs(spawnedEntities) do
        if DoesEntityExist(entity) then
            local d = #(coords - GetEntityCoords(entity))
            if d < closestDist then
                closestDist = d
                closest     = entity
            end
        end
    end
    if closest then
        PickupPersistentProp(closest)
    else
        lib.notify({ title = 'None Found', description = 'No persistent prop within 10m.', type = 'error' })
    end
end, false)
