-- ZH Boosting: Tactical Signal Jammer (GPS & Radio)
local isJamming = false

exports.qbx_core:CreateUseableItem('gps_jammer', function()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    
    if veh == 0 then
        return exports.qbx_core:Notify("Signal jammers must be deployed inside a vehicle.", "error")
    end
    
    if isJamming then
        return exports.qbx_core:Notify("Signal interference is already at maximum levels.", "error")
    end

    if lib.progressBar({
        duration = 5000,
        label = 'Calibrating Wide-Spectrum Jammer...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        lib.registerContext({
            id = 'jammer_mode',
            title = 'Tactical Jammer: Mode Select',
            options = {
                {
                    title = 'Initiate Signal Blackout',
                    description = 'Jam GPS and Radio frequencies.',
                    icon = 'wifi-slash',
                    onSelect = function() StartJamming(veh) end
                },
                {
                    title = 'Perform Acoustic Bug Sweep',
                    description = 'Search for covert eavesdropping devices.',
                    icon = 'microchip',
                    onSelect = function() TriggerServerEvent('zh-hacker:server:sweepBugs') end
                }
            }
        })
        lib.showContext('jammer_mode')
    end
end)

function StartJamming(veh)
    isJamming = true
    exports.qbx_core:Notify("SIGNAL LOST: GPS and Radio frequencies localized.", "success")
    
    -- Phase 1: GPS Jamming (Boosting Blip)
    -- This assumes the boosting script checks for 'isJamming' or similar flag
    TriggerEvent('zh-boosting:client:toggleJammer', true)
    
    -- Phase 2: Radio Jamming (PMA-Voice)
    local currentChannel = exports['pma-voice']:getRadioChannel()
    exports['pma-voice']:setRadioChannel(0) -- Disconnect from radio
    
    -- Phase 3: Visual/Audio Feedback
    AnimpostfxPlay("SwitchHUDMichaelIn", 0, false)
    
    -- Timer (5 Minutes)
    SetTimeout(300000, function()
        isJamming = false
        exports.qbx_core:Notify("Signal restored. Jammer battery depleted.", "inform")
        TriggerEvent('zh-boosting:client:toggleJammer', false)
        AnimpostfxStop("SwitchHUDMichaelIn")
        
        -- Restore radio if they were on one
        if currentChannel > 0 then
            exports['pma-voice']:setRadioChannel(currentChannel)
        end
    end)
end
