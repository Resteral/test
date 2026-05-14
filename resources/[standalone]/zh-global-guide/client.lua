RegisterKeyMapping('guide', 'Open Operational Guidebook', 'keyboard', 'F1')

RegisterCommand('guide', function()
    ToggleGuide(true)
end)

function ToggleGuide(show, section)
    SetNuiFocus(show, show)
    SendNUIMessage({ 
        action = show and 'show' or 'hide',
        section = section or 'industrial'
    })
end

RegisterNUICallback('close', function(_, cb)
    ToggleGuide(false)
    cb('ok')
end)

RegisterNUICallback('triggerAction', function(data, cb)
    print("^2[ZH-Guide]^7 Triggering Action: " .. tostring(data.action))
    ToggleGuide(false)
    if data.action == 'battlepass' then
        ExecuteCommand('battlepass')
    elseif data.action == 'store' then
        ExecuteCommand('store')
    elseif data.action == 'groups' then
        ExecuteCommand('groups')
    end
    cb('ok')
end)

-- Nexus Integration
RegisterNetEvent('zh-global-guide:client:openToSection', function(section)
    ToggleGuide(true, section)
end)
