-- Tactical Drone Delivery: Client Logic
local activeDrones = {}

RegisterNetEvent('zh-drone:client:spawnDelivery', function(itemData)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    -- Start drone from high up and 100m away
    local spawnCoords = playerCoords + vec3(math.random(-50, 50), math.random(-50, 50), 100.0)
    
    lib.requestModel(`prop_nano_drone`)
    local drone = CreateObject(`prop_nano_drone`, spawnCoords.x, spawnCoords.y, spawnCoords.z, false, false, false)
    SetEntityAsMissionEntity(drone, true, true)
    
    -- Sound Effect
    PlaySoundFromEntity(-1, "FLIGHT_DRONE_LOOP", drone, "DLC_BATTLE_HEIST_SOUNDS", true, 0)

    -- Move towards player
    local targetPos = playerCoords + vec3(0, 0, 15.0) -- Hover above player
    
    CreateThread(function()
        local dist = #(GetEntityCoords(drone) - targetPos)
        while dist > 1.5 do
            local currentPos = GetEntityCoords(drone)
            local direction = targetPos - currentPos
            local normDir = direction / #(direction)
            local newPos = currentPos + (normDir * 0.5) -- Speed
            
            SetEntityCoords(drone, newPos.x, newPos.y, newPos.z)
            SetEntityRotation(drone, 0.0, 0.0, GetHeadingFromVector_2d(normDir.x, normDir.y))
            
            dist = #(GetEntityCoords(drone) - targetPos)
            Wait(10)
        end
        
        -- Drop Box
        Wait(1000)
        local boxPos = GetEntityCoords(drone)
        lib.requestModel(`prop_cs_package_01`)
        local box = CreateObject(`prop_cs_package_01`, boxPos.x, boxPos.y, boxPos.z, true, true, true)
        SetActivateObjectPhysicsAsSoonAsItIsUnfrozen(box, true)
        SetEntityVelocity(box, 0.0, 0.0, -5.0)
        
        -- Create Target on Box
        exports.ox_target:addLocalEntity(box, {
            {
                name = 'collect_delivery',
                icon = 'fas fa-box-open',
                label = 'Secure Assets (' .. itemData.label .. ')',
                onSelect = function()
                    TriggerServerEvent('zh-drone:server:claimPackage', itemData)
                    DeleteEntity(box)
                end
            }
        })
        
        -- Drone flies away and deletes
        local escapePos = GetEntityCoords(drone) + vec3(0, 0, 100.0)
        local escDist = #(GetEntityCoords(drone) - escapePos)
        while escDist > 2.0 do
            local currentPos = GetEntityCoords(drone)
            local direction = escapePos - currentPos
            local normDir = direction / #(direction)
            SetEntityCoords(drone, currentPos + (normDir * 1.0))
            escDist = #(GetEntityCoords(drone) - escapePos)
            Wait(10)
        end
        DeleteEntity(drone)
    end)
end)
