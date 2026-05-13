local isHacked = false

RegisterNetEvent('zh-bitcoin:client:openMenu', function()
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        btc = 0.00421, -- Dynamic in real system
        hacked = isHacked
    })
end)

RegisterNUICallback('close', function()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end)

RegisterNUICallback('collect', function()
    TriggerServerEvent('zh-bitcoin:server:collect')
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end)

-- Hacked Transfer Logic
RegisterNetEvent('zh-bitcoin:client:startHack', function()
    if isHacked then return end
    
    local interior = GetInteriorFromEntity(cache.ped)
    if interior == 0 then
        lib.notify({title = 'Hardware Alert', description = 'Signal interference detected. Mining rigs require a secure, shielded interior (Warehouse/House).', type = 'error'})
        return
    end

    if lib.progressBar({
        duration = 300000, -- 5 Minutes
        label = "Injecting siphon firmware into miner...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        isHacked = true
        TriggerServerEvent('zh-bitcoin:server:siphonComplete')
    end
end)
