-- Ransom Messenger Logic
RegisterNetEvent('zh-phone:client:receiveLocation', function(data)
    -- This event handles the incoming coordinate manifest
    -- It can be used to auto-set waypoint or store in a 'Saved Locations' app
    SetNewWaypoint(data.x, data.y)
    lib.notify({
        title = 'BIRDY: DATA_LINK',
        description = 'Tactical coordinates manifest in your GPS: ' .. data.label,
        type = 'inform',
        icon = 'map-location-dot'
    })
end)

RegisterNetEvent('zh-phone:client:birdyNotification', function(author, message)
    -- High-Fidelity BIRDY Notification (Clandestine Message)
    SendNUIMessage({
        action = 'showNotification',
        payload = {
            title = 'BIRDY: ' .. author,
            msg = message,
            icon = 'crow'
        }
    })
    
    -- Situational Audio for Clandestine Signal
    PlaySoundFrontend(-1, "Event_Message_Inbound", "GTAO_FM_Events_Soundset", 1)
end)

RegisterNetEvent('zh-phone:client:CustomNotification', function(data)
    -- Custom System Notifications (Threats, Logistics, Scrapping)
    SendNUIMessage({
        action = 'showNotification',
        payload = {
            title = data.title or 'NOTIFICATION',
            msg = data.content or data.message or '',
            icon = data.icon or 'bell',
            color = data.color or '#00ff41'
        }
    })
    
    PlaySoundFrontend(-1, "Event_Message_Inbound", "GTAO_FM_Events_Soundset", 1)
end)
