-- Rolling Logic
exports('rolling_paper', function(data, slot)
    local input = lib.inputDialog('Elite Rolling Station', {
        {type = 'number', label = 'Weed Amount (Grams)', description = 'More weed = More Armor protection', min = 0.5, max = 5.0, step = 0.1},
    })

    if not input then return end
    local amount = input[1]

    -- Check if player has enough weed
    local hasWeed = exports.ox_inventory:Search('count', 'weed_baggy')
    if hasWeed < 1 then
        exports.qbx_core:Notify('You need a bag of weed to roll a joint.', 'error')
        return
    end

    if lib.progressBar({ duration = 5000, label = 'Rolling Joint...', useWhileDead = false, canCancel = true, anim = { dict = 'amb@world_human_smoking@male@male_a@enter', clip = 'enter' } }) then
        TriggerServerEvent('zh-weed:server:finishRolling', amount)
    end
end)

-- Smoking Logic (Joint/Blunt)
exports('joint', function(data, slot)
    local metadata = data.metadata
    local potency = metadata.weed_amount or 1.0
    
    if lib.progressBar({ duration = 10000, label = 'Smoking Joint...', useWhileDead = false, canCancel = true, anim = { dict = 'amb@world_human_smoking@male@male_a@base', clip = 'base' }, prop = { model = `p_cs_joint_02`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 28422 } }) then
        
        -- Screen Effects
        ShakeGameplayCam('DRUNK_SHAKE', 1.0)
        SetTimecycleModifier("spectator5")
        SetTimecycleModifierStrength(1.0)
        
        -- Armor Buff: 20 Armor per Gram
        local armorGained = math.floor(potency * 20)
        local currentArmor = GetPedArmour(PlayerPedId())
        SetPedArmour(PlayerPedId(), math.min(100, currentArmor + armorGained))
        
        -- Stress Reduction: 30 Stress per Gram
        local stressRemoved = math.floor(potency * 30000) -- Assuming 100k scale
        TriggerEvent('qbx_status:client:removeStatus', 'stress', stressRemoved)

        exports.qbx_core:Notify('You feel fortified and relaxed. Stress reduced.', 'success')
        
        Wait(15000)
        ClearTimecycleModifier()
        StopGameplayCamShaking(true)
    end
end)
