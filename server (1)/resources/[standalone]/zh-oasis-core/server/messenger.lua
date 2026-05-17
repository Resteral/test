local qbx = exports.qbx_core

-- Blackmarket Manifest Location
local BlackmarketCoords = vec3(1205.5, -3115.1, 5.5)

RegisterCommand('request_blackmarket_intel', function(source)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    -- Simulate clandestine message from "THE_GHOST"
    TriggerClientEvent('zh-phone:client:birdyNotification', src, 'THE_GHOST', 'SIGNAL_DECRYPTED: This is my location. Do not be followed.')
    
    -- Send GPS Data to Phone
    TriggerClientEvent('zh-phone:client:receiveLocation', src, {
        label = 'BLACKMARKET_HUB',
        x = BlackmarketCoords.x,
        y = BlackmarketCoords.y
    })
end)

-- Auto-send intel for high-tier operatives on login
RegisterNetEvent('qbx_core:server:onPlayerLoaded', function(src)
    local player = qbx:GetPlayer(src)
    if player and player.PlayerData.metadata['zh_crypto_balance'] > 5000 then
        SetTimeout(10000, function()
            TriggerClientEvent('zh-phone:client:birdyNotification', src, 'THE_GHOST', 'SIGNAL_DECRYPTED: This is my location. Do not be followed.')
            TriggerClientEvent('zh-phone:client:receiveLocation', src, {
                label = 'BLACKMARKET_HUB',
                x = BlackmarketCoords.x,
                y = BlackmarketCoords.y
            })
        end)
    end
end)

-- Operative Directory Sync
RegisterNetEvent('zh-oasis:server:requestSIMDirectory', function()
    local src = source
    local players = exports.qbx_core:GetPlayers()
    local contacts = {}

    for _, targetSrc in ipairs(players) do
        if targetSrc ~= src then
            local target = exports.qbx_core:GetPlayer(targetSrc)
            if target then
                table.insert(contacts, {
                    id = targetSrc,
                    name = target.PlayerData.charinfo.firstname .. " " .. target.PlayerData.charinfo.lastname,
                    online = true,
                    status = "READY_FOR_SYNC"
                })
            end
        end
    end

    TriggerClientEvent('zh-oasis:client:showSIMDirectory', src, contacts)
end)
