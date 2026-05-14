local activeMes = {}
local mySettings = {
    offset = { x = 0.0, y = 0.0, z = 1.0 }, -- Default above head
    color = { r = 255, g = 255, b = 255, a = 255 },
    duration = 5000,
    scale = 0.35
}

-- Load settings
CreateThread(function()
    local saved = GetResourceKvpString('zh_me_settings')
    if saved then mySettings = json.decode(saved) end
end)

-- /me command
RegisterCommand('me', function(source, args)
    local text = table.concat(args, " ")
    if text == "" then return end
    TriggerServerEvent('zh-world-me:server:shareMe', text, mySettings)
end)

-- Receive /me
RegisterNetEvent('zh-world-me:client:showMe', function(targetSrc, text, settings)
    local targetPed = GetPlayerPed(GetPlayerFromServerId(targetSrc))
    if targetPed == 0 then return end
    
    local id = math.random(1000, 9999)
    activeMes[id] = {
        text = text,
        ped = targetPed,
        settings = settings,
        time = GetGameTimer() + settings.duration
    }
    
    SetTimeout(settings.duration, function()
        activeMes[id] = nil
    end)
end)

-- Rendering Loop
CreateThread(function()
    while true do
        local sleep = 500
        if next(activeMes) then
            sleep = 0
            local myCoords = GetEntityCoords(PlayerPedId())
            for id, data in pairs(activeMes) do
                local targetCoords = GetEntityCoords(data.ped)
                local dist = #(myCoords - targetCoords)
                
                if dist < 20.0 then
                    Draw3DMe(targetCoords, data.text, data.settings)
                end
            end
        end
        Wait(sleep)
    end
end)

function Draw3DMe(coords, text, settings)
    local off = settings.offset
    local col = settings.color
    local onScreen, _x, _y = GetScreenCoordFromWorldCoord(coords.x + off.x, coords.y + off.y, coords.z + off.z)
    
    if onScreen then
        local dist = #(GetGameplayCamCoords() - coords)
        local scale = (1 / dist) * 2
        local fov = (1 / GetGameplayCamFov()) * 100
        scale = scale * fov * settings.scale

        SetTextScale(0.0, scale)
        SetTextFont(0) -- Standard
        SetTextProportional(1)
        SetTextColour(col.r, col.g, col.b, col.a)
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

-- Settings Menu
RegisterCommand('me_settings', function()
    local menu = {
        id = 'me_custom',
        title = 'PERSONAL ACTION LABEL // CALIBRATION',
        options = {
            {
                title = 'Height Offset (Z)',
                description = 'Current: ' .. mySettings.offset.z,
                onSelect = function()
                    local input = lib.inputDialog('Adjust Height', {
                        { type = 'number', label = 'Z Offset', default = mySettings.offset.z, step = 0.1 }
                    })
                    if input then 
                        mySettings.offset.z = input[1] 
                        SaveSettings()
                    end
                end
            },
            {
                title = 'Depth Offset (Y)',
                description = 'Current: ' .. mySettings.offset.y,
                onSelect = function()
                    local input = lib.inputDialog('Adjust Depth', {
                        { type = 'number', label = 'Y Offset', default = mySettings.offset.y, step = 0.1 }
                    })
                    if input then 
                        mySettings.offset.y = input[1] 
                        SaveSettings()
                    end
                end
            },
            {
                title = 'Side Offset (X)',
                description = 'Current: ' .. mySettings.offset.x,
                onSelect = function()
                    local input = lib.inputDialog('Adjust Side', {
                        { type = 'number', label = 'X Offset', default = mySettings.offset.x, step = 0.1 }
                    })
                    if input then 
                        mySettings.offset.x = input[1] 
                        SaveSettings()
                    end
                end
            },
            {
                title = 'Color Palette',
                description = 'Choose your signature action color.',
                onSelect = function()
                    local input = lib.inputDialog('Color (RGB)', {
                        { type = 'number', label = 'R', default = mySettings.color.r, min = 0, max = 255 },
                        { type = 'number', label = 'G', default = mySettings.color.g, min = 0, max = 255 },
                        { type = 'number', label = 'B', default = mySettings.color.b, min = 0, max = 255 }
                    })
                    if input then
                        mySettings.color.r = input[1]
                        mySettings.color.g = input[2]
                        mySettings.color.b = input[3]
                        SaveSettings()
                    end
                end
            }
        }
    }
    lib.registerContext(menu)
    lib.showContext('me_custom')
end)

function SaveSettings()
    SetResourceKvp('zh_me_settings', json.encode(mySettings))
    lib.notify({ title = 'Calibration Saved', type = 'success' })
end
