local sprays = {} -- turfId -> { { coords, groupId, groupName, timestamp } }

RegisterNetEvent('zh-turfs:server:addSpray', function(turfId, coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = exports['zh-turf-elite']:GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId then 
        exports.qbx_core:Notify(src, 'You must be in a criminal group to mark territory!', 'error')
        return 
    end

    if not sprays[turfId] then sprays[turfId] = {} end
    
    -- Check for nearby sprays to prevent spam
    for _, s in ipairs(sprays[turfId]) do
        if #(coords - s.coords) < 5.0 then
            exports.qbx_core:Notify(src, 'This spot is already marked.', 'error')
            return
        end
    end

    table.insert(sprays[turfId], {
        coords = coords,
        groupId = groupId,
        groupName = group.name,
        timestamp = os.time()
    })

    -- Add influence/points
    exports['zh-turf-elite']:AddGroupPoints(groupId, 25)
    
    -- Update turf influence
    TriggerEvent('zh-turfs:server:activityInTurf', turfId, 10)
    
    exports.qbx_core:Notify(src, 'Territory marked! Group influence increased.', 'success')
    
    -- Sync to all clients
    TriggerClientEvent('zh-turfs:client:syncSprays', -1, sprays)
end)

-- Register the item as usable
exports.ox_inventory:registerHook('createItem', function(payload)
    if payload.item.name == 'spray_can' then
        -- This is just to ensure it's usable, but we use the export in client.lua
    end
end)
