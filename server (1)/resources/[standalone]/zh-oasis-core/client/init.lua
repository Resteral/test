-- Oasis Core-- 1. Initialization & Spawn Manifest
local qbx = exports.qbx_core
local ALTA_STREET_SPAWN = vec4(314.5, -238.1, 53.0, 160.0)

RegisterNetEvent('qbx_core:client:OnPlayerLoaded', function()
    local player = exports.qbx_core:GetPlayerData()

    -- Show hospital screen — blocks all input until Wake Up is clicked
    SetNuiFocus(true, true)
    DoScreenFadeOut(0)
    Wait(500)
    DoScreenFadeIn(1500)

    local limbs = player.metadata['zh_limb_damage'] or {
        head  = 100,
        torso = 100,
        arms  = 100,
        legs  = 100
    }

    SendNUIMessage({
        action = 'openHospital',
        payload = {
            firstname  = player.charinfo.firstname,
            lastname   = player.charinfo.lastname,
            citizenid  = player.citizenid,
            group      = player.metadata['zh_group_name'] or 'UNALIGNED',
            limbs      = limbs
        }
    })

    -- Check if new character (no citizenid data yet)
    TriggerServerEvent('zh-oasis:server:checkNewCharacter')
end)

RegisterNUICallback('wakeUp', function(data, cb)
    SetNuiFocus(false, false)
    -- Teleport to spawn location
    local ped = PlayerPedId()
    local spawnPos = ALTA_STREET_SPAWN
    SetEntityCoords(ped, spawnPos.x, spawnPos.y, spawnPos.z)
    SetEntityHeading(ped, spawnPos.w)
    DoScreenFadeIn(1000)
    lib.notify({ title = 'SYSTEM_ONLINE', description = 'Neural link re-established. Welcome back, operative.', type = 'success' })
    cb('ok')
end)

RegisterNetEvent('zh-oasis:client:openCreator', function()
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'openCreator' })
end)

RegisterNUICallback('setupCharacter', function(data, cb)
    SetNuiFocus(false, false)
    TriggerServerEvent('zh-oasis:server:finalizeCharacter', data)

    DoScreenFadeOut(1000)
    Wait(1000)
    SetEntityCoords(PlayerPedId(), ALTA_STREET_SPAWN.x, ALTA_STREET_SPAWN.y, ALTA_STREET_SPAWN.z)
    SetEntityHeading(PlayerPedId(), ALTA_STREET_SPAWN.w)
    DoScreenFadeIn(2000)

    lib.notify({ title = 'LINK_ESTABLISHED', description = 'Neural signature synchronized to Alta Street.', type = 'success' })
    cb('ok')
end)

CreateThread(function()
    print("^2[Oasis-Core]^7 Tactical Environment Initializing...")
    
    -- Ensure player is loaded before starting HUD/Input loops
    while not qbx:GetPlayerData().citizenid do
        Wait(500)
    end
    
    print("^2[Oasis-Core]^7 Operative Manifest Verified: " .. qbx:GetPlayerData().citizenid)
    
    -- Global initialization logic if needed
end)

-- Shared Utils
function GetPlayerGroup()
    return qbx:GetPlayerData().metadata['zh_group_name'] or "UNALIGNED_CELL"
end

exports('GetPlayerGroup', GetPlayerGroup)

-- Register GPS Waypoint marker trigger
RegisterNUICallback('setWaypoint', function(data, cb)
    if data and data.x and data.y then
        SetNewWaypoint(data.x, data.y)
        lib.notify({
            title = 'GPS_ROUTE_SYNC',
            description = 'Tactical route marked for: ' .. (data.label or 'Contract Destination'),
            type = 'success',
            icon = 'location-crosshairs'
        })
    end
    cb('ok')
end)
