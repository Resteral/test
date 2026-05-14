local activeCallback = nil

-- Item Usage: Hacking USBs & Tracking Software
exports('phone_tracker', function(data, slot)
    local target, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 3.0, false)
    if not target then return lib.notify({title = 'Signal Lost', description = 'No target phone detected in range.', type = 'error'}) end
    
    if lib.progressBar({
        duration = 10000,
        label = 'Triangulating Phone Signal...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'cellphone@', clip = 'cellphone_text_in' }
    }) then
        TriggerServerEvent('zh-phone:server:trackTarget', GetPlayerServerId(target))
    end
end)

exports('hacking_usb', function(data, slot)
    local target, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 2.0, false)
    if not target then return lib.notify({title = 'Link Failure', description = 'No active NFC device found.', type = 'error'}) end

    lib.registerContext({
        id = 'phone_breach_menu',
        title = 'DIGITAL_BREACH // MOBILE_EXFIL',
        options = {
            {
                title = 'Clone SIM Card',
                description = 'Extract contacts and encrypted message history.',
                icon = 'sim-card',
                onSelect = function() StartPhoneHack(GetPlayerServerId(target), 'sim') end
            },
            {
                title = 'Remote Wire Transfer',
                description = 'Attempt to drain accessible banking funds.',
                icon = 'money-bill-transfer',
                onSelect = function() StartPhoneHack(GetPlayerServerId(target), 'bank') end
            },
            {
                title = 'Extract Map Markers',
                description = 'Download all stored GPS waypoints and markers.',
                icon = 'map-location-dot',
                onSelect = function() StartPhoneHack(GetPlayerServerId(target), 'markers') end
            },
            {
                title = 'Steal Encrypted Notes',
                description = 'Exfiltrate secure log entries and memos.',
                icon = 'note-sticky',
                onSelect = function() StartPhoneHack(GetPlayerServerId(target), 'notes') end
            },
            {
                title = 'Exfiltrate Intel',
                description = 'Download photos and location history.',
                icon = 'file-export',
                onSelect = function() StartPhoneHack(GetPlayerServerId(target), 'intel') end
            }
        }
    })
    lib.showContext('phone_breach_menu')
end)

function StartPhoneHack(serverId, type)
    TriggerEvent('zh-phone:client:startHackerGame', 'memory', 3, function(success)
        if success then
            TriggerServerEvent('zh-phone:server:completeBreach', serverId, type)
        else
            lib.notify({title = 'Security Breach', description = 'Target firewall detected interference. Source exposed.', type = 'error'})
        end
    end)
end

RegisterNetEvent('zh-phone:client:startHackerGame', function(type, difficulty, cb)
    activeCallback = cb
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'startHackerGame',
        type = type,
        difficulty = difficulty
    })
end)

RegisterNUICallback('hackerGameResult', function(data, cb)
    SetNuiFocus(false, false)
    if activeCallback then
        activeCallback(data.success)
        activeCallback = nil
    end
    cb('ok')
end)
