-- ZH EMS Elite: Injury & Damage Tracker
local limbHealth = {
    ["HEAD"] = 100.0,
    ["TORSO"] = 100.0,
    ["L_ARM"] = 100.0,
    ["R_ARM"] = 100.0,
    ["L_LEG"] = 100.0,
    ["R_LEG"] = 100.0
}
local isBleeding = false

-- Bone Mapping for Damage Tracking
local boneMap = {
    [31086] = "HEAD", [39317] = "HEAD",
    [0] = "TORSO", [24816] = "TORSO", [24817] = "TORSO", [24818] = "TORSO",
    [64729] = "L_ARM", [45509] = "L_ARM", [61163] = "L_ARM",
    [57005] = "R_ARM", [40269] = "R_ARM", [28252] = "R_ARM",
    [63923] = "L_LEG", [58271] = "L_LEG", [2108] = "L_LEG", [14201] = "L_LEG",
    [36864] = "R_LEG", [52301] = "R_LEG", [20781] = "R_LEG", [35502] = "R_LEG"
}

-- Damage Loop
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if HasEntityBeenDamagedByAnyPed(ped) then
            local _, bone = GetPedLastDamageBone(ped)
            local limb = boneMap[bone] or "TORSO"
            
            limbHealth[limb] = math.max(0.0, limbHealth[limb] - 20.0)
            isBleeding = true
            
            exports.qbx_core:Notify("Injury Sustained: " .. limb, "error")
            ClearEntityLastDamageEntity(ped)
        end
        
        ApplyLimbEffects(ped)
        Wait(2000)
    end
end)

function ApplyLimbEffects(ped)
    -- Leg Injury: Limping
    if limbHealth["L_LEG"] < 50.0 or limbHealth["R_LEG"] < 50.0 then
        RequestAnimSet("move_m@limping@a")
        while not HasAnimSetLoaded("move_m@limping@a") do Wait(1) end
        SetPedMovementClipset(ped, "move_m@limping@a", 1.0)
    else
        ResetPedMovementClipset(ped, 0.0)
    end

    -- Bleeding Logic
    if isBleeding then
        local health = GetEntityHealth(ped)
        SetEntityHealth(ped, health - 1)
        if math.random(1, 100) > 80 then
            exports.qbx_core:Notify("You are bleeding out...", "error")
        end
    end
    
    -- Head Injury: Visual Shaking
    if limbHealth["HEAD"] < 30.0 then
        ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", 0.05)
    end
end

-- Export for Treatment
exports('HealLimb', function(limb, amount)
    limbHealth[limb] = math.min(100.0, limbHealth[limb] + amount)
    if limbHealth["HEAD"] == 100.0 and limbHealth["TORSO"] == 100.0 then
        isBleeding = false
    end
end)
