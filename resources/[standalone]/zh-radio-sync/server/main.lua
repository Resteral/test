-- ZH Radio Sync: Server-Side Logic
RegisterNetEvent('zh-radio-sync:server:sendRadioText', function(frequency, message)
    local src = source
    local senderName = GetPlayerName(src)
    
    -- Broadcast to all players (clients will filter by frequency)
    TriggerClientEvent('zh-radio-sync:client:receiveRadioText', -1, senderName, frequency, message)
    
    -- Logging
    exports.txAdmin:logger(('Radio Text [%s]: %s: %s'):format(frequency, senderName, message))
end)
