local isPhoneOpen = false
local currentTheme = 'default'

function TogglePhone(theme)
    if not isPhoneOpen then
        currentTheme = theme or 'default'
    end
    
    isPhoneOpen = not isPhoneOpen
    SetNuiFocus(isPhoneOpen, isPhoneOpen)
    SetNuiFocusKeepInput(false)
    
    if isPhoneOpen then
        local playerData = exports.qbx_core:GetPlayerData()
        local installedApps = (playerData and playerData.metadata and playerData.metadata['zh_installed_apps']) or {'phone', 'messages', 'banking', 'settings', 'appstore'}
        
        SendNUIMessage({ 
            action = 'openPhone',
            theme = currentTheme,
            installedApps = installedApps
        })
    else
        SendNUIMessage({ action = 'closePhone' })
    end
end

RegisterNUICallback('installApp', function(data, cb)
    TriggerServerEvent('zh-phone:server:installApp', data.id)
    cb('ok')
end)

-- Item Exports for Colored Phones
local function createPhoneExport(theme)
    return function(data, slot)
        TogglePhone(theme)
    end
end

exports('phone_gold', createPhoneExport('gold'))
exports('phone_obsidian', createPhoneExport('obsidian'))
exports('phone_ice', createPhoneExport('ice'))
exports('phone_emerald', createPhoneExport('emerald'))

RegisterCommand('tactical_phone', function()
    print("^2[ZH-Phone]^7 Toggling tactical device...")
    TogglePhone()
end)

RegisterKeyMapping('tactical_phone', 'Open Tactical Phone', 'keyboard', 'M')

print("^2[ZH-Phone]^7 System online. Tactical interface mapped to [M].")


RegisterNUICallback('closePhone', function()
    isPhoneOpen = false
    SetNuiFocus(false, false)
end)

RegisterNUICallback('getSyndicateData', function()
    lib.callback('zh-turfs:server:getUIData', false, function(data)
        if data then
            SendNUIMessage({ action = 'updateSyndicate', payload = data })
        end
    end)
end)

RegisterNUICallback('triggerNexus', function(data, cb)
    ExecuteCommand('nexus')
    cb('ok')
end)

RegisterNUICallback('requestDrone', function(data, cb)
    TriggerServerEvent('zh-drone:server:requestDelivery', data.type)
    cb({ success = true })
end)

RegisterNUICallback('collectBusiness', function(data, cb)
    TriggerServerEvent('zh-turfs:server:collectBusinessCash', data.id)
    SetTimeout(500, function()
        lib.callback('zh-turfs:server:getUIData', false, function(newData)
            SendNUIMessage({ action = 'updateSyndicate', payload = newData })
            cb('ok')
        end)
    end)
end)

RegisterNUICallback('setJob', function(data, cb)
    TriggerServerEvent('zh-phone:server:setJob', data.id)
    cb('ok')
end)

RegisterNUICallback('craftItem', function(data, cb)
    TriggerServerEvent('zh-phone:server:craftItem', data.id)
    cb('ok')
end)

RegisterNUICallback('purchaseSoftware', function(data, cb)
    TriggerServerEvent('zh-phone:server:purchaseSoftware', data.id, data.price)
    cb('ok')
end)

-- New Functional Callbacks
RegisterNUICallback('openBanking', function(data, cb)
    TogglePhone()
    ExecuteCommand('bank')
    cb('ok')
end)

RegisterNUICallback('openHousing', function(data, cb)
    TogglePhone()
    TriggerEvent('zh-housing:client:openMenu')
    cb('ok')
end)

RegisterNUICallback('spawnHouse', function(data, cb)
    local isNear = exports['zh-housing-oasis']:IsNearAnyHouse()
    if isNear then
        TriggerEvent('zh-housing:client:spawnProperty')
        cb('ok')
    else
        exports.qbx_core:Notify("Signal Weak: You must be at a property entrance to initiate extraction.", "error")
        cb('error')
    end
end)

RegisterNUICallback('getBankData', function(data, cb)
    lib.callback('zh-phone:server:getBankData', false, function(res)
        cb(res)
    end)
end)

RegisterNUICallback('depositBitcoin', function(data, cb)
    lib.callback('zh-phone:server:depositBitcoin', false, function(res)
        cb(res)
    end)
end)

