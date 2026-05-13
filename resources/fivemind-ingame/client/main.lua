local isOpen = false
local isAuthed = false
local authData = nil
local nuiReady = false

function CloseUI()
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'toggle', open = false })
end

function OpenUI()
    if not nuiReady then
        print('[FiveMind] NUI not ready yet, cannot open panel')
        return
    end
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ type = 'toggle', open = true })
    if not isAuthed then
        TriggerServerEvent('fivemind:requestAuth')
    end
end

-- Toggle NUI
RegisterCommand('fivemind', function()
    if isOpen then CloseUI() else OpenUI() end
end, false)
RegisterKeyMapping('fivemind', 'Open FiveMind Panel', 'keyboard', 'F7')

-- ESC to close — ALWAYS runs to prevent stuck mouse
CreateThread(function()
    while true do
        if isOpen then
            -- Block ESC from opening pause menu
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 322, true) -- ESC alternate
            if IsDisabledControlJustPressed(0, 200) or IsDisabledControlJustPressed(0, 322) then
                CloseUI()
            end
            Wait(0)
        else
            -- Safety: ensure focus is released when closed (but not during pick/gizmo mode)
            if not isPicking and not gizmoActive then
                SetNuiFocus(false, false)
            end
            Wait(500)
        end
    end
end)

-- NUI ready callback — NUI tells us when HTML has loaded
RegisterNUICallback('nuiReady', function(_, cb)
    nuiReady = true
    print('[FiveMind] NUI ready')
    cb({ ok = true })
end)

-- Fallback: force nuiReady after 5 seconds in case HTML loaded but callback failed
CreateThread(function()
    Wait(5000)
    if not nuiReady then
        print('[FiveMind] NUI ready timeout — forcing ready state')
        nuiReady = true
    end
end)

-- Close from NUI
RegisterNUICallback('closeUI', function(_, cb)
    CloseUI()
    cb({ ok = true })
end)

-- Auth result from server
RegisterNetEvent('fivemind:authResult')
AddEventHandler('fivemind:authResult', function(ok, data)
    isAuthed = ok
    authData = data
    SendNUIMessage({ type = 'authResult', ok = ok, data = data })
end)

-- Data callbacks from server
RegisterNetEvent('fivemind:dashboardData')
AddEventHandler('fivemind:dashboardData', function(data)
    SendNUIMessage({ type = 'dashboardData', data = data })
end)

RegisterNetEvent('fivemind:playersData')
AddEventHandler('fivemind:playersData', function(data)
    SendNUIMessage({ type = 'playersData', data = data })
end)

RegisterNetEvent('fivemind:resourcesData')
AddEventHandler('fivemind:resourcesData', function(data)
    SendNUIMessage({ type = 'resourcesData', data = data })
end)

RegisterNetEvent('fivemind:consoleData')
AddEventHandler('fivemind:consoleData', function(data)
    SendNUIMessage({ type = 'consoleData', data = data })
end)

RegisterNetEvent('fivemind:aiResponse')
AddEventHandler('fivemind:aiResponse', function(data)
    SendNUIMessage({ type = 'aiResponse', data = data })
end)

RegisterNetEvent('fivemind:actionResult')
AddEventHandler('fivemind:actionResult', function(data)
    SendNUIMessage({ type = 'actionResult', data = data })
end)

-- Forward NUI callbacks to server
RegisterNUICallback('getDashboard', function(_, cb)
    TriggerServerEvent('fivemind:getDashboard')
    cb({ ok = true })
end)

RegisterNUICallback('getPlayers', function(_, cb)
    TriggerServerEvent('fivemind:getPlayers')
    cb({ ok = true })
end)

RegisterNUICallback('kickPlayer', function(data, cb)
    TriggerServerEvent('fivemind:kickPlayer', data.id, data.reason)
    cb({ ok = true })
end)

RegisterNUICallback('getResources', function(_, cb)
    TriggerServerEvent('fivemind:getResources')
    cb({ ok = true })
end)

RegisterNUICallback('resourceAction', function(data, cb)
    TriggerServerEvent('fivemind:resourceAction', data.action, data.resource)
    cb({ ok = true })
end)

RegisterNUICallback('sendCommand', function(data, cb)
    TriggerServerEvent('fivemind:sendCommand', data.command)
    cb({ ok = true })
end)

RegisterNUICallback('getConsole', function(_, cb)
    TriggerServerEvent('fivemind:getConsole')
    cb({ ok = true })
end)

RegisterNUICallback('aiMessage', function(data, cb)
    local gameContext = nil
    if data.includeContext then
        gameContext = GetCurrentGameState()
    end
    TriggerServerEvent('fivemind:aiMessage', data.message, gameContext)
    cb({ ok = true })
end)
