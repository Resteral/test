local isPhoneOpen = false

RegisterCommand('phone', function()
    TogglePhone()
end)

RegisterKeyMapping('phone', 'Open Phone', 'keyboard', 'M')

RegisterCommand('fixcursor', function()
    SetNuiFocus(false, false)
    isPhoneOpen = false
    SendNUIMessage({ action = 'closePhone' })
    lib.notify({ title = 'UI Reset', description = 'NUI focus has been cleared.', type = 'inform' })
end)

RegisterKeyMapping('nexus_hub', 'Open Nexus Hub', 'keyboard', 'F1')

RegisterCommand('nexus_hub', function()
    if not isPhoneOpen then
        TogglePhone()
        SendNUIMessage({ action = 'openApp', appId = 'nexus' })
    end
end)

function TogglePhone()
    isPhoneOpen = not isPhoneOpen
    print('^2[zh-phone-elite] ^7Phone State: ' .. tostring(isPhoneOpen))
    
    SetNuiFocus(isPhoneOpen, isPhoneOpen)
    SetNuiFocusKeepInput(false)
    
    if isPhoneOpen then
        SendNUIMessage({ action = 'openPhone' })
    else
        SendNUIMessage({ action = 'closePhone' })
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
    end
end

RegisterNUICallback('closePhone', function()
    isPhoneOpen = false
    SetNuiFocus(false, false)
    print('^2[zh-phone-elite] ^7Phone Closed via NUI Callback')
end)

RegisterNUICallback('getSyndicateData', function()
    -- Fetch data from the ELITE turf resource
    lib.callback('zh-turfs:server:getUIData', false, function(data)
        if data then
            print('^2[zh-phone-elite] ^7Empire Data Received Successfully')
            SendNUIMessage({
                action = 'updateSyndicate',
                payload = data
            })
        else
            print('^1[zh-phone-elite] ^7FAILED to receive Empire data from server')
        end
    end)
end)

RegisterNUICallback('collectBusiness', function(data)
    TriggerServerEvent('zh-turfs:server:collectBusinessCash', data.id)
    -- Refresh data after a short delay
    SetTimeout(500, function()
        lib.callback('zh-turfs:server:getUIData', false, function(newData)
            SendNUIMessage({
                action = 'updateSyndicate',
                payload = newData
            })
        end)
    end)
end)

RegisterNUICallback('setJob', function(data)
    TriggerServerEvent('zh-phone:server:setJob', data.id)
end)

RegisterNUICallback('craftItem', function(data)
    TriggerServerEvent('zh-phone:server:craftItem', data.id)
end)

-- New Functional Callbacks
RegisterNUICallback('openBanking', function()
    TogglePhone() -- Close phone
    ExecuteCommand('bank') -- Open banking
end)

RegisterNUICallback('openHousing', function()
    TogglePhone() -- Close phone
    TriggerEvent('zh-housing:client:openMenu') -- Custom event for housing
end)

RegisterNUICallback('setGPS', function(data)
    local x, y = tonumber(data.x), tonumber(data.y)
    if x and y then
        SetNewWaypoint(x, y)
        exports.qbx_core:Notify("Waypoint set: " .. (data.label or "Location"), "success")
    else
        exports.qbx_core:Notify("Invalid coordinates received.", "error")
    end
end)

RegisterNetEvent('zh-phone:client:birdyNotification', function(author, message)
    lib.notify({
        title = 'BIRDY: ' .. author,
        description = message,
        icon = 'crow',
        type = 'inform',
        duration = 5000
    })
    PlaySoundFrontend(-1, "Event_Message_Inbound", "GTAO_FM_Events_Soundset", 1)
end)

RegisterNetEvent('zh-phone:client:refreshBirdy', function()
    if isPhoneOpen and currentApp == 'birdy' then
        SendNUIMessage({ action = 'refreshBirdy' })
    end
end)
