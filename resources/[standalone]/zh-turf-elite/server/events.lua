local eventLocations = {
    { coords = vector3(-1180.0, -1550.0, 4.0), heading = 35.0 }, -- Beach side
    { coords = vector3(1170.0, 2650.0, 37.0), heading = 120.0 }, -- Harmony
    { coords = vector3(-2500.0, 3000.0, 32.0), heading = 270.0 } -- North GOH
}

local activeEvent = nil

CreateThread(function()
    while true do
        Wait(60000 * 30) -- Every 30 minutes
        if not activeEvent then
            local loc = eventLocations[math.random(1, #eventLocations)]
            StartCourierEvent(loc)
        end
    end
end)

function StartCourierEvent(loc)
    activeEvent = loc
    TriggerClientEvent('zh-turfs:client:startCourierEvent', -1, loc)
    
    TriggerClientEvent('ox_lib:notify', -1, {
        title = 'Dynamic Event',
        description = 'A high-value courier has crashed! Rival groups are moving in to secure the cash.',
        type = 'warning'
    })

    -- Auto-cleanup after 15 mins
    SetTimeout(60000 * 15, function()
        if activeEvent then
            activeEvent = nil
            TriggerClientEvent('zh-turfs:client:stopCourierEvent', -1)
        end
    end)
end

RegisterNetEvent('zh-turfs:server:claimCourierLoot', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if not activeEvent then return end

    local reward = math.random(15000, 35000)
    player.Functions.AddMoney('cash', reward, 'Courier crash loot')
    
    -- Bonus Points
    local groupId = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
    if groupId then exports['zh-turfs']:AddGroupPoints(groupId, 15) end

    activeEvent = nil
    TriggerClientEvent('zh-turfs:client:stopCourierEvent', -1)
    exports.qbx_core:Notify(src, 'You secured $' .. reward .. ' from the courier!', 'success')
end)
