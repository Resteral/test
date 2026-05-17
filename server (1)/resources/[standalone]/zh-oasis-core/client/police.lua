-- Oasis Security Interaction Grid
exports.ox_target:addGlobalPlayer({
    {
        name = 'oasis_arrest',
        icon = 'fas fa-handcuffs',
        label = 'Authorize Arrest',
        groups = 'police',
        canInteract = function(entity)
            return not IsPedInAnyVehicle(entity, true)
        end,
        onSelect = function(data)
            local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity))
            AttemptArrest(targetId)
        end
    }
})

function AttemptArrest(targetId)
    local ped = PlayerPedId()
    
    -- High-Fidelity Arrest Animation
    lib.requestAnimDict('mp_arrest_paired')
    TaskPlayAnim(ped, 'mp_arrest_paired', 'cop_p2_back_right', 8.0, -8.0, 3000, 49, 0, false, false, false)
    
    if lib.progressBar({
        duration = 3000,
        label = 'Processing Biometric Restraint...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true }
    }) then
        TriggerServerEvent('zh-oasis:server:processArrest', targetId)
        lib.notify({ title = 'Security Protocol', description = 'Suspect manifest secured and documented.', type = 'success' })
    end
end

-- Promotion Visual Manifest
RegisterNetEvent('zh-oasis:client:promotionEffect', function()
    PlaySoundFrontend(-1, "Challenge_Unlocked", "HUD_AWARDS", 1)
    -- Shake screen/flash light for high-fidelity promotion feel
    ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', 0.1)
end)
