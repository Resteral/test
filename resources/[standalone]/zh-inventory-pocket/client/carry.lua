local carryingObject = nil
local objectType = nil -- 'light' or 'heavy'

local props = {
    light = {
        { label = "Tactical Case", model = `prop_ld_case_01` },
        { label = "Tactical Console", model = `prop_laptop_01a` },
        { label = "Brick", model = `prop_brick_grey_01` },
        { label = "Tool Box", model = `prop_tool_box_04` },
        { label = "Medkit", model = `prop_ld_health_pack` }
    },
    heavy = {
        { label = "Supply Crate", model = `prop_box_con_01a` },
        { label = "Industrial Barrel", model = `prop_barrel_02a` },
        { label = "Engine Block", model = `prop_engine_hoist` }
    }
}

-- Radial Menu Registration
lib.addRadialItem({
    id = 'physical_assets',
    icon = 'box-open',
    label = 'Physical Assets',
    menu = 'physical_assets_menu'
})

local options = {}
for _, item in ipairs(props.light) do
    table.insert(options, {
        label = 'Light: ' .. item.label,
        icon = 'hand-holding',
        onSelect = function() SpawnPhysicalProp(item.model, 'light') end
    })
end
for _, item in ipairs(props.heavy) do
    table.insert(options, {
        label = 'Heavy: ' .. item.label,
        icon = 'weight-hanging',
        onSelect = function() SpawnPhysicalProp(item.model, 'heavy') end
    })
end

lib.registerRadial({
    id = 'physical_assets_menu',
    items = options
})

function SpawnPhysicalProp(model, type)
    if carryingObject then return lib.notify({title = 'Hands Occupied', type = 'error'}) end
    
    local playerPed = cache.ped
    lib.requestModel(model)
    local coords = GetEntityCoords(playerPed)
    local obj = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    
    CarryObject(obj, type)
end

function CarryObject(obj, type)
    local playerPed = cache.ped
    carryingObject = obj
    objectType = type
    
    if type == 'light' then
        AttachEntityToEntity(obj, playerPed, GetPedBoneIndex(playerPed, 57005), 0.1, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
        
        -- Add Interaction for Console when dropped
        if GetEntityModel(obj) == `prop_laptop_01a` then
            exports.ox_target:addLocalEntity(obj, {
                {
                    name = 'access_network',
                    label = 'Access Encrypted Network',
                    icon = 'fas fa-terminal',
                    onSelect = function()
                        TriggerEvent('zh-hacker:client:openTerminal')
                    end
                }
            })
        end

        lib.notify({title = 'Carrying Light Asset', description = 'Left Click to THROW.', type = 'inform'})
    else
        AttachEntityToEntity(obj, playerPed, GetPedBoneIndex(playerPed, 24818), 0.0, 0.4, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
        lib.notify({title = 'Carrying Heavy Asset', description = 'Movement speed restricted.', type = 'warning'})
    end
end

-- Carry/Throw Logic Loop
CreateThread(function()
    while true do
        local sleep = 500
        if carryingObject then
            sleep = 0
            if objectType == 'heavy' then
                DisableControlAction(0, 21, true) -- Sprint
                if not IsEntityPlayingAnim(cache.ped, "anim@heists@box_carry@", "walk", 3) then
                    lib.requestAnimDict("anim@heists@box_carry@")
                    TaskPlayAnim(cache.ped, "anim@heists@box_carry@", "walk", 8.0, -8.0, -1, 49, 0, false, false, false)
                end
            end
            
            -- Throw/Drop
            if IsControlJustPressed(0, 24) then -- Attack (Left Click)
                if objectType == 'light' then
                    ThrowObject()
                else
                    DropObject()
                end
            end
            
            -- Right Click to Drop Light
            if IsControlJustPressed(0, 25) and objectType == 'light' then
                DropObject()
            end
        end
        Wait(sleep)
    end
end)

function ThrowObject()
    local playerPed = cache.ped
    local obj = carryingObject
    DetachEntity(obj, true, true)
    
    local forward = GetEntityForwardVector(playerPed)
    local force = 15.0
    ApplyForceToEntity(obj, 1, forward.x * force, forward.y * force, forward.z * force + 2.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
    
    carryingObject = nil
    objectType = nil
    StopAnimTask(playerPed, "anim@heists@box_carry@", "walk", 1.0)
end

function DropObject()
    local playerPed = cache.ped
    DetachEntity(carryingObject, true, true)
    PlaceObjectOnGroundProperly(carryingObject)
    
    carryingObject = nil
    objectType = nil
    StopAnimTask(playerPed, "anim@heists@box_carry@", "walk", 1.0)
end
