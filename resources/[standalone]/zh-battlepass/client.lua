-- ZH Battle Pass: Client Logic
local isOpen = false

function ToggleBP(state)
    if state then
        local status = lib.callback.await('zh-battlepass:server:getStatus')
        if not status then return end
        
        SendNUIMessage({
            action = "openBP",
            level = status.level,
            xp = status.xp,
            isElite = status.isElite
        })
        SetNuiFocus(true, true)
    else
        SetNuiFocus(false, false)
    end
    isOpen = state
end

RegisterCommand('battlepass', function()
    ToggleBP(not isOpen)
end)

RegisterCommand('bp_close', function()
    ToggleBP(false)
end)

RegisterNUICallback('close', function(_, cb)
    ToggleBP(false)
    cb('ok')
end)
