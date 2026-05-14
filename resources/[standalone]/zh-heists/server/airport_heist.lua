-- ZH Heists: Airport Heist Server Logic
local inventory = exports.ox_inventory

RegisterNetEvent('zh-heists:server:spawnAirportGuards', function()
    local src = source
    -- Use the tactical guard engine from guards.lua
    TriggerClientEvent('zh-heists:client:spawnAirportGuards', -1)
end)

RegisterNetEvent('zh-heists:server:airportAlarm', function()
    -- Trigger global police alert
    if exports['zh-police-dispatch'] then
        exports['zh-police-dispatch']:TriggerAlarm('LSIA Hangar 13', 'Unauthorized Hangar Breach')
    end

    -- Notify MRPD
    local players = exports.qbx_core:GetPlayers()
    for _, playerId in ipairs(players) do
        local player = exports.qbx_core:GetPlayer(playerId)
        if player and player.PlayerData.job.name == 'police' then
            TriggerClientEvent('qbx_core:client:Notify', playerId, "AIRPORT BREACH: LSIA Hangar 13 grid compromised. Cameras ONLINE.", "inform")
        end
    end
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
    
    -- Reward: Premium Payout (10-15 Briefcases) + Rare T3 Parts
    local count = math.random(10, 15)
    inventory:AddItem(src, 'cash_briefcase', count)
    
    -- Rare T3 Parts (High chance in Airport)
    local partChance = math.random(1, 100)
    if partChance > 70 then
        local t3Items = {'servo_module_t3', 'shoe_sole_t3', 'glove_mesh_t3'}
        inventory:AddItem(src, t3Items[math.random(1, #t3Items)], 1)
    end

    exports.qbx_core:Notify(src, "Air Shipment Delivered. The organization is pleased.", "success")
end)
