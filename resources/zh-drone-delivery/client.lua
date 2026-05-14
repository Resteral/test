local function spawnDrone(coords, playerId)
    local droneModel = `p_cargo_chute_s` -- Temporary visual representation
    local drone = CreateObjectNoOffset(droneModel, coords.x, coords.y, coords.z + 50.0, true, true, false)
    
    SetEntityVelocity(drone, 0.0, 0.0, -5.0)
    
    CreateThread(function()
        local landed = false
        while not landed do
            Wait(500)
            local currentCoords = GetEntityCoords(drone)
            local ground, groundZ = GetGroundZFor_3dCoord(currentCoords.x, currentCoords.y, currentCoords.z, false)
            
            if currentCoords.z <= groundZ + 1.0 then
                landed = true
                DeleteObject(drone)
                
                -- Spawn the actual crate/backpack on the ground
                local crateModel = `prop_cs_backpack_01`
                local crate = CreateObject(crateModel, currentCoords.x, currentCoords.y, groundZ, true, true, true)
                PlaceObjectOnGroundProperly(crate)
                
                -- Add target to pick it up
                exports.ox_target:addLocalEntity(crate, {
                    {
                        name = 'pickup_heist_crate',
                        icon = 'fas fa-box-open',
                        label = 'Retrieve Heist Supplies',
                        onSelect = function()
                            TriggerServerEvent('zh-drone:server:pickupCrate')
                            DeleteObject(crate)
                        end
                    }
                })
                
                lib.notify({ title = 'Oasis Logistics', description = 'Tactical package delivered to your coordinates.', type = 'success' })
            end
        end
    end)
end

RegisterNetEvent('zh-drone:client:requestDrop', function()
    local playerPed = cache.ped
    local coords = GetEntityCoords(playerPed)
    
    lib.notify({ title = 'Oasis Logistics', description = 'Drone dispatched. ETA 10 seconds.', type = 'inform' })
    Wait(5000)
    spawnDrone(coords, cache.serverId)
end)

RegisterCommand('request_supplies', function()
    TriggerEvent('zh-drone:client:requestDrop')
end, false)

RegisterCommand('drone_backpack', function()
    TriggerServerEvent('zh-drone:server:requestBackpack')
end, false)
