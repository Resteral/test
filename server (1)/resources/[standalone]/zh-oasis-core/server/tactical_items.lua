local qbx = exports.qbx_core

RegisterServerEvent('zh-oasis:server:giveLoot', function(itemName, count)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    -- Add validation logic if needed (distance to nodes)
    exports.ox_inventory:AddItem(src, itemName, count)
    exports['zh-oasis-hub']:AwardXPByAction(src, 'tactical_extraction')
end)

RegisterServerEvent('zh-oasis:server:activateJammer', function()
    local src = source
    local coords = GetEntityCoords(GetPlayerPed(src))
    
    -- Notify nearby police or trigger a "blind spot" in dispatch
    TriggerClientEvent('zh-police:client:jammerActive', -1, coords, 60000)
    
    -- Consume Item
    exports.ox_inventory:RemoveItem(src, 'signal_jammer', 1)
    exports['zh-oasis-hub']:AwardXPByAction(src, 'jammer_deployment')
end)

RegisterServerEvent('zh-oasis:server:awardBioXP', function()
    exports['zh-oasis-hub']:AwardXPByAction(source, 'bio_stim_usage')
end)

RegisterServerEvent('zh-oasis:server:attachTracker', function(plate)
    local src = source
    -- Consume the tracker item
    exports.ox_inventory:RemoveItem(src, 'gps_tracker', 1)
    
    -- In a real scenario, this would store the tracked vehicle in a DB or memory
    -- and allow the player's phone/tablet to request its live coordinates.
    TriggerClientEvent('ox_lib:notify', src, { title = 'Tracking Init', description = 'Plate ' .. plate .. ' is now monitored.', type = 'success' })
end)

RegisterServerEvent('zh-oasis:server:packageDrugs', function(drugType)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local brickItem = (drugType == 'weed') and 'weed_brick' or 'coke_brick'
    local bagItem = (drugType == 'weed') and 'weed_baggy' or 'coke_small'
    
    local hasBrick = exports.ox_inventory:Search(src, 'count', brickItem)
    local hasBags = exports.ox_inventory:Search(src, 'count', 'empty_baggy')
    
    if hasBrick >= 1 and hasBags >= 10 then
        exports.ox_inventory:RemoveItem(src, brickItem, 1)
        exports.ox_inventory:RemoveItem(src, 'empty_baggy', 10)
        
        -- Give 10 individual bags back
        exports.ox_inventory:AddItem(src, bagItem, 10)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Packaged', description = 'Product weighed and divided successfully.', type = 'success' })
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Shortage', description = 'Insufficient bulk product or empty baggies.', type = 'error' })
    end
end)
