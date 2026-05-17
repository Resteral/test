local ghostLocations = {
    vector4(1202.8, -3101.4, 5.5, 0.0), -- Docks
    vector4(2557.4, 4662.2, 34.0, 0.0), -- Grapeseed
    vector4(-1102.1, 4923.1, 163.4, 0.0), -- Grapeseed Mountain
    vector4(966.3, -1862.3, 31.2, 0.0), -- Scrap Yard
    vector4(-135.4, 6202.3, 31.4, 0.0) -- Paleto Forest
}

local currentGhostIndex = 1
local playersFoundGhost = {}

-- Moving the Ghost every hour
CreateThread(function()
    while true do
        currentGhostIndex = math.random(1, #ghostLocations)
        TriggerClientEvent('zh-nexus:client:updateGhostLoc', -1, ghostLocations[currentGhostIndex])
        
        -- Notify players who have found him
        local clues = {
            "I've moved. Meet me where the ships go to die.",
            "New location established. Look for the rusted hulls.",
            "The frequency has changed. Find me at the scrap heap.",
            "I'm at the edge of the world now. Follow the salt.",
            "Industrial zone is hot. I've moved to the woods."
        }
        local clue = clues[currentGhostIndex] or "The signal has shifted. Find me."

        for cid, _ in pairs(playersFoundGhost) do
            local player = exports.qbx_core:GetPlayerByCitizenId(cid)
            if player then
                TriggerClientEvent('zh-phone:client:sendText', player.PlayerData.source, {
                    sender = 'The Ghost',
                    message = clue,
                    type = 'encrypted'
                })
            end
        end
        
        -- Sync to Web Dashboard
        TriggerEvent('zh-web-bridge:updatePuzzle', 'Ghost Protocol', currentGhostIndex, 100)
        
        Wait(3600000) -- 1 Hour
    end
end)

RegisterNetEvent('zh-nexus:server:foundGhost', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local cid = player.PlayerData.citizenid
    if not playersFoundGhost[cid] then
        playersFoundGhost[cid] = true
        exports.qbx_core:Notify(src, 'You have discovered the Ghost. His signal is now tracked in your phone.', 'success')
        exports.txAdmin:logger(('Player %s discovered the Blackmarket Ghost.'):format(GetPlayerName(src)))
    end
end)

lib.callback.register('zh-nexus:server:getGhostData', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false end
    
    return {
        found = playersFoundGhost[player.PlayerData.citizenid] or false,
        location = ghostLocations[currentGhostIndex]
    }
end)

-- Hotzone Car Accident Rewards
RegisterNetEvent('zh-nexus:server:lootHotzone', function()
    local src = source
    local reward = math.random(10000, 50000)
    exports.ox_inventory:AddItem(src, 'black_money', reward)
    exports.qbx_core:Notify(src, 'You recovered $' .. reward .. ' in laundered bills from the crash site.', 'success')
    exports.txAdmin:logger(('Player %s looted a Hotzone crash for $%s'):format(GetPlayerName(src), reward))
end)

-- Ghost Shop Handler
RegisterNetEvent('zh-nexus:server:buyGhostItem', function(item, price)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local blackMoneyCount = exports.ox_inventory:Search(src, 'count', 'black_money')
    
    if blackMoneyCount >= price then
        exports.ox_inventory:RemoveItem(src, 'black_money', price)
        exports.ox_inventory:AddItem(src, item, 1)
        exports.qbx_core:Notify(src, 'Transaction complete. The Ghost takes the laundered bills.', 'success')
        exports.txAdmin:logger(('Player %s bought %s from The Ghost for $%s (DIRTY)'):format(GetPlayerName(src), item, price))
    else
        exports.qbx_core:Notify(src, 'The Ghost only takes dirty laundry. You need more Black Money.', 'error')
    end
end)
