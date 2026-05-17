local qbx = exports.qbx_core

RegisterNUICallback('craftWeapon', function(data, cb)
    local blueprintId = data.id
    
    local ped = PlayerPedId()
    lib.requestAnimDict("mini@repair")
    TaskPlayAnim(ped, "mini@repair", "fixing_a_ped", 8.0, -8.0, -1, 1, 0, false, false, false)
    
    if lib.progressBar({
        duration = 10000,
        label = 'Assembling Weapon Parts...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true }
    }) then
        ClearPedTasks(ped)
        TriggerServerEvent('zh-oasis:server:craftWeapon', blueprintId)
    else
        ClearPedTasks(ped)
    end
    cb('ok')
end)

RegisterNUICallback('toggleAttachment', function(data, cb)
    local attId = data.id
    -- Natively ox_inventory handles attachments via dragging the item onto the weapon.
    -- For a visual UI, we can trigger the native ox_inventory command if the player has the item.
    TriggerServerEvent('zh-oasis:server:toggleAttachment', attId)
    cb('ok')
end)
