-- Cocaine Processing (The "Cutting" Minigame)
local function StartCocaineCooking()
    exports.qbx_core:Notify('Initializing Cocaine Refining. Ensure precision.', 'inform')
    
    -- Multi-stage Skill Check
    local success = lib.skillCheck({'easy', 'medium', 'hard'}, {'w', 'a', 's', 'd'})
    
    if success then
        if lib.progressBar({ duration = 10000, label = 'Refining Paste...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@amb@business@coc@coc_unpack_cut@', clip = 'full_cut_v6_coccutter' } }) then
            TriggerServerEvent('zh-drug:server:finishCocaine')
        end
    else
        exports.qbx_core:Notify('Purity compromised. Batch ruined.', 'error')
    end
end

-- Meth Lab (The "Thermal Stability" Minigame)
local function StartMethCooking()
    exports.qbx_core:Notify('Stabilizing Meth Reactor. Keep the temperature steady.', 'warning')
    
    -- High-Intensity Skill Check (Rapid Sequence)
    local success = lib.skillCheck({'hard', 'hard', 'hard'}, {'1', '2', '3', '4'})
    
    if success then
        if lib.progressBar({ duration = 15000, label = 'Synthesizing Crystals...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@cooking@', clip = 'look_around_v1_cooker' } }) then
            TriggerServerEvent('zh-drug:server:finishMeth')
        end
    else
        exports.qbx_core:Notify('Chemical imbalance detected! Explosion imminent!', 'error')
        AddExplosion(GetEntityCoords(PlayerPedId()), 2, 1.0, true, false, 1.0)
    end
end

-- Safe Cracking (The "Dial" Minigame)
exports('jewelry_safe', function(data, slot)
    exports.qbx_core:Notify('Analyzing Safe Tumblers...', 'inform')
    
    -- Complex Sequence
    local success = lib.skillCheck({'medium', 'hard', 'hard', 'medium'}, {'e'})
    
    if success then
        if lib.progressBar({ duration = 20000, label = 'Cracking High-Security Safe...', useWhileDead = false, canCancel = true, anim = { dict = 'mini@safe_cracking', clip = 'idle_base' } }) then
            TriggerServerEvent('zh-safe:server:openSafe')
        end
    else
        exports.qbx_core:Notify('Lock jammed. You need to reset the mechanism.', 'error')
    end
end)
