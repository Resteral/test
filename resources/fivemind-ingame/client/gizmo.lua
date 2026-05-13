-- FiveMind Gizmo - Native DrawGizmo approach (based on object_gizmo, GPL-3.0)
-- Uses FiveM's built-in 0xEB2EDCA2 native for visual 3D gizmo handles

-- dataview is loaded as a global from client/dataview.lua

gizmoActive = false
isPicking = false

-- Intermediary commands that FORWARD to the built-in gizmo commands.
-- We NEVER register +gizmoTranslation etc directly — that would override the native handlers.
-- Instead we map keys to our own commands, which call ExecuteCommand to reach the native ones.

RegisterCommand('+fmGizmoSelect', function()
    if not gizmoActive then return end
    ExecuteCommand('+gizmoSelect')
end, false)
RegisterCommand('-fmGizmoSelect', function()
    ExecuteCommand('-gizmoSelect')
end, false)

RegisterCommand('+fmGizmoTranslation', function()
    if not gizmoActive then return end
    ExecuteCommand('+gizmoTranslation')
end, false)
RegisterCommand('-fmGizmoTranslation', function()
    ExecuteCommand('-gizmoTranslation')
end, false)

RegisterCommand('+fmGizmoRotation', function()
    if not gizmoActive then return end
    ExecuteCommand('+gizmoRotation')
end, false)
RegisterCommand('-fmGizmoRotation', function()
    ExecuteCommand('-gizmoRotation')
end, false)

RegisterCommand('+fmGizmoLocal', function()
    if not gizmoActive then return end
    ExecuteCommand('+gizmoLocal')
end, false)
RegisterCommand('-fmGizmoLocal', function()
    ExecuteCommand('-gizmoLocal')
end, false)

RegisterKeyMapping('+fmGizmoSelect', 'Gizmo Select', 'MOUSE_BUTTON', 'MOUSE_LEFT')
RegisterKeyMapping('+fmGizmoTranslation', 'Gizmo Translate', 'keyboard', 'w')
RegisterKeyMapping('+fmGizmoRotation', 'Gizmo Rotate', 'keyboard', 'r')
RegisterKeyMapping('+fmGizmoLocal', 'Gizmo Local/World', 'keyboard', 'q')

-- Matrix helpers
local function makeEntityMatrix(entity)
    local f, r, u, a = GetEntityMatrix(entity)
    local view = dataview.ArrayBuffer(64)
    view:SetFloat32(0, r.x):SetFloat32(4, r.y):SetFloat32(8, r.z):SetFloat32(12, 0.0)
    view:SetFloat32(16, f.x):SetFloat32(20, f.y):SetFloat32(24, f.z):SetFloat32(28, 0.0)
    view:SetFloat32(32, u.x):SetFloat32(36, u.y):SetFloat32(40, u.z):SetFloat32(44, 0.0)
    view:SetFloat32(48, a.x):SetFloat32(52, a.y):SetFloat32(56, a.z):SetFloat32(60, 1.0)
    return view
end

local function normalize(x, y, z)
    local len = math.sqrt(x*x + y*y + z*z)
    if len == 0 then return 0, 0, 0 end
    return x/len, y/len, z/len
end

local function applyEntityMatrix(entity, view)
    local fx, fy, fz = view:GetFloat32(16), view:GetFloat32(20), view:GetFloat32(24)
    local rx, ry, rz = view:GetFloat32(0), view:GetFloat32(4), view:GetFloat32(8)
    local ux, uy, uz = view:GetFloat32(32), view:GetFloat32(36), view:GetFloat32(40)
    local tx, ty, tz = view:GetFloat32(48), view:GetFloat32(52), view:GetFloat32(56)
    fx, fy, fz = normalize(fx, fy, fz)
    rx, ry, rz = normalize(rx, ry, rz)
    ux, uy, uz = normalize(ux, uy, uz)
    SetEntityMatrix(entity, fx, fy, fz, rx, ry, rz, ux, uy, uz, tx, ty, tz)
end

