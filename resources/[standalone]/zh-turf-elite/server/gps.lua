local trackedVehicles = {} -- plate -> { groupId, entity }

RegisterNetEvent('zh-turfs:server:attachTracker', function(plate)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId then return end

    trackedVehicles[plate] = groupId
    exports.ox_inventory:RemoveItem(src, 'gps_tracker', 1)
    exports.qbx_core:Notify(src, 'GPS Tracker attached to vehicle [' .. plate .. ']', 'success')
    
    TriggerClientEvent('zh-turfs:client:syncTrackers', -1, trackedVehicles)
end)

RegisterNetEvent('zh-turfs:server:removeTracker', function(plate)
    local src = source
    if trackedVehicles[plate] then
        trackedVehicles[plate] = nil
        exports.qbx_core:Notify(src, 'GPS Tracker removed.', 'success')
        TriggerClientEvent('zh-turfs:client:syncTrackers', -1, trackedVehicles)
    end
end)

exports('GetTrackedVehicles', function()
    return trackedVehicles
end)
