RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('startTask', function(data, cb)
    SetNuiFocus(false, false)
    TriggerServerEvent('zh-groups:server:startTask', data.npcId, data.taskId)
    cb('ok')
end)

RegisterNUICallback('offerDrug', function(data, cb)
    TriggerServerEvent('zh-groups:server:offerDrug', data.npcId)
    cb('ok')
end)

-- Event triggered from server when task is completed
RegisterNetEvent('zh-groups:client:taskCompleted', function(faction, taskLabel, repGained, pointsGained)
    lib.notify({
        title = 'Mission Accomplished: ' .. taskLabel,
        description = string.format('+%d Rep | +%d Group Points', repGained, pointsGained),
        type = 'success',

-- Event triggered when server accepts our drug offer so we can update the NUI live
RegisterNetEvent('zh-groups:client:drugAccepted', function(newSoldTotal)
    SendNUIMessage({
        action = 'updateDrugsSold',
        count = newSoldTotal
    })
end)
        duration = 5000
    })
end)