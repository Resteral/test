local activePtfx = nil

-- 1. Diamond Chain Logic
exports('useDiamondChain', function(data)
    local ped = PlayerPedId()
    local item = data.item
    local diamondCount = item.metadata and item.metadata.diamonds or 50 -- Default 50
    
    -- Apply Chain (Necklace component)
    SetPedComponentVariation(ped, 7, 1, 0, 0)
    
    -- Start Icy Glow Effect
    if activePtfx then StopParticleFxLooped(activePtfx, 0) end
    
    lib.requestNamedPtfxAsset("scr_heist_fleeca")
    UseParticleFxAssetNextCall("scr_heist_fleeca")
    activePtfx = StartNetworkedParticleFxLoopedOnEntityBone("scr_heist_fleeca_spark", ped, 0.0, 0.1, 0.0, 0.0, 0.0, 0.0, GetPedBoneIndex(ped, 39317), 1.5, false, false, false)
    SetParticleFxLoopedColour(activePtfx, 0.0, 0.8, 1.0, 0) -- Icy Cyan
    
    lib.notify({ title = 'CHANN_SYNCED', description = 'Iced-out manifest active. Neural glow engaged.', type = 'success' })
end)

-- 2. Diamond Tester Logic
exports('useDiamondTester', function(data)
    local target, distance = lib.getClosestPlayer()
    
    if target and distance < 2.0 then
        local targetPed = GetPlayerPed(target)
        
        -- Animation: Testing
        TaskStartScenarioInPlace(PlayerPedId(), "WORLD_HUMAN_STAND_MOBILE", 0, true)
        
        if lib.progressBar({
            duration = 3000,
            label = 'Scanning carbon density...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, combat = true }
        }) then
            ClearPedTasks(PlayerPedId())
            -- Request metadata from server for the target's chain
            TriggerServerEvent('zh-oasis:server:testDiamonds', GetPlayerServerId(target))
        end
    else
        lib.notify({ title = 'NO_SIGNAL', description = 'No tactical jewelry detected in vicinity.', type = 'error' })
    end
end)

RegisterNetEvent('zh-oasis:client:showDiamondResults', function(count)
    PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
    local status = count > 100 and "VVS_AUTHENTIC" or "SI_STANDARD"
    
    lib.alertDialog({
        header = 'DIAMOND_TEST_RESULTS',
        content = 'DIAMOND_COUNT: ' .. count .. ' CTS\nAUTHENTICITY: ' .. status .. '\nNEURAL_GLOW_INDEX: OPTIMAL',
        centered = true
    })
end)
