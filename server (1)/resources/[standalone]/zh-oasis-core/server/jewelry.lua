local qbx = exports.qbx_core

RegisterServerEvent('zh-oasis:server:testDiamonds', function(targetId)
    local src = source
    local targetPlayer = qbx:GetPlayer(targetId)
    if not targetPlayer then return end

    -- Search target inventory for the equipped chain
    local chain = exports.ox_inventory:Search(targetId, 'slots', 'diamond_chain')
    local count = 0

    if chain and #chain > 0 then
        -- Find the one that is likely equipped or just the first one
        local metadata = chain[1].metadata
        count = metadata and metadata.diamonds or 50
    end

    TriggerClientEvent('zh-oasis:client:showDiamondResults', src, count)
end)

-- Command to give a chain with metadata for testing
RegisterCommand('giveicedchain', function(source, args)
    local count = tonumber(args[1]) or 100
    exports.ox_inventory:AddItem(source, 'diamond_chain', 1, { diamonds = count })
end, true)