function UseGizmo(entityHandle, onComplete)
    if gizmoActive then return end
    if not DoesEntityExist(entityHandle) then
        if onComplete then onComplete(nil) end
        return
    end

    gizmoActive = true

    -- Prepare entity
    FreezeEntityPosition(entityHandle, false)
    SetEntityCollision(entityHandle, false, false)
    SetEntityAlpha(entityHandle, 220, false)

    -- Hide NUI panel, release NUI focus
    SendNUIMessage({ type = 'toggle', open = false })
    SetNuiFocus(false, false)

    -- Enter cursor mode (same as object_gizmo)
    EnterCursorMode()
    local isCursorActive = true

    CreateThread(function()
        local cancelled = false

        while gizmoActive and DoesEntityExist(entityHandle) do
            Wait(0)

            -- G toggle cursor/walk — checked BEFORE disabling controls (same as object_gizmo)
            if IsControlJustPressed(0, 47) then
                if isCursorActive then
                    LeaveCursorMode()
                    isCursorActive = false
                else
                    EnterCursorMode()
                    isCursorActive = true
                end
            end

            -- Minimal control disabling (matches object_gizmo exactly)
            DisableControlAction(0, 24, true)  -- attack
            DisableControlAction(0, 25, true)  -- aim
            DisableControlAction(0, 140, true) -- melee alt (R key gameplay action)
            DisablePlayerFiring(PlayerId(), true)

            -- Draw gizmo
            local matrixBuffer = makeEntityMatrix(entityHandle)
            local changed = Citizen.InvokeNative(0xEB2EDCA2, matrixBuffer:Buffer(), 'FiveMindGizmo', Citizen.ReturnResultAnyway())

            if changed then
                applyEntityMatrix(entityHandle, matrixBuffer)
            end

            -- HUD
            local modeText = isCursorActive and "~g~CURSOR" or "~b~WALK"
            SetTextFont(0)
            SetTextScale(0.0, 0.32)
            SetTextColour(255, 255, 255, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextOutline()
            SetTextCentre(true)
            SetTextEntry("STRING")
            AddTextComponentString(
                modeText .. "~w~ | ~b~W~w~ Move | ~b~R~w~ Rotate | ~b~Q~w~ Local/World | ~b~G~w~ Walk | ~b~LAlt~w~ Ground | ~g~ENTER~w~ Done | ~r~BSP~w~ Cancel"
            )
            DrawText(0.5, 0.02)

            -- LAlt = snap to ground
            if IsControlJustPressed(0, 19) then
                PlaceObjectOnGroundProperly(entityHandle)
            end

            -- ENTER = confirm
            if IsControlJustPressed(0, 191) then
                gizmoActive = false
                cancelled = false
            end

            -- BACKSPACE = cancel
            if IsControlJustPressed(0, 194) then
                gizmoActive = false
                cancelled = true
            end
        end

        -- Cleanup
        if isCursorActive then
            LeaveCursorMode()
        end

        gizmoActive = false

        local result = nil
        if not cancelled and DoesEntityExist(entityHandle) then
            FreezeEntityPosition(entityHandle, true)
            SetEntityAlpha(entityHandle, 255, false)
            SetEntityCollision(entityHandle, true, true)
            result = {
                handle = entityHandle,
                position = GetEntityCoords(entityHandle),
                rotation = GetEntityRotation(entityHandle)
            }
        elseif cancelled and DoesEntityExist(entityHandle) then
            FreezeEntityPosition(entityHandle, true)
            SetEntityAlpha(entityHandle, 255, false)
            SetEntityCollision(entityHandle, true, true)
            result = nil
        end

        -- Restore NUI
        SendNUIMessage({ type = 'toggle', open = true })
        SetNuiFocus(true, true)

        if onComplete then
            onComplete(result)
        end
    end)
end

-- Spawn prop and enter gizmo
RegisterNUICallback('spawnWithGizmo', function(data, cb)
    local modelName = data.model
    if not modelName or modelName == '' then
        cb({ ok = false, error = 'No model name' })
        return
    end

    local hash = GetHashKey(modelName)
    RequestModel(hash)
    local timeout = 50
    while not HasModelLoaded(hash) and timeout > 0 do
        Wait(100)
        timeout = timeout - 1
    end
    if not HasModelLoaded(hash) then
        cb({ ok = false, error = "Model '" .. modelName .. "' not found" })
        return
    end

    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)
    local pedForward = GetEntityForwardVector(ped)
    local spawnPos = pedCoords + pedForward * 3.0

    local obj = CreateObject(hash, spawnPos.x, spawnPos.y, spawnPos.z, false, false, false)
    PlaceObjectOnGroundProperly(obj)

    cb({ ok = true, handle = obj, model = modelName })

    UseGizmo(obj, function(result)
        if not result and DoesEntityExist(obj) then
            DeleteEntity(obj)
        end
        SendNUIMessage({ type = 'propsDone' })
    end)
end)

