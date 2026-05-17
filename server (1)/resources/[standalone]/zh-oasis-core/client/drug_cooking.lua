local qbx = exports.qbx_core

-- MODELS FOR INTERACTION
local CookingModels = {
    `prop_stove_01`, `prop_cooker_03`, `v_res_kitchen_cooker`, -- Stoves
    `prop_tool_bench_02`, `prop_ind_bench_01`, `v_res_tre_bench` -- Benches
}

CreateThread(function()
    exports.ox_target:addModel(CookingModels, {
        {
            name = 'cook_meth',
            icon = 'fas fa-vial',
            label = 'Synthesize Methamphetamine',
            onSelect = function(data)
                StartCookingProcess('meth', data.entity)
            end,
            items = {'chemical_base', 'phenylacetic_acid', 'laboratory_glassware'}
        },
        {
            name = 'cook_coke',
            icon = 'fas fa-mortar-pestle',
            label = 'Process Cocaine Base',
            onSelect = function(data)
                StartCookingProcess('coke', data.entity)
            end,
            items = {'coca_leaves', 'ammonia', 'cooking_pot'}
        },
        {
            name = 'cook_stim',
            icon = 'fas fa-capsules',
            label = 'Synthesize Adrenaline Stim Pills',
            onSelect = function(data)
                StartCookingProcess('stim_pill', data.entity)
            end,
            items = {'chemical_base', 'stimulant_extract', 'empty_capsule', 'laboratory_glassware'}
        }
    })
end)

function StartCookingProcess(drugType, entity)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(entity)
    
    lib.notify({ title = 'Cooking Initiated', description = 'Balance the chemical pressure to avoid catastrophic failure.', type = 'warning' })
    
    -- Stage 1: Preparation
    TaskTurnPedToFaceEntity(ped, entity, 1000)
    Wait(1000)
    
    if not lib.progressBar({
        duration = 5000,
        label = 'Mixing precursors...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@monitoring@', clip = 'look_around_01_monitor' }
    }) then return end

    -- Stage 2: Synthesis (Skill Checks)
    local success = true
    local failCount = 0
    
    -- Multi-stage minigame
    for i = 1, 3 do
        local difficulty = {'easy', 'medium', 'hard'}
        if not lib.skillCheck({difficulty[i]}, {'w', 'a', 's', 'd'}) then
            failCount = failCount + 1
            lib.notify({ title = 'System Volatile', description = 'Pressure spiking! Stabilize immediately!', type = 'error' })
            if failCount >= 2 then
                TriggerExplosion(coords)
                return
            end
        end
        Wait(2000)
    end

    -- Stage 3: Finalization
    if lib.progressBar({
        duration = 10000,
        label = 'Filtering final product...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@meth@meth_smash_weight_check@', clip = 'smash_01' }
    }) then
        TriggerServerEvent('zh-oasis:server:finishDrugCook', drugType)
        lib.notify({ title = 'Batch Complete', description = 'Purity within acceptable tactical margins.', type = 'success' })
    else
        lib.notify({ title = 'Batch Ruined', description = 'You abandoned the cook. The reagents are contaminated.', type = 'error' })
    end
end

function TriggerExplosion(coords)
    AddExplosion(coords.x, coords.y, coords.z, 2, 5.0, true, false, 1.0)
    lib.notify({ title = 'CRITICAL FAILURE', description = 'The volatile mixture detonated!', type = 'error' })
    -- Injury logic
    local ped = PlayerPedId()
    SetEntityHealth(ped, GetEntityHealth(ped) - 50)
    
    -- Alert Police
    TriggerServerEvent('zh-police:server:explosionReport', coords)
end
