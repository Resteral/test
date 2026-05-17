-- ============================================================
-- OASIS_RADAR // TACTICAL AWARENESS MANIFEST
-- Mission blips, dynamic red zones, and stealth bypass system
-- Red zones ONLY appear when a mission is active,
-- centered on each objective coord, small radius.
-- ============================================================

local activeMissionBlips  = {}   -- { blip, blip, ... }
local activeRedZoneBlips  = {}   -- { blip, blip, ... } radius circles
local activeMissionZones  = {}   -- { { center, radius, label } } for stealth check
local isStealthed         = false

-- ============================================================
-- MISSION MANIFEST
-- Each mission id: sprite, color, label, and objective coords
-- Red zone radius is small (40-60u) per objective point
-- ============================================================
local MissionManifest = {
    ['sabotage'] = {
        label = 'SABOTAGE_TARGET', sprite = 156, color = 1,
        redColor = 1, redAlpha = 100, radius = 50.0,
        coords = {
            vec3(334.2, -217.8, 53.0),
            vec3(350.0, -194.5, 53.0),
            vec3(310.0, -230.0,  53.0),
        }
    },
    ['ghost_rig'] = {
        label = 'ELITE_NODE', sprite = 156, color = 8,
        redColor = 8, redAlpha = 110, radius = 45.0,
        coords = {
            vec3(334.2, -217.8, 53.0),
            vec3(422.0, -975.0,  30.0),
            vec3(-665.0,-1007.0, 21.0),
            vec3(812.0, -2100.0, 30.0),
            vec3(-250.0, -280.0, 36.0),
        }
    },
    ['breach'] = {
        label = 'ATM_TARGET', sprite = 521, color = 5,
        redColor = 5, redAlpha = 90, radius = 40.0,
        coords = {
            vec3(146.3, -1044.5, 28.4),
            vec3(314.5,  -279.0,  53.0),
        }
    },
    ['titanium_vault'] = {
        label = 'EXTRACTION_ZONE', sprite = 362, color = 69,
        redColor = 69, redAlpha = 90, radius = 55.0,
        coords = {
            vec3(900.0, 3700.0, 50.0),
            vec3(935.0, 3750.0, 50.0),
        }
    },
    ['retrieval'] = {
        label = 'INTEL_PACKAGE', sprite = 431, color = 3,
        redColor = 1, redAlpha = 90, radius = 40.0,
        coords = {
            vec3(135.0, -1960.0, 20.3),
        }
    },
    ['courier'] = {
        label = 'DROP_POINT', sprite = 67, color = 2,
        redColor = 1, redAlpha = 80, radius = 45.0,
        coords = {
            vec3(-1580.0, -1024.0, 13.0),
        }
    },
    ['surveillance'] = {
        label = 'HACK_TERMINAL', sprite = 521, color = 81,
        redColor = 1, redAlpha = 90, radius = 40.0,
        coords = {
            vec3(214.0, -810.0, 30.0),
        }
    },
    ['logistics'] = {
        label = 'CLANDESTINE_DROP', sprite = 67, color = 2,
        redColor = 1, redAlpha = 80, radius = 45.0,
        coords = {
            vec3(314.5, -238.1, 53.0),
        }
    },
    ['sell_ransom'] = {
        label = 'RANSOM_EXCHANGE', sprite = 67, color = 2,
        redColor = 1, redAlpha = 80, radius = 45.0,
        coords = {
            vec3(1210.0, -3100.0, 5.5),
        }
    },
}

-- ============================================================
-- CLEAR ALL ACTIVE BLIPS + ZONES
-- ============================================================
local function ClearAll()
    for _, b in ipairs(activeMissionBlips) do
        if DoesBlipExist(b) then RemoveBlip(b) end
    end
    for _, b in ipairs(activeRedZoneBlips) do
        if DoesBlipExist(b) then RemoveBlip(b) end
    end
    activeMissionBlips = {}
    activeRedZoneBlips = {}
    activeMissionZones = {}
end

