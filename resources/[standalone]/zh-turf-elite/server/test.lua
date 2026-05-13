RegisterCommand('testheists', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Give all heist tools
    local tools = {
        'hacking_laptop',
        'thermite',
        'drill_standard',
        'laser_cutter',
        'drill_diamond',
        'signal_jammer'
    }

    for _, tool in ipairs(tools) do
        exports.ox_inventory:AddItem(src, tool, 1)
    end

    exports.qbx_core:Notify(src, 'Heist testing kit received! Teleporting to PDM...', 'success')
    TriggerClientEvent('zh-turf-elite:client:teleport', src, vec3(-37.8, -1106.6, 27.2))
end)

RegisterCommand('gotopdm', function(source)
    TriggerClientEvent('zh-turf-elite:client:teleport', source, vec3(-37.8, -1106.6, 27.2))
end)

RegisterCommand('gotocasino', function(source)
    TriggerClientEvent('zh-turf-elite:client:teleport', source, vec3(991.6, -2.4, -156.0))
end)

RegisterCommand('gototrain', function(source)
    TriggerClientEvent('zh-turf-elite:client:teleport', source, vec3(2820.0, 4800.0, 48.0))
end)
