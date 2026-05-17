-- ============================================
-- CREW SYSTEM - Client
-- Crew UI, invite handling
-- ============================================
local MyCrew = nil
local pendingInvite = nil

-- ============================================
-- REQUEST ON SPAWN
-- ============================================
CreateThread(function()
    Wait(6000)
    TriggerServerEvent('cc:server:requestCrew')
end)

-- ============================================
-- SYNC CREW
-- ============================================
RegisterNetEvent('cc:client:syncCrew', function(crew)
    MyCrew = crew
    SendNUIMessage({
        action = 'syncCrew',
        crew = crew,
    })
end)

-- ============================================
-- CREW RESULTS
-- ============================================
RegisterNetEvent('cc:client:crewResult', function(success, msg)
    if success then
        SetNotificationTextEntry("STRING")
        AddTextComponentSubstringPlayerName("~g~" .. msg)
        DrawNotification(false, false)
    else
        SetNotificationTextEntry("STRING")
        AddTextComponentSubstringPlayerName("~r~" .. msg)
        DrawNotification(false, false)
    end

    SendNUIMessage({
        action = 'crewResult',
        success = success,
        message = msg,
    })
end)

-- ============================================
-- INVITE RECEIVED
-- ============================================
RegisterNetEvent('cc:client:crewInvite', function(crewId, crewName, inviterName)
    pendingInvite = crewId

    SendNUIMessage({
        action = 'crewInvite',
        crewId = crewId,
        crewName = crewName,
        inviterName = inviterName,
    })

    -- Also show GTA notification
    SetNotificationTextEntry("STRING")
    AddTextComponentSubstringPlayerName("~b~" .. inviterName .. " ~w~invited you to join ~y~" .. crewName)
    DrawNotification(false, false)

    -- Auto-expire after 30 seconds
    SetTimeout(30000, function()
        if pendingInvite == crewId then
            pendingInvite = nil
            SendNUIMessage({ action = 'crewInviteExpired' })
        end
    end)
end)

-- ============================================
-- NUI CALLBACKS
-- ============================================
RegisterNUICallback('createCrew', function(data, cb)
    TriggerServerEvent('cc:server:createCrew', data.name, data.tag)
    cb('ok')
end)

RegisterNUICallback('leaveCrew', function(data, cb)
    TriggerServerEvent('cc:server:leaveCrew')
    cb('ok')
end)

RegisterNUICallback('invitePlayer', function(data, cb)
    TriggerServerEvent('cc:server:invitePlayer', data.targetId)
    cb('ok')
end)

RegisterNUICallback('acceptInvite', function(data, cb)
    if pendingInvite then
        TriggerServerEvent('cc:server:acceptInvite', pendingInvite)
        pendingInvite = nil
    end
    cb('ok')
end)

RegisterNUICallback('declineInvite', function(data, cb)
    pendingInvite = nil
    cb('ok')
end)

RegisterNUICallback('setRank', function(data, cb)
    TriggerServerEvent('cc:server:setRank', data.identifier, data.rank)
    cb('ok')
end)

RegisterNUICallback('requestCrew', function(data, cb)
    TriggerServerEvent('cc:server:requestCrew')
    cb('ok')
end)

-- ============================================
-- EXPORTS
-- ============================================
exports('GetMyCrew', function()
    return MyCrew
end)
