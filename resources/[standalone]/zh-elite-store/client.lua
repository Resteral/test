-- ZH Elite Store: Client Logic
local isOpen = false

function ToggleStore(state)
    if state then
        local cash = lib.callback.await('zh-elite-store:server:getCash')
        SendNUIMessage({
            action = "openStore",
            cash = cash
        })
        SetNuiFocus(true, true)
    else
        SetNuiFocus(false, false)
    end
    isOpen = state
end

RegisterCommand('store', function()
    ToggleStore(not isOpen)
end)

RegisterCommand('store_close', function()
    ToggleStore(false)
end)

RegisterNUICallback('buyItem', function(data, cb)
    TriggerServerEvent('zh-elite-store:server:buyItem', data)
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    ToggleStore(false)
    cb('ok')
end)
