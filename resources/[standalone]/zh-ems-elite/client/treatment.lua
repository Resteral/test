-- ZH EMS Elite: Treatment & Medical Actions

-- Bandage Action
exports('UseBandage', function()
    if lib.progressBar({ duration = 5000, label = 'Applying Bandage...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' } }) then
        exports['zh-ems-elite']:HealLimb("TORSO", 10.0)
        exports.qbx_core:Notify("Bleeding stabilized.", "success")
    end
end)

-- Medkit Action
exports('UseMedkit', function()
    if lib.progressBar({ duration = 15000, label = 'Performing Field Surgery...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@narcotics@funding@success', clip = 'success_reaction' } }) then
        for limb, _ in pairs({HEAD=1, TORSO=1, L_ARM=1, R_ARM=1, L_LEG=1, R_LEG=1}) do
            exports['zh-ems-elite']:HealLimb(limb, 50.0)
        end
        exports.qbx_core:Notify("Wounds treated. Major trauma stabilized.", "success")
    end
end)

-- Splint Action
exports('UseSplint', function()
    if lib.progressBar({ duration = 8000, label = 'Securing Splint...', useWhileDead = false, canCancel = true, anim = { dict = 'amb@medic@standing@tendtodead@base', clip = 'base' } }) then
        exports['zh-ems-elite']:HealLimb("L_LEG", 100.0)
        exports['zh-ems-elite']:HealLimb("R_LEG", 100.0)
        exports.qbx_core:Notify("Legs secured. Mobility restored.", "success")
    end
end)

-- Register Net Events for Items
RegisterNetEvent('zh-ems-elite:client:useItem', function(action)
    exports['zh-ems-elite'][action]()
end)
