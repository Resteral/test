-- Tactical Bike Lifecycle Management
exports('useTacticalBike', function(data, slot)
    local playerPed = cache.ped
    local coords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 2.0, 0.0)
    local heading = GetEntityHeading(playerPed)
    
    lib.requestModel(`bmx`)
    local bike = CreateVehicle(`bmx`, coords.x, coords.y, coords.z, heading, true, false)
    SetEntityAsMissionEntity(bike, true, true)
    
    -- Register Interaction for Retrieval
    exports.ox_target:addLocalEntity(bike, {
        {
            name = 'pickup_bike',
            label = 'Fold & Carry Bike',
            icon = 'fas fa-bicycle',
            onSelect = function()
                if exports.ox_inventory:AddItem(1, 'tactical_bike', 1) then -- Simplified for testing
                    DeleteEntity(bike)
                    lib.notify({title = 'Gear Secured', description = 'Tactical bike folded and stowed.', type = 'success'})
                else
                    lib.notify({title = 'Capacity Full', description = 'You lack the space to stow this mobility asset.', type = 'error'})
                end
            end
        }
    })
    
    lib.notify({title = 'Deployment Successful', description = 'Tactical bike manifest at your location.', type = 'success'})
end)
