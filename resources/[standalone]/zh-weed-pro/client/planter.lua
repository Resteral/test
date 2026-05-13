local activePlants = {}

-- Spawning the 6-slot planter
RegisterNetEvent('zh-weed:client:placePlanter', function()
    local coords = GetEntityCoords(PlayerPedId())
    local forward = GetEntityForwardVector(PlayerPedId())
    local spawnPos = coords + forward * 2.0
    
    lib.requestModel(`prop_table_03`) 
    local planter = CreateObject(`prop_table_03`, spawnPos.x, spawnPos.y, spawnPos.z - 1.0, true, true, false)
    PlaceObjectOnGroundProperly(planter)
    FreezeEntityPosition(planter, true)
    
    local offsets = {
        vec3(-0.6, 0.3, 0.9), vec3(0.0, 0.3, 0.9), vec3(0.6, 0.3, 0.9),
        vec3(-0.6, -0.3, 0.9), vec3(0.0, -0.3, 0.9), vec3(0.6, -0.3, 0.9)
    }

    local slotCoords = {}
    for i=1, 6 do
        slotCoords[i] = GetOffsetFromEntityInWorldCoords(planter, offsets[i].x, offsets[i].y, offsets[i].z)
    end

    -- Register the 6 slots
    TriggerServerEvent('zh-weed:server:registerPlanter', GetEntityCoords(planter), slotCoords)
end)

RegisterNetEvent('zh-weed:client:updatePlants', function(planterId, plants)
    if not activePlants[planterId] then activePlants[planterId] = { props = {} } end
    
    local oldData = activePlants[planterId]
    activePlants[planterId] = plants
    activePlants[planterId].props = oldData.props or {}

    -- Handle Prop Spawning
    local stageModels = {
        ['vegetative'] = `prop_weed_02`,
        ['growing'] = `prop_weed_01`,
        ['harvest'] = `bkr_prop_weed_lrg_01a`,
        ['seeding'] = `bkr_prop_weed_lrg_01a`,
        ['dead'] = `prop_weed_01`
    }

    for i=1, 6 do
        local slot = plants.slots[i]
        local currentProp = activePlants[planterId].props[i]
        
        if slot.active and slot.phase ~= 'none' then
            local model = stageModels[slot.phase]
            if not currentProp or GetEntityModel(currentProp) ~= model then
                if currentProp then DeleteEntity(currentProp) end
                lib.requestModel(model)
                local p = CreateObject(model, slot.coords.x, slot.coords.y, slot.coords.z - 1.0, false, false, false)
                SetEntityCollision(p, false, false)
                activePlants[planterId].props[i] = p
                if slot.phase == 'dead' then SetEntityAlpha(p, 100, false) end
            end
        elseif not slot.active and currentProp then
            DeleteEntity(currentProp)
            activePlants[planterId].props[i] = nil
        end
    end
end)

-- Interaction Loop
CreateThread(function()
    while true do
        local sleep = 1500
        local playerCoords = GetEntityCoords(PlayerPedId())
        
        for pId, data in pairs(activePlants) do
            local dist = #(playerCoords - data.coords)
            if dist < 5.0 then
                sleep = 0
                for i=1, 6 do
                    local slotCoords = data.slots[i].coords
                    local sDist = #(playerCoords - slotCoords)
                    if sDist < 1.0 then
                        DrawText3D(slotCoords, data.slots[i].status)
                        if IsControlJustPressed(0, 38) then
                            InteractWithPlant(pId, i)
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

function InteractWithPlant(pId, slot)
    local plant = activePlants[pId].slots[slot]
    
    local options = {
        { title = 'Plant Seed', onSelect = function() TriggerServerEvent('zh-weed:server:action', pId, slot, 'plant') end, disabled = plant.active },
        { title = 'Water Plant', onSelect = function() TriggerServerEvent('zh-weed:server:action', pId, slot, 'water') end, disabled = not plant.active },
        { title = 'Maintain Health', onSelect = function() TriggerServerEvent('zh-weed:server:action', pId, slot, 'maintain') end, disabled = not plant.active },
        { title = 'Harvest', onSelect = function() StartHarvest(pId, slot) end, disabled = not plant.ready },
        { title = 'Pack Up Planter', onSelect = function() TriggerServerEvent('zh-weed:server:packUp', pId) end }
    }
    
    lib.registerContext({ id = 'plant_menu', title = 'Plant Slot #' .. slot, options = options })
    lib.showContext('plant_menu')
end

function StartHarvest(pId, slot)
    -- Multi-stage trimming minigame
    local success = lib.skillCheck({'easy', 'medium', 'medium', 'hard'}, {'w', 'a', 's', 'd'})
    if not success then
        exports.qbx_core:Notify('You damaged the buds while trimming!', 'error')
        return
    end

    if lib.progressBar({ duration = 5000, label = 'Trimming Buds...', useWhileDead = false, canCancel = true, anim = { dict = 'amb@world_human_gardener_plant@male@base', clip = 'base' } }) then
        TriggerServerEvent('zh-weed:server:harvest', pId, slot)
    end
end

function DrawText3D(coords, text)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextEntry("STRING")
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end
