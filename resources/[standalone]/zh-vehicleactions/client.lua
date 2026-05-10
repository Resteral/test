local config = {
    slideMaxDistance = 4.0,
    slideHeightBoost = 1.2,
    coverMaxDistance = 3.0,
    enterDelayAfterSlide = 300,
    panicFireRate = 180,          -- ms between panic shots (faster = more spray)
    panicAccuracyLoss = 0.35,     -- how much accuracy drops during panic fire (0-1)
    panicRecoilShake = 0.6,       -- camera shake intensity during panic fire
}

-- Animation dicts
local slideDict = 'move_jump'

-- Cover state
local isSliding = false
local isInCover = false
local coverVehicle = nil
local isPanicFiring = false
local lastPanicShot = 0
local coverThreadRef = nil

-----------------------------------------------------------------------
-- Utility: get closest vehicle and which side player is on
-----------------------------------------------------------------------
local function getClosestVehicleAndSide(pedCoords, maxDist)
    local vehicle = lib.getClosestVehicle(pedCoords, maxDist, true)
    if not vehicle then return nil, nil, nil end

    local vehCoords = GetEntityCoords(vehicle)
    local vehForward = GetEntityForwardVector(vehicle)
    local vehRight = GetEntityRightVector(vehicle)

    local toPlayer = pedCoords - vehCoords
    local forwardDot = (toPlayer.x * vehForward.x + toPlayer.y * vehForward.y + toPlayer.z * vehForward.z)
    local rightDot = (toPlayer.x * vehRight.x + toPlayer.y * vehRight.y + toPlayer.z * vehRight.z)

    local side
    if math.abs(rightDot) > math.abs(forwardDot) then
        side = rightDot > 0 and 'right' or 'left'
    else
        side = forwardDot > 0 and 'front' or 'rear'
    end

    return vehicle, side, vehCoords
end

local function vec3Lerp(a, b, t)
    return a + (b - a) * t
end

-----------------------------------------------------------------------
-- FEATURE 1: SLIDE OVER CAR AND ENTER WITH F
-----------------------------------------------------------------------
local function slideAndEnter()
    if isSliding then return end
    if cache.vehicle then return end
    if IsPedFalling(cache.ped) then return end
    if IsPedRagdoll(cache.ped) then return end

    local ped = cache.ped
    local pedCoords = GetEntityCoords(ped)
    local vehicle, side, vehCoords = getClosestVehicleAndSide(pedCoords, config.slideMaxDistance)

    if not vehicle then return end

    isSliding = true
    lib.requestAnimDict(slideDict)

    local vehModel = GetEntityModel(vehicle)
    local dimsMin, dimsMax = GetModelDimensions(vehModel)
    local vehForward = GetEntityForwardVector(vehicle)

    local toPlayer = pedCoords - vehCoords
    local forwardDot = toPlayer.x * vehForward.x + toPlayer.y * vehForward.y
    local isFront = forwardDot > 0

    local hoodHeight = vehCoords.z + dimsMax.z + 0.5
    local startPos = pedCoords
    local targetPos
    if isFront then
        targetPos = vehCoords - vehForward * (math.abs(dimsMin.y) + 1.5)
    else
        targetPos = vehCoords + vehForward * (dimsMax.y + 1.5)
    end
    targetPos = vector3(targetPos.x, targetPos.y, hoodHeight)

    local slideTime = 400
    local startTime = GetGameTimer()

    ClearPedTasks(ped)
    SetPedRagdollBlockingFlags(ped, 1)
    SetEntityCollision(ped, false, false)

    CreateThread(function()
        while true do
            local elapsed = GetGameTimer() - startTime
            local t = math.min(elapsed / slideTime, 1.0)

            local pos = vec3Lerp(startPos, targetPos, t)
            local arcHeight = config.slideHeightBoost * 4 * t * (1 - t)
            pos = vector3(pos.x, pos.y, pos.z + arcHeight)

            SetEntityCoords(ped, pos.x, pos.y, pos.z, false, false, false, false)

            if not IsEntityPlayingAnim(ped, slideDict, 'dive_start_run', 3) then
                TaskPlayAnim(ped, slideDict, 'dive_start_run', 8.0, -8.0, -1, 0, 0, false, false, false)
            end

            if t >= 1.0 then break end
            Wait(0)
        end

        SetEntityCollision(ped, true, true)
        ClearPedTasks(ped)
        SetPedToRagdoll(ped, 200, 200, 0, 0, 0, 0)

        Wait(config.enterDelayAfterSlide)

        local lockStatus = GetVehicleDoorLockStatus(vehicle)
        if lockStatus ~= 2 and IsVehicleSeatFree(vehicle, -1) then
            TaskEnterVehicle(ped, vehicle, -1, -1, 1.5, 1, 0)
        elseif lockStatus ~= 2 and not IsVehicleSeatFree(vehicle, -1) then
            if IsVehicleSeatFree(vehicle, 0) then
                TaskEnterVehicle(ped, vehicle, -1, 0, 1.5, 1, 0)
            end
        end

        isSliding = false
        RemoveAnimDict(slideDict)
    end)
