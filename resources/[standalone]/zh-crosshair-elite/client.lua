local crosshairMode = "tactical"
local isVisible = true

RegisterCommand('crosshair', function()
    local input = lib.inputDialog('Crosshair Calibration', {
        {type = 'select', label = 'Select Module', options = {
            {value = 'tactical', label = 'Tactical Arcs (Telemetry)'},
            {value = 'dot', label = 'Precision Dot'},
            {value = 'minimal', label = 'Syndicate Minimal'},
            {value = 'none', label = 'Disable Visuals'}
        }, required = true}
    })

    if not input then return end
    
    if input[1] == 'none' then
        isVisible = false
        SendNUIMessage({ action = 'show', visible = false })
    else
        isVisible = true
        crosshairMode = input[1]
        SendNUIMessage({ action = 'show', visible = true })
        SendNUIMessage({ action = 'update', mode = crosshairMode })
    end
end)

CreateThread(function()
    while true do
        if isVisible then
            local ped = cache.ped
            local health = GetEntityHealth(ped) - 100
            local armor = GetPedArmour(ped)
            local stamina = 100 - GetPlayerSprintStaminaRemaining(PlayerId())

            SendNUIMessage({
                action = 'update',
                health = health,
                armor = armor,
                stamina = stamina,
                mode = crosshairMode
            })
        end
        Wait(200)
    end
end)

-- Hide default crosshair when aiming
CreateThread(function()
    while true do
        if IsControlPressed(0, 25) then -- Aiming
            HideHudComponentThisFrame(14) -- Crosshair
        end
        Wait(0)
    end
end)