-- ============================================================
-- SPAWN MISSION BLIPS + SMALL RED ZONE CIRCLES
-- ============================================================
local function SpawnMission(missionId)
    ClearAll()
    local data = MissionManifest[missionId]
    if not data then return end

    for _, coords in ipairs(data.coords) do
        -- Objective marker blip (flashing icon)
        local blip = AddBlipForCoord(coords)
        SetBlipSprite(blip, data.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.9)
        SetBlipColour(blip, data.color)
        SetBlipAsShortRange(blip, false)
        SetBlipFlashes(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(data.label)
        EndTextCommandSetBlipName(blip)
        table.insert(activeMissionBlips, blip)

        -- Track zone coords for stealth check (no visible circle on minimap)
        table.insert(activeMissionZones, {
            center = coords,
            radius = data.radius,
            label  = data.label
        })
    end

    lib.notify({ title = 'OBJECTIVE_UPLINKED', description = data.label .. ' marked on radar.', type = 'inform' })
end

-- ============================================================
-- EVENTS: Mission started / completed
-- ============================================================
RegisterNetEvent('zh-oasis:client:missionStarted', function(missionId)
    SpawnMission(missionId)
end)

RegisterNetEvent('zh-oasis:client:missionCompleted', function()
    ClearAll()
    lib.notify({ title = 'OBJECTIVE_CLEARED', description = 'Mission blips removed from radar.', type = 'success' })
end)

-- Restore blips on reconnect if mission was already active
AddEventHandler('qbx_core:client:onPlayerLoaded', function()
    Wait(2000)
    local active = exports.qbx_core:GetPlayerData().metadata['zh_active_mission']
    if active and active.id then
        SpawnMission(active.id)
    end
end)

-- ============================================================
-- STEALTH CHECK
-- Stealthed if holding neural_link OR chameleon_suit
-- AND moving slowly (walk/crouch speed < 2.0 m/s)
-- ============================================================
local function CheckStealth()
    local hasLink     = exports.ox_inventory:Search('count', 'neural_link') > 0
    local hasChameleon = exports.ox_inventory:Search('count', 'chameleon_suit') > 0
    if not (hasLink or hasChameleon) then return false end
    return GetEntitySpeed(PlayerPedId()) < 2.0
end

-- ============================================================
-- RED ZONE PRESENCE LOOP
-- Checks only the active mission's zones (not global zones)
-- ============================================================
CreateThread(function()
    while true do
        Wait(1500)

        if #activeMissionZones == 0 then goto continue end

        local myPos   = GetEntityCoords(PlayerPedId())
        local inZone  = false
        local zoneLbl = ''

        for _, zone in ipairs(activeMissionZones) do
            if #(myPos - zone.center) <= zone.radius then
                inZone  = true
                zoneLbl = zone.label
                break
            end
        end

        if inZone then
            local stealthed = CheckStealth()

            if stealthed then
                SetPlayerRadarBlipMaxAlpha(PlayerId(), 0)
                if not isStealthed then
                    isStealthed = true
                    -- NUI zone popup: stealth mode
                    SendNUIMessage({
                        action = 'showZoneAlert',
                        payload = {
                            zone    = zoneLbl,
                            status  = 'STEALTH',
                            message = 'Neural suppression active — off-grid.'
                        }
                    })
                end
            else
                SetPlayerRadarBlipMaxAlpha(PlayerId(), 255)
                if isStealthed then
                    isStealthed = false
                end
                -- NUI zone popup: exposed (only fires on zone entry, not every tick)
                if not isStealthed then
                    SendNUIMessage({
                        action = 'showZoneAlert',
                        payload = {
                            zone    = zoneLbl,
                            status  = 'EXPOSED',
                            message = 'You are visible on hostile radar.'
                        }
                    })
                end
            end

            TriggerServerEvent('zh-oasis:server:playerInRedZone', stealthed, zoneLbl)
        else
            SetPlayerRadarBlipMaxAlpha(PlayerId(), 255)
            if isStealthed then
                isStealthed = false
                -- Notify left zone
                SendNUIMessage({ action = 'hideZoneAlert' })
            end
        end

        ::continue::
    end
end)

-- ============================================================
-- SERVER → CLIENT: Reveal exposed players on radar
-- ============================================================
RegisterNetEvent('zh-oasis:client:revealPlayerOnRadar', function(serverId, reveal)
    local ped = GetPlayerPed(GetPlayerFromServerId(serverId))
    if not DoesEntityExist(ped) then return end

    local blip = GetBlipFromEntity(ped)
    if reveal then
        if not DoesBlipExist(blip) then
            blip = AddBlipForEntity(ped)
            SetBlipSprite(blip, 1)
            SetBlipColour(blip, 1)
            SetBlipScale(blip, 0.8)
            SetBlipDisplay(blip, 4)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString('HOSTILE_OPERATIVE')
            EndTextCommandSetBlipName(blip)
        end
        SetBlipAlpha(blip, 255)
    else
        if DoesBlipExist(blip) then SetBlipAlpha(blip, 0) end
    end
end)

-- ============================================================
-- DEBUG COMMAND
-- ============================================================
RegisterCommand('radar_reset', function()
    ClearAll()
    SetPlayerRadarBlipMaxAlpha(PlayerId(), 255)
    lib.notify({ title = 'RADAR_RESET', description = 'All tactical blips cleared.', type = 'inform' })
end, false)