end

-----------------------------------------------------------------------
-- FEATURE 2: COVER BEHIND VEHICLE + PANIC SHOOT
-----------------------------------------------------------------------
local function getCoverPosition(ped, vehicle)
    local pedCoords = GetEntityCoords(ped)
    local vehCoords = GetEntityCoords(vehicle)
    local vehForward = GetEntityForwardVector(vehicle)
    local vehRight = GetEntityRightVector(vehicle)

    local toPlayer = pedCoords - vehCoords
    local rightDot = toPlayer.x * vehRight.x + toPlayer.y * vehRight.y
    local forwardDot = toPlayer.x * vehForward.x + toPlayer.y * vehForward.y

    local dimsMin, dimsMax = GetModelDimensions(GetEntityModel(vehicle))

    local offset
    local sideName

    if math.abs(rightDot) >= math.abs(forwardDot) then
        local sideSign = rightDot > 0 and 1.0 or -1.0
        sideName = rightDot > 0 and 'right' or 'left'
        offset = vehRight * sideSign * (math.abs(dimsMax.x) + 0.4)
    else
        local sideSign = forwardDot > 0 and 1.0 or -1.0
        sideName = forwardDot > 0 and 'front' or 'rear'
        offset = vehForward * sideSign * (math.abs(dimsMax.y) + 0.4)
    end

    local coverPos = vehCoords + offset
    return coverPos, sideName
end

