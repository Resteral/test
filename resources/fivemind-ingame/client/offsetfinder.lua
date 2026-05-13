local offsetActive = false
local anchorEntity = nil
local targetEntity = nil
local targetModel = nil
local currentOffset = { x = 0.0, y = 0.0, z = 0.0 }
local stepSize = 0.1
local controlMode = "nui" -- "nui" or "keyboard"

-- Start offset finder
function StartOffsetFinder(anchorHandle, targetModelName)
    if offsetActive then StopOffsetFinder() end

    -- Set anchor
    if anchorHandle == "ped" or anchorHandle == nil then
        anchorEntity = PlayerPedId()
    else
        anchorEntity = tonumber(anchorHandle)
    end

    if not DoesEntityExist(anchorEntity) then
        return false, "Anchor entity does not exist"
    end

    -- Spawn target prop
    local hash = GetHashKey(targetModelName)
    RequestModel(hash)
    local timeout = 50
    while not HasModelLoaded(hash) and timeout > 0 do
        Wait(100)
        timeout = timeout - 1
    end
    if not HasModelLoaded(hash) then
        return false, "Target model '" .. targetModelName .. "' not found"
    end

    local anchorCoords = GetEntityCoords(anchorEntity)
    targetEntity = CreateObject(hash, anchorCoords.x, anchorCoords.y, anchorCoords.z, false, false, false)
    SetEntityAlpha(targetEntity, 200, false)
    SetEntityCollision(targetEntity, false, false)
    FreezeEntityPosition(targetEntity, true)
    targetModel = targetModelName

    currentOffset = { x = 0.0, y = 0.0, z = 0.0 }
    offsetActive = true

    -- Start the update loop
    CreateThread(function()
        while offsetActive do
            if anchorEntity and targetEntity and DoesEntityExist(anchorEntity) and DoesEntityExist(targetEntity) then
                -- Update target position based on offset relative to anchor
                local worldPos = GetOffsetFromEntityInWorldCoords(
                    anchorEntity,
                    currentOffset.x,
                    currentOffset.y,
                    currentOffset.z
                )
                SetEntityCoordsNoOffset(targetEntity, worldPos.x, worldPos.y, worldPos.z, false, false, false)
                SetEntityHeading(targetEntity, GetEntityHeading(anchorEntity))

                -- Draw axis indicators at anchor
                local aCoords = GetEntityCoords(anchorEntity)
                local len = 1.0
                -- X = Red
                DrawLine(aCoords.x, aCoords.y, aCoords.z, aCoords.x + len, aCoords.y, aCoords.z, 255, 50, 50, 200)
                -- Y = Green
                DrawLine(aCoords.x, aCoords.y, aCoords.z, aCoords.x, aCoords.y + len, aCoords.z, 50, 255, 50, 200)
                -- Z = Blue
                DrawLine(aCoords.x, aCoords.y, aCoords.z, aCoords.x, aCoords.y, aCoords.z + len, 50, 50, 255, 200)

                -- Draw line from anchor to target
                local tCoords = GetEntityCoords(targetEntity)
                DrawLine(aCoords.x, aCoords.y, aCoords.z, tCoords.x, tCoords.y, tCoords.z, 220, 38, 38, 150)

                -- Handle keyboard controls
                if controlMode == "keyboard" then
                    HandleKeyboardInput()
                end
            else
                offsetActive = false
            end
            Wait(0)
        end
    end)

    return true, nil
end