RegisterNUICallback('darkwebBuy', function(data, cb)
    lib.callback('zh-phone:server:darkwebBuy', false, function(res)
        cb(res)
    end, data)
end)

RegisterNUICallback('getGroups', function(data, cb)
    cb({ 
        total = 12, 
        groups = {
            { name = "Oasis Squad", members = 3 },
            { name = "Davis Ops", members = 2 }
        } 
    })
end)

RegisterNUICallback('setGPS', function(data, cb)
    local x, y = tonumber(data.x), tonumber(data.y)
    if x and y then
        SetNewWaypoint(x, y)
        exports.qbx_core:Notify("Waypoint set: " .. (data.label or "Location"), "success")
    end
    cb('ok')
end)

RegisterNUICallback('getQuests', function(data, cb)
    lib.callback('zh-quests:server:getQuestData', false, function(quests)
        SendNUIMessage({ action = 'updateQuests', quests = quests })
        if cb then cb('ok') end
    end)
end)

RegisterNUICallback('programUSB', function(data, cb)
    local softwareId = data.id
    local count = exports.ox_inventory:Search('count', 'security_usb')
    
    if count <= 0 then
        lib.notify({title = 'Hardware Missing', description = 'A blank Security USB is required for programming.', type = 'error'})
        return cb('error')
    end

    -- Check if player has software license (metadata)
    local playerData = exports.qbx_core:GetPlayerData()
    local playerSoftware = (playerData and playerData.metadata and playerData.metadata['zh_software']) or {}
    if not playerSoftware[softwareId] then
        lib.notify({title = 'Licensing Error', description = 'You do not own a license for this protocol.', type = 'error'})
        return cb('error')
    end

    if lib.progressBar({
        duration = 5000,
        label = 'Programming Cryptographic Payload...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' }
    }) then
        TriggerServerEvent('zh-phone:server:flashUSB', softwareId)
        cb('ok')
    else
        cb('cancel')
    end
end)

RegisterNetEvent('zh-phone:client:refreshQuests', function()
    if isPhoneOpen then
        lib.callback('zh-quests:server:getQuestData', false, function(quests)
            SendNUIMessage({ action = 'updateQuests', quests = quests })
        end)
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
    if isPhoneOpen then
        SendNUIMessage({ action = 'refreshBirdy' })
    end
end)

RegisterNUICallback('getMyGroupData', function(data, cb)
    local group = lib.callback.await('zh-groups:server:getMyGroup', false)
    cb({ group = group })
end)

RegisterNUICallback('createGroup', function(data, cb)
    TriggerServerEvent('zh-groups:server:createGroup', data.name)
    cb('ok')
end)

RegisterNUICallback('getLeaderboard', function(data, cb)
    local lb = lib.callback.await('zh-groups:server:getLeaderboard', false)
    cb(lb)
end)

RegisterNUICallback('getBusinessData', function(data, cb)
    local biz = lib.callback.await('zh-business:server:getAvailable', false)
    cb(biz)
end)

RegisterNUICallback('buyBusiness', function(data, cb)
    TriggerServerEvent('zh-business:server:purchase', data.id)
    cb('ok')
end)

RegisterNUICallback('getHousingData', function(data, cb)
    local listings = lib.callback.await('zh-housing:server:getListings', false)
    cb(listings)
end)

RegisterNUICallback('buyHousing', function(data, cb)
    TriggerServerEvent('zh-housing:server:buyViaPhone', data.id)
    cb('ok')
end)

-- Tactical Callbacks
RegisterNUICallback('getGridData', function(data, cb)
    local gridData = lib.callback.await('zh-phone:server:getGridData', false)
    cb(gridData)
end)

RegisterNUICallback('getScanData', function(data, cb)
    local scanData = lib.callback.await('zh-phone:server:getScanData', false)
    cb(scanData)
end)

RegisterNUICallback('requestCrate', function(data, cb)
    TriggerServerEvent('zh-phone:server:requestCrate')
    cb({success = true})
end)

RegisterNetEvent('zh-phone:client:showNotification', function(title, msg)
    SendNUIMessage({
        action = 'showNotification',
        title = title,
        msg = msg
    })
end)
