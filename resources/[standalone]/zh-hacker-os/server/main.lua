local activeTraces = {}

RegisterNetEvent('zh-hacker-os:server:cc_skim', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Siphon Funds ($100 - $500)
    local amount = math.random(100, 500)
    player.Functions.AddMoney('cash', amount, 'cc-skim')
    exports.qbx_core:Notify(src, 'Account breached. Successfully siphoned $' .. amount .. '.', 'success')

    -- Leave a Trace (Location of the hacker)
    local coords = GetEntityCoords(GetPlayerPed(src))
    local traceId = #activeTraces + 1
    activeTraces[traceId] = {
        id = traceId,
        coords = coords,
        time = os.time()
    }

    -- Global notification for other hackers/police
    TriggerClientEvent('zh-hacker-os:client:signalDetected', -1, coords)
    exports.txAdmin:logger(('Player %s performed a CC Skim at %s'):format(GetPlayerName(src), coords))
end)

lib.callback.register('zh-hacker-os:server:getActiveTraces', function()
    -- Only return traces from the last 15 minutes
    local validTraces = {}
    local now = os.time()
    for _, trace in pairs(activeTraces) do
        if now - trace.time < 900 then
            table.insert(validTraces, trace)
        end
    end
    return validTraces
end)