function HandleKeyboardInput()
    -- Disable normal controls while in keyboard mode
    DisableAllControlActions(0)
    -- Allow mouse look
    EnableControlAction(0, 1, true) -- look LR
    EnableControlAction(0, 2, true) -- look UD
    EnableControlAction(0, 245, true) -- chat

    local changed = false

    -- Arrow keys for X/Y
    if IsDisabledControlJustPressed(0, 174) then -- LEFT
        currentOffset.x = currentOffset.x - stepSize
        changed = true
    end
    if IsDisabledControlJustPressed(0, 175) then -- RIGHT
        currentOffset.x = currentOffset.x + stepSize
        changed = true
    end
    if IsDisabledControlJustPressed(0, 172) then -- UP
        currentOffset.y = currentOffset.y + stepSize
        changed = true
    end
    if IsDisabledControlJustPressed(0, 173) then -- DOWN
        currentOffset.y = currentOffset.y - stepSize
        changed = true
    end
    -- N/M for Z axis
    if IsDisabledControlJustPressed(0, 249) then -- N
        currentOffset.z = currentOffset.z - stepSize
        changed = true
    end
    if IsDisabledControlJustPressed(0, 244) then -- M
        currentOffset.z = currentOffset.z + stepSize
        changed = true
    end

    -- [ and ] for step size
    if IsControlJustPressed(0, 39) then -- [  (actually mapped differently, using generic)
        if stepSize > 0.01 then
            if stepSize == 1.0 then stepSize = 0.5
            elseif stepSize == 0.5 then stepSize = 0.1
            elseif stepSize == 0.1 then stepSize = 0.05
            else stepSize = 0.01 end
            SendNUIMessage({ type = 'offsetStepChanged', step = stepSize })
        end
    end

    if changed then
        -- Round to avoid float drift
        currentOffset.x = math.floor(currentOffset.x * 1000 + 0.5) / 1000
        currentOffset.y = math.floor(currentOffset.y * 1000 + 0.5) / 1000
        currentOffset.z = math.floor(currentOffset.z * 1000 + 0.5) / 1000
        SendNUIMessage({ type = 'offsetUpdated', offset = currentOffset, step = stepSize })
    end
end

function StopOffsetFinder()
    offsetActive = false
    if targetEntity and DoesEntityExist(targetEntity) then
        DeleteEntity(targetEntity)
    end
    targetEntity = nil
    anchorEntity = nil
    targetModel = nil
    currentOffset = { x = 0.0, y = 0.0, z = 0.0 }
end

function GetOffsetResult()
    return {
        offset = currentOffset,
        model = targetModel,
        step = stepSize,
        formats = {
            vector3 = string.format("vector3(%.4f, %.4f, %.4f)", currentOffset.x, currentOffset.y, currentOffset.z),
            table_lua = string.format("{x = %.4f, y = %.4f, z = %.4f}", currentOffset.x, currentOffset.y, currentOffset.z),
            csv = string.format("%.4f, %.4f, %.4f", currentOffset.x, currentOffset.y, currentOffset.z),
            json = string.format('{"x": %.4f, "y": %.4f, "z": %.4f}', currentOffset.x, currentOffset.y, currentOffset.z)
        }
    }
end

-- NUI Callbacks
RegisterNUICallback('startOffsetFinder', function(data, cb)
    local anchor = data.anchorHandle or data.anchor
    if data.anchorType == 'ped' or anchor == nil then
        anchor = 'ped'
    end
    local ok, err = StartOffsetFinder(anchor, data.targetModel)
    if ok then
        cb({ ok = true })
    else
        cb({ ok = false, error = err })
    end
end)

RegisterNUICallback('updateOffset', function(data, cb)
    if data.x ~= nil then currentOffset.x = tonumber(data.x) or 0 end
    if data.y ~= nil then currentOffset.y = tonumber(data.y) or 0 end
    if data.z ~= nil then currentOffset.z = tonumber(data.z) or 0 end
    cb({ ok = true })
end)

RegisterNUICallback('setStepSize', function(data, cb)
    stepSize = tonumber(data.step) or 0.1
    cb({ ok = true })
end)

RegisterNUICallback('setControlMode', function(data, cb)
    controlMode = data.mode or "nui"
    cb({ ok = true })
end)

RegisterNUICallback('setAnchor', function(data, cb)
    if data.anchorType == "ped" or (not data.anchorHandle and not data.handle) then
        anchorEntity = PlayerPedId()
    else
        anchorEntity = tonumber(data.anchorHandle or data.handle)
    end
    cb({ ok = anchorEntity and DoesEntityExist(anchorEntity) })
end)

RegisterNUICallback('getOffsetResult', function(_, cb)
    cb(GetOffsetResult())
end)

RegisterNUICallback('resetOffset', function(_, cb)
    currentOffset = { x = 0.0, y = 0.0, z = 0.0 }
    SendNUIMessage({ type = 'offsetUpdated', offset = currentOffset, step = stepSize })
    cb({ ok = true })
end)

RegisterNUICallback('stopOffsetFinder', function(_, cb)
    local result = GetOffsetResult()
    StopOffsetFinder()
    cb(result)
end)

RegisterNUICallback('snapToGround', function(_, cb)
    if targetEntity and DoesEntityExist(targetEntity) then
        PlaceObjectOnGroundProperly(targetEntity)
        local newCoords = GetEntityCoords(targetEntity)
        local anchorCoords = GetEntityCoords(anchorEntity)
        -- Recalculate offset from world positions
        -- This is approximate since GetOffsetFromEntityInWorldCoords works the other direction
        local diff = newCoords - anchorCoords
        currentOffset.z = currentOffset.z + (diff.z - GetOffsetFromEntityInWorldCoords(anchorEntity, currentOffset.x, currentOffset.y, currentOffset.z).z + anchorCoords.z)
        SendNUIMessage({ type = 'offsetUpdated', offset = currentOffset, step = stepSize })
    end
    cb({ ok = true })
end)

-- Get nearby world props for anchor selection
RegisterNUICallback('getNearbyProps', function(data, cb)
    local radius = (data and data.radius) or 25.0
    local myCoords = GetEntityCoords(PlayerPedId())
    local result = {}
    local pool = GetGamePool('CObject')
    for _, entity in ipairs(pool) do
        if DoesEntityExist(entity) then
            local eCoords = GetEntityCoords(entity)
            local dist = #(myCoords - eCoords)
            if dist <= radius then
                result[#result + 1] = {
                    handle = entity,
                    model = GetEntityModel(entity),
                    distance = math.floor(dist * 10) / 10,
                    x = eCoords.x,
                    y = eCoords.y,
                    z = eCoords.z
                }
            end
        end
    end
    table.sort(result, function(a, b) return a.distance < b.distance end)
    cb(result)
end)

-- Use native gizmo to position the target prop, then recalculate offset
RegisterNUICallback('offsetUseGizmo', function(_, cb)
    if not offsetActive or not targetEntity or not DoesEntityExist(targetEntity) then
        cb({ ok = false, error = 'Offset finder not active' })
        return
    end
    if not anchorEntity or not DoesEntityExist(anchorEntity) then
        cb({ ok = false, error = 'Anchor entity not found' })
        return
    end

    -- Pause the offset update loop
    offsetActive = false
    cb({ ok = true })

    local savedTarget = targetEntity
    local savedAnchor = anchorEntity

    UseGizmo(savedTarget, function(result)
        if not result then
            -- Cancelled — clean up target prop and stop the finder
            if DoesEntityExist(savedTarget) then
                DeleteEntity(savedTarget)
            end
            targetEntity = nil
            anchorEntity = nil
            offsetActive = false
            currentOffset = { x = 0.0, y = 0.0, z = 0.0 }
            SendNUIMessage({ type = 'offsetStopped' })
            return
        end

        -- Confirmed — recalculate offset from final position
        if DoesEntityExist(savedTarget) and DoesEntityExist(savedAnchor) then
            local worldPos = GetEntityCoords(savedTarget)
            local localOffset = GetOffsetFromEntityGivenWorldCoords(savedAnchor, worldPos.x, worldPos.y, worldPos.z)
            currentOffset.x = math.floor(localOffset.x * 10000 + 0.5) / 10000
            currentOffset.y = math.floor(localOffset.y * 10000 + 0.5) / 10000
            currentOffset.z = math.floor(localOffset.z * 10000 + 0.5) / 10000
        end

        -- Clean up the target prop — we have the offset now, don't need it visible
        if DoesEntityExist(savedTarget) then
            DeleteEntity(savedTarget)
        end
        targetEntity = nil
        anchorEntity = nil
        offsetActive = false

        -- Send updated offset to NUI
        SendNUIMessage({ type = 'offsetUpdated', data = { x = currentOffset.x, y = currentOffset.y, z = currentOffset.z } })
    end)
end)

-- Cleanup
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        StopOffsetFinder()
    end
end)
