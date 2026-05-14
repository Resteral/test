RegisterNetEvent('zh-world-me:server:shareMe', function(text, settings)
    local src = source
    local coords = GetEntityCoords(GetPlayerPed(src))
    TriggerClientEvent('zh-world-me:client:showMe', -1, src, text, settings)
end)
