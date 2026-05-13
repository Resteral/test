local eventVeh = nil
local eventPed = nil
local eventBlip = nil
local eventRadius = nil

RegisterNetEvent('zh-turfs:client:startCourierEvent', function(data)
    -- Spawn Crashed Vehicle
    local model = `speedo`
    lib.requestModel(model)
    eventVeh = CreateVehicle(model, data.coords.x, data.coords.y, data.coords.z, data.heading, true, false)
    SetVehicleDamage(eventVeh, 0.0, 0.0, 1.0, 1000.0, 100.0, true)
    SetVehicleDoorsLocked(eventVeh, 2)
    SetVehicleEngineHealth(eventVeh, 0.0)
    
    -- Spawn Injured NPC
    local pedModel = `s_m_m_security_01`
    lib.requestModel(pedModel)
    eventPed = CreatePedInsideVehicle(eventVeh, 4, pedModel, -1, true, false)
    SetEntityHealth(eventPed, 0) -- Dead
    
    -- Create Redzone Blips
    eventBlip = AddBlipForCoord(data.coords.x, data.coords.y, data.coords.z)
    SetBlipSprite(eventBlip, 1)
    SetBlipColour(eventBlip, 1)
    SetBlipScale(eventBlip, 0.8)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Courier Crash Site")
    EndTextCommandSetBlipName(eventBlip)

    eventRadius = AddBlipForRadius(data.coords.x, data.coords.y, data.coords.z, 100.0)
    SetBlipColour(eventRadius, 1)
    SetBlipAlpha(eventRadius, 128)

    -- Redzone Zone Notification
    lib.zones.sphere({
        coords = data.coords,
        radius = 100.0,
        debug = false,
        onEnter = function()
            lib.notify({ title = 'Entering Redzone', description = 'You have entered a high-conflict area. KOS is permitted.', type = 'error' })
        end,
        onExit = function()
            lib.notify({ title = 'Leaving Redzone', description = 'You are now leaving the conflict area.', type = 'inform' })
        end
    })

    -- Interaction on the vehicle trunk
    exports.ox_target:addLocalEntity(eventVeh, {
        {
            name = 'loot_courier',
            icon = 'fas fa-briefcase',
            label = 'Pry Open Trunk',
            onSelect = function()
                LootCourier()
            end
        }
    })
end)

function LootCourier()
    -- Alert Police Immediately
    TriggerServerEvent('zh-turfs:server:callPolice', GetEntityCoords(eventVeh))

    if lib.progressBar({
        duration = 15000,
        label = 'Looting Courier Stash...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_bin_01' }
    }) then
        TriggerServerEvent('zh-turfs:server:claimCourierLoot')
    end
end

RegisterNetEvent('zh-turfs:client:stopCourierEvent', function()
    if eventBlip then RemoveBlip(eventBlip) end
    if eventRadius then RemoveBlip(eventRadius) end
    if eventVeh then 
        SetEntityAsMissionEntity(eventVeh, true, true)
        DeleteEntity(eventVeh) 
    end
    if eventPed then DeleteEntity(eventPed) end
end)

RegisterNetEvent('zh-turf-elite:client:teleport', function(coords)
    local playerPed = PlayerPedId()
    SetEntityCoords(playerPed, coords.x, coords.y, coords.z, false, false, false, true)
    print('[zh-turf-elite] Teleported to: ' .. tostring(coords))
end)
