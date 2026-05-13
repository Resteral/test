RegisterCommand('guide', function()
    ToggleGuide(true)
end)

function ToggleGuide(show)
    SetNuiFocus(show, show)
    SendNUIMessage({ action = show and 'show' or 'hide' })
end

RegisterNUICallback('close', function(_, cb)
    ToggleGuide(false)
    cb('ok')
end)

-- Nexus Integration
AddEventHandler('zh-nexus:client:openGuide', function()
    ToggleGuide(true)
end)
