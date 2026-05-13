RegisterCommand('turfs', function()
    ToggleUI()
end)

-- F7 Shortcut for business management
RegisterKeyMapping('turfs', 'Open Turf/Group Menu', 'keyboard', 'F7')

function ToggleUI()
    isOpen = not isOpen
    SetNuiFocus(isOpen, isOpen)
    
    if isOpen then
        -- Request data from server
        lib.callback('zh-turfs:server:getUIData', false, function(data)
            SendNUIMessage({
                action = 'show',
                payload = data
            })
        end)
    else
        SendNUIMessage({ action = 'hide' })
    end
end

RegisterNUICallback('close', function()
    ToggleUI()
end)

RegisterNUICallback('createGroup', function(data)
    TriggerServerEvent('zh-turfs:server:createGroup', data.name)
end)

RegisterNUICallback('sendInvite', function(data)
    TriggerServerEvent('zh-turfs:server:sendInvite', data.id)
end)

RegisterNUICallback('setGps', function(data)
    lib.callback('zh-turfs:server:getTurfCoords', false, function(coords)
        if coords then
            SetNewWaypoint(coords.x, coords.y)
            lib.notify({ type = 'success', description = 'GPS set to turf area.' })
        end
    end, data.id)
end)

RegisterNUICallback('collectCash', function(data)
    TriggerServerEvent('zh-turfs:server:collectBusinessCash', data.id)
end)

RegisterNUICallback('setGpsToBiz', function(data)
    lib.callback('zh-turfs:server:getBusinessCoords', false, function(coords)
        if coords then
            SetNewWaypoint(coords.x, coords.y)
            lib.notify({ type = 'success', description = 'GPS set to business location.' })
        end
    end, data.id)
end)

RegisterNUICallback('buyUpgrade', function(data)
    TriggerServerEvent('zh-turfs:server:buyBusinessUpgrade', data.id)
end)

RegisterNUICallback('buyItem', function(data)
    TriggerServerEvent('zh-turfs:server:buyStoreItem', data.name)
end)

RegisterNetEvent('zh-turfs:client:updateUI', function()
    if isOpen then
        lib.callback('zh-turfs:server:getUIData', false, function(data)
            SendNUIMessage({
                action = 'show',
                payload = data
            })
        end)
    end
end)
