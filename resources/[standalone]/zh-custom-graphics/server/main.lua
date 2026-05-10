-- Store applied graphics so late joiners can also see them
local activeVehicleGraphics = {}

RegisterNetEvent('zh-custom-graphics:server:applyGraphic')
AddEventHandler('zh-custom-graphics:server:applyGraphic', function(netId, url, originalTextureName)
    local src = source
    
    -- Store it in the server state
    activeVehicleGraphics[netId] = {
        url = url,
        texture = originalTextureName
    }
    
    -- Broadcast to all clients
    TriggerClientEvent('zh-custom-graphics:client:applyGraphic', -1, netId, url, originalTextureName)
end)

-- (Optional) If you want players who join late to load existing liveries, 
-- you would need an event they trigger when they spawn to fetch `activeVehicleGraphics`.
