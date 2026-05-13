local activeChain = nil

-- Example Chain Models (Accessory ID 7)
-- In a real setup, these would be your custom addon clothing IDs
local groupChains = {
    ['gold_syndicate'] = { drawable = 1, texture = 0 }, -- Example IDs
    ['diamond_king'] = { drawable = 2, texture = 1 }
}

RegisterNetEvent('zh-turfs:client:toggleChain', function(chainId)
    local playerPed = PlayerPedId()
    
    if activeChain == chainId then
        -- Remove chain
        SetPedComponentVariation(playerPed, 7, 0, 0, 0)
        activeChain = nil
        lib.notify({ description = 'Chain removed.', type = 'inform' })
    else
        -- Apply chain
        local cfg = groupChains[chainId]
        if cfg then
            SetPedComponentVariation(playerPed, 7, cfg.drawable, cfg.texture, 0)
            activeChain = chainId
            lib.notify({ title = 'Chain Equipped', description = 'You are now wearing the ' .. chainId .. ' piece.', type = 'success' })
        end
    end
end)

-- Command for admins to test drawable IDs
RegisterCommand('testchain', function(source, args)
    local drawable = tonumber(args[1]) or 0
    local texture = tonumber(args[2]) or 0
    SetPedComponentVariation(PlayerPedId(), 7, drawable, texture, 0)
    print('Testing Chain: Drawable ' .. drawable .. ' Texture ' .. texture)
end)
