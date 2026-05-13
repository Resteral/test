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
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped) + GetEntityForwardVector(ped) * 1.5
    
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(1) end
    
    local prop = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    PlaceObjectOnGroundProperly(prop)
    
    -- In a full system, we would use ox_lib's positioning here.
    -- For now, we'll finalize the placement.
    exports.qbx_core:Notify("Furniture placed. Tactical functionality initialized.", "success")
    TriggerServerEvent('zh-housing:server:saveFurniture', model, GetEntityCoords(prop), GetEntityRotation(prop))
end
