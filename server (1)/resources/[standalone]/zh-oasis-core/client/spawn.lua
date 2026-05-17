local qbx = exports.qbx_core

local spawnPoints = {
    { id = 'apartments', label = 'Apartments', sublabel = 'City Central', icon = 'fas fa-building', coords = vec4(-269.15, -955.51, 31.22, 205.8) },
    { id = 'legion', label = 'Legion Square', sublabel = 'Downtown', icon = 'fas fa-tree', coords = vec4(198.81, -934.12, 30.68, 145.2) },
    { id = 'paleto', label = 'Paleto Bay', sublabel = 'Northern Territory', icon = 'fas fa-mountain', coords = vec4(-148.9, 6301.8, 31.5, 315.0) },
    { id = 'sandy', label = 'Sandy Shores', sublabel = 'Desert Hub', icon = 'fas fa-sun', coords = vec4(1964.7, 3737.5, 32.2, 30.0) }
}

local spawnCam = nil

-- Usually triggered after player logs in/creates character
RegisterNetEvent('qbx_core:client:onPlayerLoaded', function()
    Wait(1000)
    OpenSpawnSelector()
end)

function OpenSpawnSelector()
    DoScreenFadeOut(500)
    Wait(500)
    
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    SetEntityVisible(ped, false, false)
    
    -- Create an initial sky cam
    if not spawnCam then
        spawnCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        SetCamActive(spawnCam, true)
        RenderScriptCams(true, false, 1, true, true)
    end
    
    -- Send data to NUI
    SendNUIMessage({
        action = 'openSpawnSelector',
        payload = spawnPoints
    })
    
    SetNuiFocus(true, true)
    DoScreenFadeIn(500)
end

RegisterNUICallback('previewSpawn', function(data, cb)
    local selected = nil
    for _, sp in ipairs(spawnPoints) do
        if sp.id == data.id then selected = sp; break; end
    end
    
    if selected then
        -- Move skycam to preview area
        local x, y, z = selected.coords.x, selected.coords.y, selected.coords.z
        SetCamCoord(spawnCam, x, y, z + 150.0)
        PointCamAtCoord(spawnCam, x, y, z)
    end
    cb('ok')
end)

RegisterNUICallback('confirmSpawn', function(data, cb)
    local selected = nil
    for _, sp in ipairs(spawnPoints) do
        if sp.id == data.id then selected = sp; break; end
    end
    
    if selected then
        SetNuiFocus(false, false)
        DoScreenFadeOut(500)
        Wait(600)
        
        local ped = PlayerPedId()
        SetEntityCoords(ped, selected.coords.x, selected.coords.y, selected.coords.z)
        SetEntityHeading(ped, selected.coords.w)
        
        -- Cinematic drop down
        RenderScriptCams(false, true, 2000, true, true)
        DestroyCam(spawnCam, false)
        spawnCam = nil
        
        FreezeEntityPosition(ped, false)
        SetEntityVisible(ped, true, false)
        
        Wait(1000)
        DoScreenFadeIn(1000)
    end
    cb('ok')
end)

-- Debug command
RegisterCommand('spawnui', function()
    OpenSpawnSelector()
end, false)
