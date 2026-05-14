local isVisible = true
local isAiming = false

CreateThread(function()
    while true do
        local sleep = 500
        local playerPed = PlayerPedId()

        if DoesEntityExist(playerPed) then
            sleep = 0 -- Continuous check for crosshair disabling
            
            -- Disable Default Crosshair
            HideHudComponentThisFrame(14) -- Reticle
            
            local health = GetEntityHealth(playerPed) - 100
            local armor = GetPedArmour(playerPed)
            local stamina = 100 - GetPlayerSprintStaminaRemaining(PlayerId())
            
            local weapon = GetSelectedPedWeapon(playerPed)
            local inWeapon = false
            local ammo = 0
            local maxAmmo = 1
            local totalAmmo = 0

            if weapon ~= `WEAPON_UNARMED` then
                inWeapon = true
                local _, clipAmmo = GetAmmoInClip(playerPed, weapon)
                ammo = clipAmmo
                totalAmmo = GetAmmoInPedWeapon(playerPed, weapon) - clipAmmo
                maxAmmo = GetMaxAmmoInClip(playerPed, weapon, 1)
                if maxAmmo == 0 then maxAmmo = 1 end
            end

            isAiming = IsControlPressed(0, 25) or IsPlayerFreeAiming(PlayerId()) or IsPedDoingDriveby(playerPed)

            SendNUIMessage({
                type = 'updateHUD',
                health = health,
                armor = armor,
                stamina = stamina,
                inWeapon = inWeapon,
                ammo = ammo,
                maxAmmo = maxAmmo,
                totalAmmo = totalAmmo,
                visible = true, -- Always visible as requested
                isAiming = isAiming
            })

            if IsPedShooting(playerPed) then
                SendNUIMessage({ type = 'setFiring', active = true })
                SetTimeout(100, function()
                    SendNUIMessage({ type = 'setFiring', active = false })
                end)
            end
        end
        Wait(sleep)
    end
end)

RegisterCommand('hud_settings', function()
    SetNuiFocus(true, true)
    SendNUIMessage({ type = 'toggleSettings' })
end)

RegisterNUICallback('closeSettings', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)
