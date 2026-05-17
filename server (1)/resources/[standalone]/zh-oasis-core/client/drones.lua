local drone = nil
local crate = nil

RegisterNetEvent('zh-drone:client:spawnDelivery', function(type)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local spawnCoords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 50.0, 30.0)
    
    -- Request Drone Model
    local model = GetHashKey('prop_drone_static')
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(50) end
    drone = CreateObject(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, true, true, true)
    SetModelAsNoLongerNeeded(model)
    SetEntityLodDist(drone, 500)

    -- Request Crate Model
    local crateModel = GetHashKey('prop_box_tea01a')
    RequestModel(crateModel)
    while not HasModelLoaded(crateModel) do Wait(50) end
    crate = CreateObject(crateModel, spawnCoords.x, spawnCoords.y, spawnCoords.z - 0.5, true, true, true)
    SetModelAsNoLongerNeeded(crateModel)
    AttachEntityToEntity(crate, drone, 0, 0.0, 0.0, -0.3, 0.0, 0.0, 0.0, true, false, true, false, 2, true)
    
    -- Fly to Player
    lib.notify({ title = 'Drone Incoming', description = 'Aerial unit is approaching your current vector.', type = 'inform' })
    
    local arriving = true
    while arriving do
        local currentCoords = GetEntityCoords(drone)
        local dist = #(currentCoords - coords)
        
        if dist < 2.0 then
            arriving = false
        else
            local targetCoords = GetEntityCoords(ped) + vec3(0, 0, 3.0)
            local moveVec = (targetCoords - currentCoords) * 0.05
            SetEntityCoords(drone, currentCoords.x + moveVec.x, currentCoords.y + moveVec.y, currentCoords.z + moveVec.z)
            SetEntityHeading(drone, GetHeadingFromVector_2d(moveVec.x, moveVec.y))
        end
        Wait(5)
    end
    
    -- Drop Crate
    DetachEntity(crate, true, true)
    PlaceObjectOnGroundProperly(crate)
    lib.notify({ title = 'Package Delivered', description = 'Logistics unit has dropped the hardware. Collect it now.', type = 'success' })
    
    -- Add Interaction to Crate
    exports.ox_target:addLocalEntity(crate, {
        {
            name = 'pickup_crate',
            icon = 'fas fa-box-open',
            label = 'Collect Hardware',
            onSelect = function()
                TriggerServerEvent('zh-drone:server:pickupCrate')
                DeleteObject(crate)
                crate = nil
                
                -- Drone flies away
                SetTimeout(1000, function()
                    local away = true
                    while away do
                        local cur = GetEntityCoords(drone)
                        if cur.z > 500.0 then away = false else
                            SetEntityCoords(drone, cur.x, cur.y, cur.z + 0.5)
                        end
                        Wait(5)
                    end
                    DeleteObject(drone)
                    drone = nil
                end)
            end
        }
    })
end)
