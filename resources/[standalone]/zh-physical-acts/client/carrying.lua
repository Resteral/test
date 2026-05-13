local carryingObj = nil
local isCarrying = false

-- Pick Up (Ctrl + Space)
lib.addKeybind({
    name = 'pick_up_heavy',
    description = 'Pick Up Heavy Object',
    defaultKey = 'SPACE',
    onPressed = function()
        if not IsControlPressed(0, 36) then return end -- L-Ctrl
        if isCarrying then return end

        local hit, entity, coords, normal = lib.raycast.cam(1, 3)
        if hit and DoesEntityExist(entity) and not IsEntityAPed(entity) then
            StartCarrying(entity)
        end
    end
})

-- Throw (Ctrl + B)
lib.addKeybind({
    name = 'throw_heavy',
    description = 'Throw Heavy Object / Item from Vehicle',
    defaultKey = 'B',
    onPressed = function()
        if not IsControlPressed(0, 36) then return end -- L-Ctrl
        
        if IsPedInAnyVehicle(PlayerPedId(), false) then
            TossFromVehicle()
        elseif isCarrying then
            ThrowObject()
        end
    end
})

function TossFromVehicle()
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    local speed = GetEntitySpeed(vehicle)
    
    -- Select current item logic could go here
    -- For now, let's assume we are tossing a generic "Contraband" prop for visual
    local model = `prop_paper_bag_01`
    lib.requestModel(model)
    
    local coords = GetEntityCoords(PlayerPedId())
    local obj = CreateObject(model, coords.x, coords.y, coords.z, true, true, false)
    
    local forward = GetEntityForwardVector(vehicle)
    local side = GetEntityMatrix(vehicle)
    
    -- Launch out of the side window
    ApplyForceToEntity(obj, 1, (forward.x * speed) + (side.x * 5.0), (forward.y * speed) + (side.y * 5.0), 2.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
    
    exports.qbx_core:Notify('You tossed the package out the window!', 'inform')
end

function StartCarrying(entity)
    isCarrying = true
    carryingObj = entity
    
    NetworkRequestControlOfEntity(entity)
    while not NetworkHasControlOfEntity(entity) do Wait(0) end
    
    AttachEntityToEntity(entity, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 28422), 0.0, 0.2, 0.2, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    lib.requestAnimDict('anim@heists@box_carry@')
    TaskPlayAnim(PlayerPedId(), 'anim@heists@box_carry@', 'walk', 8.0, -8.0, -1, 49, 0, false, false, false)
    
    -- Strength Gain
    TriggerServerEvent('zh-physical:server:gainStat', 'strength', 0.1)
    
    CreateThread(function()
        while isCarrying do
            if not IsEntityPlayingAnim(PlayerPedId(), 'anim@heists@box_carry@', 'walk', 3) then
                TaskPlayAnim(PlayerPedId(), 'anim@heists@box_carry@', 'walk', 8.0, -8.0, -1, 49, 0, false, false, false)
            end
            DisableControlAction(0, 21, true) -- Sprint
            DisableControlAction(0, 22, true) -- Jump
            Wait(0)
        end
    end)
end

function ThrowObject()
    isCarrying = false
    DetachEntity(carryingObj, true, true)
    
    local forward = GetEntityForwardVector(PlayerPedId())
    ApplyForceToEntity(carryingObj, 1, forward.x * 10.0, forward.y * 10.0, forward.z * 5.0 + 2.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
    
    StopAnimTask(PlayerPedId(), 'anim@heists@box_carry@', 'walk', 1.0)
    carryingObj = nil
    
    exports.qbx_core:Notify('You launched the object!', 'success')
end
