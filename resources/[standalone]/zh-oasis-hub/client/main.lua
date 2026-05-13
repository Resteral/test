-- ZH Oasis Hub: Central City Operations
local isHubOpen = false

RegisterCommand('oasis', function()
    OpenOasisHub()
end)

RegisterKeyMapping('oasis', 'Open Oasis Dashboard', 'keyboard', 'K')

function OpenOasisHub()
    if isHubOpen then return end
    
    isHubOpen = true
    SetNuiFocus(true, true)
    
    -- Fetch Stats for NUI
    local player = exports.qbx_core:GetPlayerData()
    local payload = {
        name = player.charinfo.firstname .. " " .. player.charinfo.lastname,
        rep = player.metadata['blackmarket_rep'] or 0,
        money = player.money['bank'] or 0,
        turfs = 4 -- Hardcoded for now, would be dynamic
    }
    
    SendNUIMessage({
        action = "openHub",
        payload = payload
    })
end

RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    isHubOpen = false
    cb('ok')
end)

-- Hub Navigation Notifications
RegisterNUICallback('trackTurf', function(data, cb)
    exports.qbx_core:Notify("Tactical waypoint set for " .. data.name, "success")
    cb('ok')
end)
