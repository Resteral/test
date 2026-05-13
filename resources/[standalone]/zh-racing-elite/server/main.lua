-- ZH Racing Elite: Server-Side Coordination
local queues = {
    ["vinewood"] = {},
    ["airport"] = {}
}

RegisterNetEvent('zh-racing:server:joinQueue', function(raceId)
    local src = source
    if not queues[raceId] then return end
    
    table.insert(queues[raceId], src)
    
    -- Notify all contestants in queue
    for _, playerSrc in ipairs(queues[raceId]) do
        TriggerClientEvent('qbx_core:client:Notify', playerSrc, "New racer joined. Total: " .. #queues[raceId], "success")
    end
    
    -- Auto-start if 5 players join (for demo)
    if #queues[raceId] >= 5 then
        StartRace(raceId)
    end
end)

function StartRace(raceId)
    local contestants = queues[raceId]
    if #contestants == 0 then return end
    
    for i, src in ipairs(contestants) do
        TriggerClientEvent('zh-racing:client:teleportToGrid', src, raceId, i)
    end
    
    -- Clear queue after start
    queues[raceId] = {}
end

-- Admin Command to Force Start
RegisterCommand('startrace', function(source, args)
    local raceId = args[1]
    if not raceId or not queues[raceId] then return end
    StartRace(raceId)
end, true)

print("^1[ZH Racing Elite]^7 Global Race Management System Online.")
