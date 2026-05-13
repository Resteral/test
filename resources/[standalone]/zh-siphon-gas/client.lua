exports.ox_target:addGlobalVehicle({
    {
        label = "Siphon Gasoline",
        icon = "fas fa-faucet",
        items = {"siphon_tube", "empty_can"},
        onSelect = function(data)
            SiphonGas(data.entity)
        end,
        canInteract = function(entity)
            return GetVehicleFuelLevel(entity) > 5.0
        end
    }
})

function SiphonGas(entity)
    local fuel = GetVehicleFuelLevel(entity)
    
    if lib.progressBar({
        duration = 12000,
        label = "Siphoning fuel from tank...",
        useWhileDead = false,
        canCancel = true,
        anim = {
            dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@',
            clip = 'weed_stand_check_low_dump_v2_inspector'
        },
        prop = {
            model = `prop_cs_fuel_line`,
            bone = 28422,
            pos = vec3(0.0, 0.0, 0.0),
            rot = vec3(0.0, 0.0, 0.0)
        }
    }) then
        local extracted = math.min(fuel, 25.0)
        SetVehicleFuelLevel(entity, fuel - extracted)
        TriggerServerEvent('zh-siphon:server:fillCan', extracted)
    end
end
