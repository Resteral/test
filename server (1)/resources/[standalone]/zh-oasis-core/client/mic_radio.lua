-- OASIS_UNIFIED_CORE // BLUETOOTH_RADIO_BRIDGE
-- Bypasses the need for a physical radio item by bridging the Spectre Mic signal.

Citizen.CreateThread(function()
    while true do
        -- Search for the Spectre Mic manifest in the operative's gear grid
        local hasMic = false
        local success, count = pcall(function() return exports.ox_inventory:Search('count', 'bluetooth_mic') end)
        if success and count and count > 0 then
            hasMic = true
        end
        
        if hasMic then
            -- Authorize radio functionality (pma-voice bridge)
            -- This allows the operative to use the radio even without a 'radio' item.
            exports["pma-voice"]:setVoiceProperty("radioEnabled", true)
        else
            -- Check if they have a standard radio before disabling
            local hasRadio = false
            local successRadio, countRadio = pcall(function() return exports.ox_inventory:Search('count', 'radio') end)
            if successRadio and countRadio and countRadio > 0 then
                hasRadio = true
            end
            
            if not hasRadio then
                exports["pma-voice"]:setVoiceProperty("radioEnabled", false)
            end
        end
        
        Wait(5000) -- Heartbeat check
    end
end)

-- Tactical Interaction: Synchronizing the Spectre Mic
exports('useBluetoothMic', function(data, slot)
    local ped = PlayerPedId()
    
    -- Play the Blender-designed 'Mic Tap' animation via the Procedural Bridge
    TriggerEvent('zh-oasis:client:playProcedural', 'zh_mic_sync')
    
    -- Open the Radio UI manifest (e.g., npwd-radio or custom)
    ExecuteCommand('radio') 
    
    lib.notify({ 
        title = 'SIGNAL_LINKED', 
        description = 'Spectre Micro-Link synchronized with local frequencies.', 
        type = 'success' 
    })
end)
