local planters = {}

-- Time Constants (in seconds)
local GROWTH_TIME = 600 -- 10 mins
local HARVEST_TIME = 900 -- 15 mins (Ready for Harvest)
local SEEDING_TIME = 1200 -- 20 mins (Ready for Seeds)
local DEAD_TIME = 1800 -- 30 mins (Death)

RegisterNetEvent('zh-weed:server:registerPlanter', function(coords, slotCoords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local pId = #planters + 1
    
    planters[pId] = {
        owner = player.PlayerData.citizenid,
        coords = coords,
        slots = {}
    }
    
    for i=1, 6 do
        planters[pId].slots[i] = {
            active = false,
            ready = false,
            phase = 'none',
            coords = slotCoords[i], -- Store precise world coords for the slot
            startTime = 0,
            water = 100,
            health = 100,
            status = '[Empty Spot]'
        }
    end
    
    TriggerClientEvent('zh-weed:client:updatePlants', -1, pId, planters[pId])
end)

CreateThread(function()
    while true do
        for pId, data in pairs(planters) do
            local updated = false
            for i=1, 6 do
                local slot = data.slots[i]
                if slot.active then
                    local elapsed = os.time() - slot.startTime
                    slot.water = math.max(0, slot.water - 1)
                    
                    if slot.water < 20 then
                        slot.health = math.max(0, slot.health - 2)
                    end

                    if slot.health <= 0 then
                        slot.status = '[DEAD - OVERHEATED]'
                        slot.phase = 'dead'
                        slot.ready = true -- Allow clearing it
                    elseif elapsed >= SEEDING_TIME then
                        slot.status = '[SEEDING PHASE - Ready for Seeds]'
                        slot.phase = 'seeding'
                        slot.ready = true
                    elseif elapsed >= HARVEST_TIME then
                        slot.status = '[PRIME HARVEST - Ready]'
                        slot.phase = 'harvest'
                        slot.ready = true
                    elseif elapsed >= GROWTH_TIME then
                        slot.status = '[FLOWERING STAGE - 80%]'
                        slot.phase = 'growing'
                    else
                        slot.status = ('[VEGETATIVE - %s%%]'):format(math.floor((elapsed/HARVEST_TIME)*100))
                        slot.phase = 'vegetative'
                    end
                    updated = true
                end
            end
            if updated then
                TriggerClientEvent('zh-weed:client:updatePlants', -1, pId, data)
            end
        end
        Wait(5000)
    end
end)

RegisterNetEvent('zh-weed:server:action', function(pId, slotId, action)
    local src = source
    local slot = planters[pId].slots[slotId]
    
    if action == 'plant' then
        if exports.ox_inventory:RemoveItem(src, 'weed_seed', 1) then
            slot.active = true
            slot.startTime = os.time()
            slot.health = 100
            slot.water = 100
            exports.qbx_core:Notify(src, 'Seed planted in slot #' .. slotId, 'success')
        end
    elseif action == 'water' then
        if exports.ox_inventory:RemoveItem(src, 'water_bottle', 1) then
            slot.water = math.min(100, slot.water + 50)
            exports.qbx_core:Notify(src, 'Plant hydrated.', 'success')
        end
    elseif action == 'maintain' then
        if exports.ox_inventory:RemoveItem(src, 'fertilizer', 1) then
            slot.health = math.min(100, slot.health + 30)
            exports.qbx_core:Notify(src, 'Plant health restored.', 'success')
        end
    end
    TriggerClientEvent('zh-weed:client:updatePlants', -1, pId, planters[pId])
end)

RegisterNetEvent('zh-weed:server:harvest', function(pId, slotId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local slot = planters[pId].slots[slotId]
    if not slot.ready then return end

    local isOwner = (planters[pId].owner == player.PlayerData.citizenid)
    
    if not isOwner then
        -- Alert Owner of theft
        local owner = exports.qbx_core:GetPlayerByCitizenId(planters[pId].owner)
        if owner then
            TriggerClientEvent('ox_lib:notify', owner.PlayerData.source, {
                title = 'CROP THEFT',
                description = 'Someone is stealing your harvest at the warehouse!',
                type = 'error'
            })
        end
    end

    if slot.phase == 'harvest' then
        local amount = math.random(5, 12)
        exports.ox_inventory:AddItem(src, 'weed_raw', amount)
        exports.qbx_core:Notify(src, isOwner and 'You harvested your crop.' or 'You stole ' .. amount .. ' units of prime bud!', 'success')
    elseif slot.phase == 'seeding' then
        local amount = math.random(2, 5)
        exports.ox_inventory:AddItem(src, 'weed_seed', amount)
        exports.qbx_core:Notify(src, 'The plant was over-ripe. You recovered ' .. amount .. ' seeds.', 'inform')
    end

    -- Reset Slot
    slot.active = false
    slot.ready = false
    slot.status = '[Empty Spot]'
    TriggerClientEvent('zh-weed:client:updatePlants', -1, pId, planters[pId])
end)
