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

-- Business Builder Tool
RegisterCommand('createbiz', function()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    
    local input = lib.inputDialog('Establish New Business', {
        {type = 'input', label = 'Business Name', placeholder = 'e.g. Benny\'s Customs', required = true},
        {type = 'number', label = 'Purchase Price', icon = 'dollar-sign', required = true},
        {type = 'select', label = 'Revenue Type', options = {
            {value = 'mechanical', label = 'Mechanical (Repairs)'},
            {value = 'retail', label = 'Retail (Item Sales)'},
            {value = 'service', label = 'Service (Passive)'}
        }, required = true}
    })

    if not input then return end

    TriggerServerEvent('zh-turfs:server:registerBusiness', {
        label = input[1],
        price = input[2],
        type = input[3],
        coords = coords
    })
    lib.notify({title = 'Business Established', description = 'Commercial listing is now active.', type = 'success'})
end)

-- Business Blips Sync
RegisterNetEvent('zh-turfs:client:syncBusinesses', function(businesses)
    for _, biz in pairs(businesses) do
        local blip = AddBlipForCoord(biz.coords.x, biz.coords.y, biz.coords.z)
        SetBlipSprite(blip, 106) -- Business icon
        SetBlipScale(blip, 0.7)
        
        if biz.owner then
            SetBlipColour(blip, 3) -- Blue (Owned)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("BUSINESS: " .. biz.label)
            EndTextCommandSetBlipName(blip)
        else
            SetBlipColour(blip, 2) -- Green (For Sale)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("FOR SALE: " .. biz.label)
            EndTextCommandSetBlipName(blip)
        end
        SetBlipAsShortRange(blip, true)
    end
end)
