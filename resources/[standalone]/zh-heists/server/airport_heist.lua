-- ZH Heists: Airport Heist Server Logic
local inventory = exports.ox_inventory

RegisterNetEvent('zh-heists:server:spawnAirportGuards', function()
    local src = source
    -- Spawn Tactical AI Guards (Placeholder coords)
    local guardCoords = {
        vec4(-1245.0, -3400.0, 14.0, 90.0),
        vec4(-1235.0, -3415.0, 14.0, 180.0),
        vec4(-1250.0, -3420.0, 14.0, 270.0)
    }

    for _, coords in ipairs(guardCoords) do
        -- Logic to spawn a hostile NPC (Requires custom AI resource or simple ped spawn)
        -- Using a notification for now to simulate the spawn
    end
    
    exports.qbx_core:Notify(src, "SECURITY ALERT: Tactical response units deployed at LSIA.", "error")
end)

RegisterNetEvent('zh-heists:server:spawnGetawayPlane', function(coords)
    local src = source
    -- Spawn Velum for getaway
    local veh = CreateVehicleServerSetter(`velum2`, 'plane', coords.x, coords.y, coords.z, coords.w)
    exports.qbx_core:Notify(src, "Getaway aircraft cleared for takeoff. Head to Sandy Shores.", "inform")
end)

RegisterNetEvent('zh-heists:server:finishCargoGetaway', function()
    local src = source
    local playerVeh = GetVehiclePedIsIn(GetPlayerPed(src), false)
    
    -- Delete Plane
    DeleteEntity(playerVeh)
    
    -- Reward: Premium Payout (10-15 Briefcases)
    local count = math.random(10, 15)
    if inventory:AddItem(src, 'cash_briefcase', count) then
        exports.qbx_core:Notify(src, "Air Shipment Delivered. The organization is pleased.", "success")
        -- Significant Syndicate Profit
    else
        exports.qbx_core:Notify(src, "Deliver failed. Cargo lost in transit.", "error")
    end
end)
