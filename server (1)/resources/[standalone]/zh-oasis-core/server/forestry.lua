local qbx = exports.qbx_core

RegisterServerEvent('zh-oasis:server:finishChopping', function(coords)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local yieldMult = 1.0 -- Will handle mult in next step
    local baseCount = math.random(2, 5)
    local finalCount = math.floor(baseCount) -- Mult logic to be added
    exports.ox_inventory:AddItem(src, 'wood_plank', finalCount)
    
    exports['zh-oasis-hub']:AddXP(src, 50, 'Forestry & Harvesting')
    
    TriggerClientEvent('ox_lib:notify', src, {
        title = 'Timber Harvested',
        description = 'Collected ' .. finalCount .. ' Hardwood Planks from the sector.',
        type = 'success'
    })
end)
