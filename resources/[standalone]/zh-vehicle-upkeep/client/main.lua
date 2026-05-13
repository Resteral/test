-- ZH Vehicle Upkeep: Client-Side Logic
local currentVehicle = nil
local vehicleStats = {
    oil = 100.0,
    brakes = 100.0,
    coolant = 100.0
}

-- Degradation Loop
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        
        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
            if GetIsVehicleEngineRunning(veh) then
                -- Standard Drainage (Scales with usage)
                local rpm = GetVehicleCurrentRpm(veh)
                local speed = GetEntitySpeed(veh)
                
                vehicleStats.oil = math.max(0.0, vehicleStats.oil - (0.001 * rpm))
                vehicleStats.coolant = math.max(0.0, vehicleStats.coolant - (0.001 * rpm))
                
                if speed > 5.0 and IsControlPressed(0, 72) then -- Braking while moving
                    vehicleStats.brakes = math.max(0.0, vehicleStats.brakes - 0.005)
                end
                
                ApplyVehiclePenalties(veh)
            end
        end
        Wait(5000)
    end
end)

function ApplyVehiclePenalties(veh)
    -- Low Oil: Engine starts to smoke and eventually dies
    if vehicleStats.oil < 10.0 then
        SetVehicleEngineHealth(veh, GetVehicleEngineHealth(veh) - 1.0)
        if vehicleStats.oil <= 0.0 then
            SetVehicleEngineCanDegrade(veh, true)
            exports.qbx_core:Notify("ENGINE SEIZING: NO OIL DETECTED", "error")
        end
    end

    -- Low Coolant: Overheating
    if vehicleStats.coolant < 10.0 then
        SetVehicleEngineTemperature(veh, 120.0)
        if math.random(1, 100) > 95 then
            StartVehicleFire(veh)
        end
    end

    -- Low Brakes: Soft brakes
    if vehicleStats.brakes < 10.0 then
        SetVehicleHandlingFloat(veh, "CHandlingData", "fBrakeForce", 0.1)
        exports.qbx_core:Notify("BRAKE FAILURE IMMINENT", "error")
    end
end

-- Refill Exports
exports('RefillOil', function()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 then return end
    
    if lib.progressBar({ duration = 5000, label = 'Refilling Engine Oil...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' } }) then
        vehicleStats.oil = 100.0
        exports.qbx_core:Notify("Engine Oil Refilled", "success")
    end
end)

exports('RefillCoolant', function()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 then return end
    
    if lib.progressBar({ duration = 5000, label = 'Refilling Coolant...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' } }) then
        vehicleStats.coolant = 100.0
        exports.qbx_core:Notify("Engine Coolant Refilled", "success")
    end
end)

exports('RefillBrakes', function()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 then return end
    
    if lib.progressBar({ duration = 5000, label = 'Refilling Brake Fluid...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' } }) then
        vehicleStats.brakes = 100.0
        exports.qbx_core:Notify("Brake Fluid Refilled", "success")
    end
end)

RegisterNetEvent('zh-vehicle-upkeep:client:useItem', function(exportName)
    exports['zh-vehicle-upkeep'][exportName]()
end)
