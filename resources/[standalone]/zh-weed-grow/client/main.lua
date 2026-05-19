-- ============================================================
-- ZH WEED GROW: Client-Side Plant Visuals & Interaction
-- ============================================================

local plantEntities = {}  -- plantId -> entity handle
local plantData = {}      -- plantId -> plant state from server
local plantTargets = {}   -- plantId -> ox_target zone id

-- ============================================================
-- USE ITEM: Place pot on the ground
-- ============================================================
exports('usePot', function(data, slot)
    local ped = cache.ped
    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.0, 0.0)
    local groundZ = coords.z

    -- Raycast to find ground level
    local retval, hit, endCoords = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 2.0, false)
    if retval then
        groundZ = endCoords

-- TESTING COMMAND
RegisterCommand('testweed', function()
    local ped = PlayerPedId()
    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.0, 0.0)
    local _, _, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 2.0, false)
    
    TriggerServerEvent('zh-weed-grow:server:testSpawn', vec3(coords.x, coords.y, groundZ))
end)
    end

    -- Place animation
    if lib.progressBar({
        duration = 2000,
        label = 'Placing pot...',
        useWhileDead = false,
        canCancel = true,
        anim = {
            dict = 'anim@heists@narcotics@trash',
            clip = 'drop_front'
        }
    }) then
        TriggerServerEvent('zh-weed-grow:server:placePot', vec3(coords.x, coords.y, groundZ))
    end
end)

-- ============================================================
-- SPAWN PLANT PROP IN WORLD
-- ============================================================
RegisterNetEvent('zh-weed-grow:client:spawnPlant', function(plantId, plant)
    plantData[plantId] = plant
    SpawnPlantProp(plantId, plant)
    SetupPlantTarget(plantId, plant)
end)

function SpawnPlantProp(plantId, plant)
    -- Delete old entity if exists
    if plantEntities[plantId] and DoesEntityExist(plantEntities[plantId]) then
        DeleteEntity(plantEntities[plantId])
    end

    local propModel = Config.Props[plant.phase]
    if not propModel then propModel = Config.Props.pot_empty end

    lib.requestModel(propModel)
    local obj = CreateObject(propModel, plant.coords.x, plant.coords.y, plant.coords.z, false, false, false)
    SetEntityAsMissionEntity(obj, true, true)
    PlaceObjectOnGroundProperly(obj)
    FreezeEntityPosition(obj, true)

    -- Scale seedlings smaller
    if plant.phase == 'seedling' then
        SetEntityAlpha(obj, 200, false) -- Slightly transparent to look young
    end

    plantEntities[plantId] = obj
end

-- ============================================================
-- CHECK PLANT STATUS MENU
-- ============================================================
function CheckPlantStatus(plantId)
    local stats = lib.callback.await('zh-weed-grow:server:getPlantStats', false, plantId)
    if not stats then
        lib.notify({ title = 'Plant Status', description = 'Not yet planted.', type = 'inform' })
        return
    end

    local options = {}

    options[#options+1] = {
        title = 'Growth Stage',
        description = stats.statusText,
        icon = 'fas fa-seedling',
        progress = stats.progress,
        color = stats.progress >= 100 and '#22c55e' or '#3b82f6',
        readOnly = true
    }

    options[#options+1] = {
        title = 'Time Grown',
        description = stats.minutes .. ' minutes, ' .. stats.seconds .. ' seconds',
        icon = 'fas fa-clock',
        readOnly = true
    }

    options[#options+1] = {
        title = 'Hydration Level',
        description = stats.watered and 'Plant is well watered.' or 'Needs water!',
        icon = 'fas fa-droplet',
        color = stats.watered and '#3b82f6' or '#ef4444',
        readOnly = true
    }

    options[#options+1] = {
        title = 'Fertilizer Applied',
        description = stats.fertilized and 'Yes - Yield will be boosted.' or 'No fertilizer applied.',
        icon = 'fas fa-flask',
        color = stats.fertilized and '#a855f7' or '#9ca3af',
        readOnly = true
    }

    -- Temperature Display addition
    options[#options+1] = {
        title = 'Temperature Status',
        description = 'Ideal temp range: 70°F - 85°F',
        icon = 'fas fa-temperature-half',
        color = '#fbbf24',
        readOnly = true,
        metadata = {
            { label = 'Current Temp', value = (stats.temp or 75) .. '°F' }
        }
    }

    lib.registerContext({
        id = 'weed_plant_status',
        title = 'Plant Statistics',
        options = options
    })
    lib.showContext('weed_plant_status')
end

-- ============================================================
-- OX_TARGET INTERACTION ZONES
-- ============================================================
function SetupPlantTarget(plantId, plant)
    -- Remove old target if exists
    if plantTargets[plantId] then
        exports.ox_target:removeZone(plantTargets[plantId])
    end

    local options = GetPlantOptions(plantId, plant)

    plantTargets[plantId] = exports.ox_target:addSphereZone({
        coords = vec3(plant.coords.x, plant.coords.y, plant.coords.z),
        radius = Config.InteractRadius,
        options = options
    })
