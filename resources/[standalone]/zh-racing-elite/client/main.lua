-- ZH Racing Elite: Global Racing Network
local isRegistered = false
local currentRace = nil

-- Race Configurations
local raceHubs = {
    ["vinewood"] = {
        label = "Vinewood Hills Sprint",
        entry = vec3(-366.5, 480.2, 108.5),
        grid = {
            vec4(-360.0, 485.0, 108.0, 160.0),
            vec4(-363.0, 485.0, 108.0, 160.0),
            vec4(-366.0, 485.0, 108.0, 160.0),
            vec4(-369.0, 485.0, 108.0, 160.0),
            vec4(-372.0, 485.0, 108.0, 160.0),
            vec4(-375.0, 485.0, 108.0, 160.0),
            vec4(-378.0, 485.0, 108.0, 160.0),
            vec4(-381.0, 485.0, 108.0, 160.0),
            vec4(-384.0, 485.0, 108.0, 160.0),
            vec4(-387.0, 485.0, 108.0, 160.0),
        }
    },
    ["airport"] = {
        label = "LSIA Drag Strip",
        entry = vec3(-1100.5, -2800.5, 13.5),
        grid = {
            vec4(-1105.0, -2810.0, 13.0, 330.0),
            vec4(-1110.0, -2810.0, 13.0, 330.0),
            vec4(-1115.0, -2810.0, 13.0, 330.0),
            vec4(-1120.0, -2810.0, 13.0, 330.0),
            vec4(-1125.0, -2810.0, 13.0, 330.0),
            vec4(-1130.0, -2810.0, 13.0, 330.0),
            vec4(-1135.0, -2810.0, 13.0, 330.0),
            vec4(-1140.0, -2810.0, 13.0, 330.0),
        }
    }
}

-- Create Map Blips
CreateThread(function()
    for id, data in pairs(raceHubs) do
        local blip = AddBlipForCoord(data.entry.x, data.entry.y, data.entry.z)
        SetBlipSprite(blip, 315) -- Racing Sprite
        SetBlipColour(blip, 1) -- Red
        SetBlipScale(blip, 0.8)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("NEXUS // RACE: " .. data.label)
        EndTextCommandSetBlipName(blip)

        -- Target: Entry Point
        exports.ox_target:addSphereZone({
            coords = data.entry,
            radius = 2.0,
            options = {
                {
                    label = "Register for " .. data.label,
                    icon = "fas fa-flag-checkered",
                    onSelect = function()
                        RegisterForRace(id)
                    end
                }
            }
        })
    end
end)

function RegisterForRace(raceId)
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    
    if veh == 0 then
        exports.qbx_core:Notify("You must be in a vehicle to enter a race.", "error")
        return
    end

    if isRegistered then
        exports.qbx_core:Notify("You are already in a race queue.", "error")
        return
    end

    isRegistered = true
    currentRace = raceId
    TriggerServerEvent('zh-racing:server:joinQueue', raceId)
    exports.qbx_core:Notify("Registered for " .. raceHubs[raceId].label .. ". Stand by for teleport.", "success")
end

-- Teleport to Grid Event
RegisterNetEvent('zh-racing:client:teleportToGrid', function(raceId, gridIndex)
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    local gridPos = raceHubs[raceId].grid[gridIndex]
    
    if veh ~= 0 then
        DoScreenFadeOut(500)
        Wait(500)
        
        SetEntityCoords(veh, gridPos.x, gridPos.y, gridPos.z)
        SetEntityHeading(veh, gridPos.w)
        FreezeEntityPosition(veh, true) -- Lock during countdown
        
        DoScreenFadeIn(1000)
        
        -- Start Countdown
        StartRaceCountdown()
        
        Wait(5000) -- Wait for countdown
        FreezeEntityPosition(veh, false)
        isRegistered = false
        currentRace = nil
    end
end)

function StartRaceCountdown()
    exports.qbx_core:Notify("RACE STARTING IN: 3...", "success")
    Wait(1000)
    exports.qbx_core:Notify("2...", "success")
    Wait(1000)
    exports.qbx_core:Notify("1...", "success")
    Wait(1000)
    exports.qbx_core:Notify("GO! GO! GO!", "success")
    PlaySoundFrontend(-1, "RACE_SIGNAL_START", "MASTER_ARCHIVE", 1)
end
