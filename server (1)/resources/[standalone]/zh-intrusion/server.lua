CreateThread(function()
    while GetResourceState('qbx_core') ~= 'started' do
        Wait(500)
    end
    Wait(500)

    -- Register Encrypted USB for CCTV / Door Hacks
    exports.qbx_core:CreateUseableItem('encrypted_usb', function(source, item)
        -- Trigger client to start hacking minigame near a door/camera
        TriggerClientEvent('zh-intrusion:client:useUSB', source, item.slot)
    end)

    -- Register Spraypaint Can for Gang Tagging & Extortion
    exports.qbx_core:CreateUseableItem('spraypaint', function(source, item)
        TriggerClientEvent('zh-intrusion:client:useSpraypaint', source, item.slot)
    end)

    -- Register Signal Scanner for tracking GPS coordinates
    exports.qbx_core:CreateUseableItem('signal_scanner', function(source, item)
        TriggerClientEvent('zh-intrusion:client:useScanner', source)
    end)
end)
