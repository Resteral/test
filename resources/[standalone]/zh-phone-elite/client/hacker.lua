local activeCallback = nil

RegisterNetEvent('zh-phone:client:startHackerGame', function(type, difficulty, cb)
    activeCallback = cb
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'startHackerGame',
        type = type,
        difficulty = difficulty
    })
end)

RegisterNUICallback('hackerGameResult', function(data, cb)
    SetNuiFocus(false, false)
    if activeCallback then
        activeCallback(data.success)
        activeCallback = nil
    end
    cb('ok')
end)
