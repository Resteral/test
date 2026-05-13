-- ZH Vehicle Actions: Sabotage Suite
local sabotageItems = { "knife", "switchblade", "dagger", "wire_cutters" }

-- Slash Tires
exports.ox_target:addGlobalVehicle({
    {
        label = "Slash Tire",
        icon = "fas fa-shredder",
        items = { "knife", "switchblade", "dagger" },
        canInteract = function(entity, distance, coords, name, bone)
            return bone and bone:find("wheel")
        end,
        onSelect = function(data)
            local bone = data.bone
            local wheelIdx = GetWheelIndexFromBone(bone)
            if wheelIdx then
                SabotageVehicle(data.entity, "tire", wheelIdx)
            end
        end
    },
    {
        label = "Cut Brake Lines",
        icon = "fas fa-cut",
        items = { "wire_cutters" },
        onSelect = function(data)
            SabotageVehicle(data.entity, "brakes")
        end
    }
})

function GetWheelIndexFromBone(bone)
    local wheels = {
        ["wheel_lf"] = 0, ["wheel_rf"] = 1,
        ["wheel_lm1"] = 2, ["wheel_rm1"] = 3,
        ["wheel_lr"] = 4, ["wheel_rr"] = 5
    }
    return wheels[bone]
end

function SabotageVehicle(veh, type, index)
    if lib.progressBar({
        duration = 5000,
        label = type == "tire" and "Slashing Tire..." or "Cutting Brake Lines...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        if type == "tire" then
            SetVehicleTyreBurst(veh, index, false, 1000.0)
            exports.qbx_core:Notify("Tire slashed successfully.", "success")
        elseif type == "brakes" then
            -- Tactical Sabotage: Reduce brake force to near zero
            SetVehicleHandlingFloat(veh, 'CHandlingData', 'fBrakeForce', 0.05)
            exports.qbx_core:Notify("Brake lines severed.", "success")
            
            -- Alert owner if nearby or trigger alarm
            if GetVehicleDoorLockStatus(veh) == 2 then
                SetVehicleAlarm(veh, true)
                StartVehicleAlarm(veh)
            end
        end
    end
end
