-- ZH Boosting Elite: Server-Side Coordination
local activeTrackers = {}

-- Register GPS Tracker as usable
exports.qbx_core:CreateUseableItem('gps_tracker', function(source)
    TriggerClientEvent('zh-boosting:client:useTracker', source)
end)

RegisterNetEvent('zh-boosting:server:registerTracker', function(plate, netId)
    local src = source
    activeTrackers[plate] = { netId = netId, owner = src }
    TriggerClientEvent('zh-boosting:client:updateTrackerBlip', src, plate, netId)
end)

-- Boosting Vehicle Spawn
RegisterNetEvent('zh-boosting:server:spawnBoostVehicle', function(model, coords, tier)
    local src = source
    local hash = GetHashKey(model)
    
    local veh = CreateVehicle(hash, coords.x, coords.y, coords.z, 0.0, true, true)
    while not DoesEntityExist(veh) do Wait(1) end
    
    local netId = NetworkGetNetworkIdFromEntity(veh)
    TriggerClientEvent('zh-boosting:client:setBoostData', src, netId, tier)
end)

print("^2[ZH Boosting Elite]^7 High-Tier Vehicle Network Online.")
