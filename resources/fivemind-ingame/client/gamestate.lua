function GetCurrentGameState()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local health = GetEntityHealth(ped)
    local armor = GetPedArmour(ped)

    local state = {
        coords = { x = coords.x, y = coords.y, z = coords.z },
        heading = heading,
        health = health,
        armor = armor,
        onFoot = not IsPedInAnyVehicle(ped, false)
    }

    -- Vehicle info
    if not state.onFoot then
        local veh = GetVehiclePedIsIn(ped, false)
        state.vehicle = {
            model = GetDisplayNameFromVehicleModel(GetEntityModel(veh)),
            plate = GetVehicleNumberPlateText(veh),
            speed = GetEntitySpeed(veh) * 3.6, -- km/h
            health = GetVehicleEngineHealth(veh)
        }
    end

    -- Street name
    local streetHash, crossHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    state.street = GetStreetNameFromHashKey(streetHash) or ""
    if crossHash ~= 0 then
        state.cross = GetStreetNameFromHashKey(crossHash) or ""
    end

    return state
end

function GetNearbyPlayerData(range)
    range = range or 50.0
    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)
    local result = {}

    for _, playerId in ipairs(GetActivePlayers()) do
        if playerId ~= PlayerId() then
            local targetPed = GetPlayerPed(playerId)
            if DoesEntityExist(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)
                local dist = #(myCoords - targetCoords)
                if dist <= range then
                    result[#result + 1] = {
                        serverId = GetPlayerServerId(playerId),
                        name = GetPlayerName(playerId),
                        distance = math.floor(dist * 10) / 10,
                        coords = { x = targetCoords.x, y = targetCoords.y, z = targetCoords.z }
                    }
                end
            end
        end
    end

    return result
end

RegisterNUICallback('getGameState', function(_, cb)
    cb(GetCurrentGameState())
end)

RegisterNUICallback('getNearbyPlayers', function(data, cb)
    cb(GetNearbyPlayerData(data and data.range or 50.0))
end)