end

function GetPlantOptions(plantId, plant)
    local options = {}

    if plant.phase == 'pot_empty' then
        options[#options+1] = {
            label = 'Add Soil',
            icon = 'fas fa-mound',
            onSelect = function()
                DoPlantAction('addSoil', plantId, 'Adding soil...')
            end
        }
        options[#options+1] = {
            label = 'Pick Up Pot',
            icon = 'fas fa-hand',
            onSelect = function()
                DoPlantAction('destroy', plantId, 'Picking up pot...')
            end
        }
    elseif plant.phase == 'pot_soil' then
        options[#options+1] = {
            label = 'Plant Seed',
            icon = 'fas fa-seedling',
            onSelect = function()
                DoPlantAction('plantSeed', plantId, 'Planting seed...')
            end
        }
        options[#options+1] = {
            label = 'Pick Up Pot',
            icon = 'fas fa-hand',
            onSelect = function()
                DoPlantAction('destroy', plantId, 'Picking up pot...')
            end
        }
    elseif plant.phase == 'seedling' or plant.phase == 'growing' then
        options[#options+1] = {
            label = 'Water Plant',
            icon = 'fas fa-droplet',
            onSelect = function()
                DoPlantAction('water', plantId, 'Watering plant...')
            end
        }
        options[#options+1] = {
            label = 'Fertilize',
            icon = 'fas fa-flask',
            onSelect = function()
                DoPlantAction('fertilize', plantId, 'Applying fertilizer...')
            end
        }
        options[#options+1] = {
            label = 'Harvest Early',
            icon = 'fas fa-scissors',
            onSelect = function()
                -- Confirm early harvest
                local confirm = lib.alertDialog({
                    header = 'Harvest Early?',
                    content = 'The plant isn\'t fully grown yet. You\'ll get much less weed. Are you sure?',
                    centered = true,
                    cancel = true
                })
                if confirm == 'confirm' then
                    DoPlantAction('harvest', plantId, 'Harvesting early...')
                end
            end
        }
        options[#options+1] = {
            label = 'Check Status',
            icon = 'fas fa-magnifying-glass',
            onSelect = function()
                CheckPlantStatus(plantId)
            end
        }
        options[#options+1] = {
            label = 'Destroy Plant',
            icon = 'fas fa-trash',
            onSelect = function()
                DoPlantAction('destroy', plantId, 'Destroying plant...')
            end
        }
    elseif plant.phase == 'mature' then
        options[#options+1] = {
            label = 'Harvest Buds',
            icon = 'fas fa-cannabis',
            onSelect = function()
                DoPlantAction('harvest', plantId, 'Harvesting buds...')
            end
        }
        options[#options+1] = {
            label = 'Water Plant',
            icon = 'fas fa-droplet',
            onSelect = function()
                DoPlantAction('water', plantId, 'Watering plant...')
            end
        }
        options[#options+1] = {
            label = 'Let it Seed (Wait)',
            icon = 'fas fa-clock',
            onSelect = function()
                lib.notify({ title = 'Patience', description = 'Leave it alone for a few more minutes to get seeds.', type = 'inform' })
            end
        }
        options[#options+1] = {
            label = 'Check Status',
            icon = 'fas fa-magnifying-glass',
            onSelect = function()
                CheckPlantStatus(plantId)
            end
        }
    elseif plant.phase == 'seeding' then
        options[#options+1] = {
            label = 'Harvest Seeds & Buds',
            icon = 'fas fa-cannabis',
            onSelect = function()
                DoPlantAction('harvest', plantId, 'Collecting seeds and buds...')
            end
        }
        options[#options+1] = {
            label = 'Check Status',
            icon = 'fas fa-magnifying-glass',
            onSelect = function()
                CheckPlantStatus(plantId)
            end
        }
    elseif plant.phase == 'dead' then
        options[#options+1] = {
            label = 'Remove Dead Plant',
            icon = 'fas fa-skull',
            onSelect = function()
                DoPlantAction('destroy', plantId, 'Removing dead plant...')
            end
        }
    end

    return options
end