-----------------------------------------------------------------------
-- PANIC FIRE: Blind-fire over/around the car without aiming
-----------------------------------------------------------------------
local function startPanicFire(ped)
    if isPanicFiring then return end
    isPanicFiring = true

    -- Request panic animations
    lib.requestAnimDict('cover@fire')
    lib.requestAnimDict('cover@move')

    -- Play the blind-fire animation (gun sticks out over cover)
    -- Using the cover fire animation which shows the character popping up and firing wildly
    TaskPlayAnim(ped, 'cover@fire', 'blind_fire_1', 8.0, -4.0, -1, 48, 0, false, false, false)

    -- Add camera shake for the panic feel
    ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', config.panicRecoilShake)

    -- Reduce accuracy significantly during panic fire
    SetPedAccuracy(ped, math.floor(GetPedAccuracy(ped) * (1.0 - config.panicAccuracyLoss)))

    -- Lower the weapon spread for wild inaccurate shooting
    CreateThread(function()
        while isPanicFiring and isInCover do
            local now = GetGameTimer()

            -- Fire a shot at the configured rate
            if now - lastPanicShot >= config.panicFireRate then
                lastPanicShot = now

                -- Get the direction the ped is facing and add random spread
                local pedCoords = GetEntityCoords(ped)
                local pedForward = GetEntityForwardVector(ped)
                local heading = GetEntityHeading(ped)

                -- Add random spray deviation
                local spreadAngle = math.random(-25, 25)
                local rad = math.rad(heading + spreadAngle)
                local shootDir = vector3(-math.sin(rad), math.cos(rad), 0.3 + math.random() * 0.4)

                local weaponHash = GetSelectedPedWeapon(ped)

                -- Only fire if they have a gun
                if weaponHash and weaponHash ~= `WEAPON_UNARMED` then
                    local muzzlePos = pedCoords + vector3(0, 0, 0.8) + pedForward * 0.5

                    -- Force the ped to shoot
                    SetPedShootsAtCoord(ped, muzzlePos.x + shootDir.x * 50.0, muzzlePos.y + shootDir.y * 50.0, muzzlePos.z + shootDir.z * 20.0, false)

                    -- Alternate blind-fire animations for variety
                    local anims = {'blind_fire_1', 'blind_fire_2'}
                    local anim = anims[math.random(#anims)]
                    if not IsEntityPlayingAnim(ped, 'cover@fire', anim, 3) then
                        TaskPlayAnim(ped, 'cover@fire', anim, 8.0, -4.0, -1, 48, 0, false, false, false)
                    end
                end
            end

            -- Re-add camera shake periodically
            if IsGameplayCamShaking() then
                SetGameplayCamShakeAmplitude(config.panicRecoilShake * 0.5)
            else
                ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', config.panicRecoilShake)
            end

            Wait(0)
        end

        -- Cleanup panic fire
        StopGameplayCamShaking(false)

        -- Restore cover idle animation
        if isInCover and not IsPedDeadOrDying(ped) then
            lib.requestAnimDict('cover@unarmed')
            TaskPlayAnim(ped, 'cover@unarmed', 'idle_intro', 8.0, -8.0, -1, 0, 0, false, false, false)
        end

        RemoveAnimDict('cover@fire')
    end)
end

local function stopPanicFire()
    if not isPanicFiring then return end
    isPanicFiring = false
    StopGameplayCamShaking(false)
end

-----------------------------------------------------------------------
-- ENTER COVER
-----------------------------------------------------------------------
local function enterCover()
    if isInCover then return end
    if cache.vehicle then return end
    if isSliding then return end

    local ped = cache.ped
    local pedCoords = GetEntityCoords(ped)
    local vehicle = lib.getClosestVehicle(pedCoords, config.coverMaxDistance, true)

    if not vehicle then return end

    isInCover = true
    coverVehicle = vehicle

    local coverPos, sideName = getCoverPosition(ped, vehicle)

    lib.requestAnimDict('cover@unarmed')

    local vehHeading = GetEntityHeading(vehicle)

    local faceHeading
    if sideName == 'right' then
        faceHeading = vehHeading - 90.0
    elseif sideName == 'left' then
        faceHeading = vehHeading + 90.0
    elseif sideName == 'front' then
        faceHeading = vehHeading + 180.0
    else
        faceHeading = vehHeading
    end

    TaskGoToCoordAnyMeans(ped, coverPos.x, coverPos.y, coverPos.z, 2.0, 0, false, 786603, 0.0)

    local timeout = GetGameTimer() + 2000
    while #(GetEntityCoords(ped) - coverPos) > 0.5 do
        if GetGameTimer() > timeout then break end
        Wait(0)
    end

    SetEntityHeading(ped, faceHeading)

    -- Crouch clipset for low profile
    lib.requestAnimSet('move_ped_crouched')
    SetPedMovementClipset(ped, 'move_ped_crouched', 1.0)
    SetPedStrafeClipset(ped, 'move_ped_crouched_strafing')

    -- Cover idle animation
    TaskPlayAnim(ped, 'cover@unarmed', 'idle_intro', 8.0, -8.0, -1, 0, 0, false, false, false)

    SetPedCanPlayAmbientAnims(ped, false)
    SetPedCanPlayAmbientBaseAnims(ped, false)

    -- Main cover loop
    CreateThread(function()
        while isInCover and coverVehicle do
            local pedCoords = GetEntityCoords(ped)
            local vehCoords = GetEntityCoords(coverVehicle)

            if not DoesEntityExist(coverVehicle) then break end
            if #(pedCoords - vehCoords) > config.coverMaxDistance + 2.0 then break end
            if cache.vehicle then break end

            local hasGun = GetSelectedPedWeapon(ped) ~= `WEAPON_UNARMED`

            -- RIGHT CLICK = Panic fire (blind shoot over cover)
            if IsDisabledControlPressed(0, 25) and hasGun then
                -- Start panic blind-firing
                if not isPanicFiring then
                    startPanicFire(ped)
                end
            else
                -- Stop panic firing when right click released
                if isPanicFiring then
                    stopPanicFire()
                end

                -- LEFT CLICK = aimed shot (pop up, aim, shoot)
                if IsDisabledControlJustPressed(0, 24) and hasGun then
                    lib.requestAnimDict('cover@fire')
                    -- Pop up briefly to take an aimed shot
                    TaskPlayAnim(ped, 'cover@fire', 'fire_aim_high', 8.0, -4.0, -1, 48, 0, false, false, false)
                    SetPedShootsAtCoord(ped, pedCoords.x + GetEntityForwardVector(ped).x * 50.0, pedCoords.y + GetEntityForwardVector(ped).y * 50.0, pedCoords.z + 10.0, false)

                    -- Return to cover idle after a moment
                    SetTimeout(600, function()
                        if isInCover and not isPanicFiring and not IsPedDeadOrDying(ped) then
                            TaskPlayAnim(ped, 'cover@unarmed', 'idle_intro', 8.0, -8.0, -1, 0, 0, false, false, false)
                        end
                    end)
                end

                -- Cover idle when not shooting
                if not IsEntityPlayingAnim(ped, 'cover@unarmed', 'idle_intro', 3)
                    and not IsEntityPlayingAnim(ped, 'cover@fire', 'fire_aim_high', 3)
                    and not IsPedAiming(ped) then
                    TaskPlayAnim(ped, 'cover@unarmed', 'idle_intro', 8.0, -8.0, -1, 0, 0, false, false, false)
                end
            end

            Wait(0)
        end

        exitCover()
    end)
end

function exitCover()
    if not isInCover then return end

    stopPanicFire()
    isInCover = false
    coverVehicle = nil

    local ped = cache.ped

    ClearPedTasks(ped)
    ResetPedMovementClipset(ped, 1.0)
    ResetPedWeaponMovementClipset(ped)
    ResetPedStrafeClipset(ped)
    SetPedCanPlayAmbientAnims(ped, true)
    SetPedCanPlayAmbientBaseAnims(ped, true)

    RemoveAnimSet('move_ped_crouched')
    RemoveAnimDict('cover@unarmed')
    RemoveAnimDict('cover@fire')
end

-----------------------------------------------------------------------
-- KEYBIND: F = Slide over car & enter
-----------------------------------------------------------------------
lib.addKeybind({
    name = 'slide_and_enter',
    description = 'Slide over vehicle and enter (F)',
    defaultKey = 'F',
    onPressed = function()
        if cache.vehicle then return end
        if isInCover then
            exitCover()
            return
        end

        local ped = cache.ped
        local pedCoords = GetEntityCoords(ped)
        local vehicle = lib.getClosestVehicle(pedCoords, config.slideMaxDistance, true)

        if vehicle then
            slideAndEnter()
        end
    end
})

-----------------------------------------------------------------------
-- KEYBIND: Q = Enter/exit vehicle cover
-----------------------------------------------------------------------
lib.addKeybind({
    name = 'vehicle_cover',
    description = 'Take cover behind vehicle (Q)',
    defaultKey = 'Q',
    onPressed = function()
        if cache.vehicle then return end
        if isInCover then
            exitCover()
        else
            enterCover()
        end
    end
})

-----------------------------------------------------------------------
-- Handle cleanup when player enters a vehicle
-----------------------------------------------------------------------
lib.onCache('vehicle', function(vehicle)
    if vehicle then
        if isInCover then
            exitCover()
        end
        isSliding = false
    end
end)

-----------------------------------------------------------------------
-- Handle player death / ragdoll cleanup
-----------------------------------------------------------------------
CreateThread(function()
    while true do
        if isInCover and (IsPedDeadOrDying(cache.ped) or IsPedRagdoll(cache.ped)) then
            exitCover()
        end
        Wait(500)
    end
end)
