local supplyDropCoords = {
    vector3(1730.0, 3270.0, 41.0), -- Sandy Airfield
    vector3(1200.0, -3100.0, 5.5), -- Docks
    vector3(-440.0, 6000.0, 31.0), -- Paleto
    vector3(2500.0, 4800.0, 34.0)  -- Power Station
}

local currentDrop = nil

CreateThread(function()
    while true do
        Wait(60000 * 45) -- Every 45 minutes
        
        local coords = supplyDropCoords[math.random(1, #supplyDropCoords)]
        SpawnSupplyDrop(coords)
    end
end)

function SpawnSupplyDrop(coords)
    if currentDrop then
        -- Cleanup old drop if it exists
        TriggerClientEvent('zh-turfs:client:removeSupplyDrop', -1)
    end

    currentDrop = coords
    TriggerClientEvent('zh-turfs:client:spawnSupplyDrop', -1, coords)
    
    TriggerClientEvent('ox_lib:notify', -1, {
        title = 'Illegal Supply Drop',
        description = 'An unverified cargo crate has been spotted in the area. Check your map!',
        type = 'warning'
    })
end

RegisterNetEvent('zh-turfs:server:claimSupplyDrop', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Loot Table
    local loot = {
        { item = 'pure_meth', amount = math.random(5, 10) },
        { item = 'drill_diamond', amount = 1 },
        { item = 'laser_cutter', amount = 1 },
        { item = 'electronic_scrap', amount = 30 }
    }

    for _, l in ipairs(loot) do
        exports.ox_inventory:AddItem(src, l.item, l.amount)
    end

    local groupId = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
    if groupId then exports['zh-turfs']:AddGroupPoints(groupId, 30) end

    exports.qbx_core:Notify(src, 'You successfully claimed the supply drop!', 'success')
    currentDrop = nil
    TriggerClientEvent('zh-turfs:client:removeSupplyDrop', -1)
end)