-- ============================================================
-- PLANT ACTION WITH ANIMATION
-- ============================================================
function DoPlantAction(action, plantId, label)
    local animDict = 'anim@heists@narcotics@trash'
    local animClip = 'drop_front'
    local duration = 3000

    if action == 'water' then
        animDict = 'mp_player_intdrink'
        animClip = 'loop_bottle'
        duration = 4000
    elseif action == 'fertilize' then
        animDict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@'
        animClip = 'weed_stand_checkitem_lookat_hi_npc'
        duration = 5000
    elseif action == 'harvest' then
        animDict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@'
        animClip = 'weed_stand_checkitem_lookat_hi_npc'
        duration = 8000
    elseif action == 'addSoil' or action == 'plantSeed' then
        duration = 3000
    end

    if lib.progressBar({
        duration = duration,
        label = label,
        useWhileDead = false,
        canCancel = true,
        anim = { dict = animDict, clip = animClip }
    }) then
        if action == 'addSoil' then
            TriggerServerEvent('zh-weed-grow:server:addSoil', plantId)
        elseif action == 'plantSeed' then
            TriggerServerEvent('zh-weed-grow:server:plantSeed', plantId)
        elseif action == 'water' then
            TriggerServerEvent('zh-weed-grow:server:waterPlant', plantId)
        elseif action == 'fertilize' then
            TriggerServerEvent('zh-weed-grow:server:fertilizePlant', plantId)
        elseif action == 'harvest' then
            TriggerServerEvent('zh-weed-grow:server:harvestPlant', plantId)
        elseif action == 'destroy' then
            TriggerServerEvent('zh-weed-grow:server:destroyPlant', plantId)
        end
    end
end

-- ============================================================
-- UPDATE PLANT (phase change from server)
-- ============================================================
RegisterNetEvent('zh-weed-grow:client:updatePlant', function(plantId, plant)
    local oldPhase = plantData[plantId] and plantData[plantId].phase or nil
    plantData[plantId] = plant

    -- Re-spawn prop if phase changed
    if oldPhase ~= plant.phase then
        SpawnPlantProp(plantId, plant)
    end

    -- Rebuild target options for new phase
    SetupPlantTarget(plantId, plant)
end)

-- ============================================================
-- REMOVE PLANT (harvested/destroyed)
-- ============================================================
RegisterNetEvent('zh-weed-grow:client:removePlant', function(plantId)
    -- Delete entity
    if plantEntities[plantId] and DoesEntityExist(plantEntities[plantId]) then
        DeleteEntity(plantEntities[plantId])
    end
    plantEntities[plantId] = nil

    -- Remove target zone
    if plantTargets[plantId] then
        exports.ox_target:removeZone(plantTargets[plantId])
        plantTargets[plantId] = nil
    end

    plantData[plantId] = nil
end)

-- ============================================================
-- WATER PARTICLE EFFECT
-- ============================================================
RegisterNetEvent('zh-weed-grow:client:waterEffect', function(plantId)
    local entity = plantEntities[plantId]
    if not entity or not DoesEntityExist(entity) then return end

    local coords = GetEntityCoords(entity)
    RequestNamedPtfxAsset('core')
    while not HasNamedPtfxAssetLoaded('core') do Wait(10) end
    SetPtfxAssetNextCall('core')
    local fx = StartParticleFxLoopedAtCoord('ent_sht_water', coords.x, coords.y, coords.z + 0.5, 0.0, 0.0, 0.0, 0.5, false, false, false, false)

    SetTimeout(3000, function()
        StopParticleFxLooped(fx, false)
    end)
end)

-- ============================================================
-- CLEANUP ON RESOURCE STOP
-- ============================================================
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
-- ============================================================
-- FLOATING UI 3D TEXT FOR PLANTS
-- ============================================================
local function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if not onScreen then return end

    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
    
    local factor = (string.len(text)) / 370
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 150)
end

CreateThread(function()
    while true do
        local wait = 1000
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)

        for plantId, entity in pairs(plantEntities) do
            if DoesEntityExist(entity) then
                local plantPos = GetEntityCoords(entity)
                local dist = #(pos - plantPos)

                -- Only draw if within 5 meters
                if dist < 5.0 then
                    wait = 0
                    local plantInfo = plantData[plantId]
                    if plantInfo then
                        local text = string.upper(plantInfo.phase)
                        
                        -- Add Water info if it's growing
                        if plantInfo.phase ~= 'pot_empty' and plantInfo.phase ~= 'pot_soil' then
                            local waterTxt = plantInfo.stats.watered and "~b~Watered" or "~r~Needs Water"
                            local tempTxt = "~y~" .. (plantInfo.stats.temp or 75) .. "°F"
                            text = text .. "\\n" .. waterTxt .. " | " .. tempTxt
                            
                            if plantInfo.stats.fertilized then
                                text = text .. "\\n~p~Fertilized"
                            end
                        end
                        
                        DrawText3D(plantPos.x, plantPos.y, plantPos.z + 0.8, text)
                    end
                end
            end
        end
        Wait(wait)
    end
end)

        for plantId, entity in pairs(plantEntities) do
            if DoesEntityExist(entity) then
                DeleteEntity(entity)
            end
        end
        for plantId, zoneId in pairs(plantTargets) do
            exports.ox_target:removeZone(zoneId)
        end
        plantEntities = {}
        plantTargets = {}
        plantData = {}
    end
end)
