-- ZH Housing Oasis: Furniture Interaction System
local placedProps = {}

-- Interaction Logic
exports.ox_target:addModel({ `prop_cooker_03`, `prop_sink_06`, `gr_prop_gr_bench_02a` }, {
    {
        label = "Access Appliance",
        icon = "fas fa-utensils",
        onSelect = function(data)
            local model = GetEntityModel(data.entity)
            if model == `prop_cooker_03` then
                OpenCookingMenu()
            elseif model == `prop_sink_06` then
                WashHands()
            elseif model == `gr_prop_gr_bench_02a` then
                OpenWorkbenchMenu()
            end
        end
    }
})

function OpenCookingMenu()
    exports.ox_inventory:openInventory('crafting', { type = 'HomeCooking' })
end

function OpenWorkbenchMenu()
    exports.ox_inventory:openInventory('crafting', { type = 'HomeWorkbench' })
end

function WashHands()
    if lib.progressBar({
        duration = 5000,
        label = 'Washing Hands...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'amb@world_human_bum_standing@base', clip = 'base' }
    }) then
        exports.qbx_core:Notify("Your hands are now clean.", "success")
    end
end

-- Item Use: Placement Logic
exports.qbx_core:CreateUseableItem('housing_stove', function() StartPlacement(`prop_cooker_03`, 'housing_stove') end)
exports.qbx_core:CreateUseableItem('housing_sink', function() StartPlacement(`prop_sink_06`, 'housing_sink') end)
exports.qbx_core:CreateUseableItem('housing_bench', function() StartPlacement(`gr_prop_gr_bench_02a`, 'housing_bench') end)

function StartPlacement(model, itemName)
    local ped = cache.ped
    local coords = GetEntityCoords(ped) + GetEntityForwardVector(ped) * 1.5
    
    lib.requestModel(model)
    local prop = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityCollision(prop, false, false)
    SetEntityAlpha(prop, 150, false)

    local placing = true
    lib.showTextUI('[E] Place | [Q/R] Rotate | [Esc] Cancel', {position = 'top-center'})

    while placing do
        Wait(0)
        DisableControlAction(0, 24, true) -- Attack
        DisableControlAction(0, 25, true) -- Aim
        
        local hit, _, endCoords, _, _ = ScreenToWorld()
        if hit then
            SetEntityCoords(prop, endCoords.x, endCoords.y, endCoords.z)
        end

        if IsControlPressed(0, 44) then -- Q
            SetEntityRotation(prop, 0.0, 0.0, GetEntityRotation(prop).z + 2.0)
        end
        if IsControlPressed(0, 45) then -- R
            SetEntityRotation(prop, 0.0, 0.0, GetEntityRotation(prop).z - 2.0)
        end

        if IsControlJustReleased(0, 38) then -- E
            placing = false
            SetEntityCollision(prop, true, true)
            SetEntityAlpha(prop, 255, false)
            PlaceObjectOnGroundProperly(prop)
            FreezeEntityPosition(prop, true)
            
            local finalCoords = GetEntityCoords(prop)
            local finalRot = GetEntityRotation(prop)
            
            TriggerServerEvent('zh-housing:server:saveFurniture', model, finalCoords, finalRot)
            lib.notify({title = 'Furniture Set', type = 'success'})
        end

        if IsControlJustReleased(0, 177) then -- Esc
            placing = false
            DeleteEntity(prop)
        end
    end
    lib.hideTextUI()
end

function ScreenToWorld()
    local camCoords = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(0)
    local forward = RotationToDirection(camRot)
    local target = camCoords + (forward * 10.0)
    
    local ray = StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, target.x, target.y, target.z, -1, cache.ped, 0)
    return GetShapeTestResult(ray)
end

function RotationToDirection(rotation)
    local adjustedRotation = vec3(
        (math.pi / 180) * rotation.x,
        (math.pi / 180) * rotation.y,
        (math.pi / 180) * rotation.z
    )
    local direction = vec3(
        -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.sin(adjustedRotation.x)
    )
    return direction
end
