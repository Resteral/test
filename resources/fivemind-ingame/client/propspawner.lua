local spawnedProps = {} -- { handle, model, x, y, z }

function SpawnProp(modelName, position)
    local hash = GetHashKey(modelName)
    RequestModel(hash)
    local timeout = 50
    while not HasModelLoaded(hash) and timeout > 0 do
        Wait(100)
        timeout = timeout - 1
    end
    if not HasModelLoaded(hash) then
        return nil, "Model '" .. modelName .. "' not found or failed to load"
    end

    local ped = PlayerPedId()
    local coords
    if position == "front" then
        local forward = GetEntityForwardVector(ped)
        local pos = GetEntityCoords(ped)
        coords = pos + forward * 3.0
    else
        coords = GetEntityCoords(ped)
    end

    local obj = CreateObject(hash, coords.x, coords.y, coords.z, false, false, false)
    PlaceObjectOnGroundProperly(obj)
    FreezeEntityPosition(obj, true)
    SetEntityAlpha(obj, 255, false)

    local entry = {
        handle = obj,
        model = modelName,
        x = coords.x,
        y = coords.y,
        z = coords.z
    }
    spawnedProps[#spawnedProps + 1] = entry

    return entry, nil
end

function DeleteProp(handle)
    for i, p in ipairs(spawnedProps) do
        if p.handle == handle then
            if DoesEntityExist(handle) then
                DeleteEntity(handle)
            end
            table.remove(spawnedProps, i)
            return true
        end
    end
    return false
end

function DeleteAllProps()
    for _, p in ipairs(spawnedProps) do
        if DoesEntityExist(p.handle) then
            DeleteEntity(p.handle)
        end
    end
    spawnedProps = {}
end

function GetSpawnedProps()
    -- Clean dead handles
    local alive = {}
    for _, p in ipairs(spawnedProps) do
        if DoesEntityExist(p.handle) then
            local c = GetEntityCoords(p.handle)
            p.x = c.x
            p.y = c.y
            p.z = c.z
            alive[#alive + 1] = p
        end
    end
    spawnedProps = alive
    return spawnedProps
end

-- NUI callbacks
RegisterNUICallback('spawnProp', function(data, cb)
    local entry, err = SpawnProp(data.model, data.position or "front")
    if entry then
        cb({ ok = true, prop = entry })
    else
        cb({ ok = false, error = err })
    end
end)

RegisterNUICallback('deleteProp', function(data, cb)
    local ok = DeleteProp(data.handle)
    cb({ ok = ok })
end)

RegisterNUICallback('deleteAllProps', function(_, cb)
    DeleteAllProps()
    cb({ ok = true })
end)

RegisterNUICallback('getSpawnedProps', function(_, cb)
    cb(GetSpawnedProps())
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        DeleteAllProps()
    end
end)
