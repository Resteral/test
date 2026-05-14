local isSpraying = false
local activeSprays = {}

-- Register the spray can use
exports('useSprayCan', function(data, slot)
    if isSpraying then return end
    
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local turfId = nil
    
    -- Check if we are in a turf
    local turfs = exports['zh-turf-elite']:GetTurfs()
    for _, t in ipairs(turfs) do
        local dist = #(coords - t.coords)
        if dist < t.radius then
            turfId = t.id
            break
        end
    end
    
    if not turfId then
        lib.notify({ title = 'Invalid Area', description = 'You can only mark territory within a known Turf zone.', type = 'error' })
        return
    end

    isSpraying = true
    
    -- Animation
    lib.requestAnimDict('switch@franklin@lamar_tagging')
    TaskPlayAnim(playerPed, 'switch@franklin@lamar_tagging', 'lamar_tagging_exit_loop_lamar', 8.0, -8.0, -1, 49, 0, false, false, false)
    
    local success = lib.progressBar({
        duration = 8000,
        label = 'Marking Territory...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true }
    })

    StopAnimTask(playerPed, 'switch@franklin@lamar_tagging', 'lamar_tagging_exit_loop_lamar', 1.0)
    
    if success then
        TriggerServerEvent('zh-turfs:server:addSpray', turfId, coords)
    end
    
    isSpraying = false
end)

RegisterNetEvent('zh-turfs:client:syncSprays', function(sprays)
    activeSprays = sprays
end)

-- Render Sprays (Simple 3D Text for now, or Markers)
CreateThread(function()
    while true do
        local sleep = 1000
        local playerCoords = GetEntityCoords(PlayerPedId())
        
        for turfId, sprays in pairs(activeSprays) do
            for _, spray in ipairs(sprays) do
                local dist = #(playerCoords - spray.coords)
                if dist < 20.0 then
                    sleep = 0
                    DrawMarker(2, spray.coords.x, spray.coords.y, spray.coords.z + 1.0, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.3, 0.3, 0.3, 255, 215, 0, 150, true, true, 2, nil, nil, false)
                    Utils.DrawText3D(spray.coords.x, spray.coords.y, spray.coords.z + 1.2, "~y~[TERRITORY]~w~\n" .. spray.groupName)
                end
            end
        end
        Wait(sleep)
    end
end)

local Utils = {}
function Utils.DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
    local factor = (string.len(text)) / 370
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 41, 11, 41, 68)
end