-- Edit existing prop with gizmo
RegisterNUICallback('editWithGizmo', function(data, cb)
    local handle = tonumber(data.handle)
    if not handle or not DoesEntityExist(handle) then
        cb({ ok = false, error = 'Entity not found' })
        return
    end
    cb({ ok = true })

    UseGizmo(handle, function(result)
        SendNUIMessage({ type = 'propsDone' })
    end)
end)

-- Highlight/flash a prop
local flashingEntity = nil
local flashThread = nil

RegisterNUICallback('highlightProp', function(data, cb)
    local handle = tonumber(data.handle)
    if flashingEntity and flashingEntity ~= handle then
        if DoesEntityExist(flashingEntity) then
            SetEntityAlpha(flashingEntity, 255, false)
        end
    end

    if not handle or not DoesEntityExist(handle) then
        flashingEntity = nil
        cb({ ok = false })
        return
    end

    flashingEntity = handle
    cb({ ok = true })

    if not flashThread then
        flashThread = true
        CreateThread(function()
            local alpha = 255
            local dir = -15
            while flashingEntity and DoesEntityExist(flashingEntity) do
                alpha = alpha + dir
                if alpha <= 100 then dir = 15
                elseif alpha >= 255 then dir = -15 end
                SetEntityAlpha(flashingEntity, alpha, false)
                Wait(30)
            end
            if flashingEntity and DoesEntityExist(flashingEntity) then
                SetEntityAlpha(flashingEntity, 255, false)
            end
            flashingEntity = nil
            flashThread = nil
        end)
    end
end)

RegisterNUICallback('stopHighlight', function(_, cb)
    if flashingEntity and DoesEntityExist(flashingEntity) then
        SetEntityAlpha(flashingEntity, 255, false)
    end
    flashingEntity = nil
    cb({ ok = true })
end)

-- Raycast select
RegisterNUICallback('raycastSelect', function(_, cb)
    isPicking = true
    SendNUIMessage({ type = 'toggle', open = false })
    SetNuiFocus(false, false)

    CreateThread(function()
        local picked = false
        local lastHighlighted = nil
        while not picked do
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)

            SetTextFont(0)
            SetTextScale(0.0, 0.4)
            SetTextColour(255, 255, 255, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextOutline()
            SetTextCentre(true)
            SetTextEntry("STRING")
            AddTextComponentString("~INPUT_ATTACK~ Pick prop | ~INPUT_FRONTEND_CANCEL~ Cancel")
            DrawText(0.5, 0.05)

            DrawRect(0.5, 0.5, 0.002, 0.02, 220, 38, 38, 200)
            DrawRect(0.5, 0.5, 0.02, 0.002, 220, 38, 38, 200)

            local ped = PlayerPedId()
            local camCoords = GetGameplayCamCoord()
            local camRot = GetGameplayCamRot(0)
            local forward = RotAnglesToVec(camRot)
            local endCoords = camCoords + forward * 50.0

            local rayHandle = StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, endCoords.x, endCoords.y, endCoords.z, 16, ped, 0)
            local _, hit, hitCoords, _, entityHit = GetShapeTestResult(rayHandle)

            if lastHighlighted and lastHighlighted ~= entityHit and DoesEntityExist(lastHighlighted) then
                SetEntityDrawOutline(lastHighlighted, false)
                lastHighlighted = nil
            end

            if hit == 1 and entityHit and entityHit ~= 0 and DoesEntityExist(entityHit) then
                SetEntityDrawOutline(entityHit, true)
                lastHighlighted = entityHit

                if IsDisabledControlJustPressed(0, 24) then
                    SetEntityDrawOutline(entityHit, false)
                    picked = true
                    isPicking = false
                    SendNUIMessage({ type = 'toggle', open = true })
                    SetNuiFocus(true, true)
                    cb({
                        ok = true,
                        handle = entityHit,
                        model = GetEntityModel(entityHit),
                        position = GetEntityCoords(entityHit)
                    })
                end
            end

            if IsControlJustPressed(0, 200) then
                if lastHighlighted and DoesEntityExist(lastHighlighted) then
                    SetEntityDrawOutline(lastHighlighted, false)
                end
                picked = true
                isPicking = false
                SendNUIMessage({ type = 'toggle', open = true })
                SetNuiFocus(true, true)
                cb({ ok = false, error = 'Cancelled' })
            end

            Wait(0)
        end
    end)
end)

function RotAnglesToVec(rot)
    local z = math.rad(rot.z)
    local x = math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end
