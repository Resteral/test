-- ============================================================
-- OASIS_RADAR // SERVER-SIDE HANDLER
-- Broadcasts red zone player presence to all nearby clients
-- ============================================================

RegisterNetEvent('zh-oasis:server:playerInRedZone', function(isStealthed, zoneName)
    local src = source

    -- Broadcast to all other players so they can see this player on their radar
    for _, playerId in ipairs(GetPlayers()) do
        local pid = tonumber(playerId)
        if pid ~= src then
            TriggerClientEvent('zh-oasis:client:revealPlayerOnRadar', pid, src, not isStealthed)
        end
    end
end)
