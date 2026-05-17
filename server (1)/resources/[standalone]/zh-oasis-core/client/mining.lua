local qbx = exports.qbx_core

local MineableRocks = {
    `prop_rock_1_a`, `prop_rock_1_b`, `prop_rock_1_c`, `prop_rock_1_d`,
    `prop_test_rocks01`, `prop_test_rocks02`, `prop_test_rocks03`, `prop_test_rocks04`
}

CreateThread(function()
    exports.ox_target:addModel(MineableRocks, {
        {
            name = 'mine_rock',
            icon = 'fas fa-hammer',
            label = 'Extract Minerals',
            items = {'pickaxe', 'industrial_drill'}, -- Require tool
            onSelect = function(data)
                StartMining(data.entity)
            end
        }
    })
end)

function StartMining(entity)
    local bonus = exports['zh-oasis-core']:GetLaborBonus()
    
    if lib.progressBar({
        duration = math.floor(10000 * bonus),
        label = 'Fracturing geological substrate...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'amb@world_human_hammering@male@base', clip = 'base' },
        prop = { model = `prop_tool_pickaxe`, bone = 57005, pos = vec3(0.1, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
    }) then
        TriggerServerEvent('zh-oasis:server:finishMining', GetEntityCoords(entity))
        lib.notify({ title = 'Extraction Successful', description = 'Minerals secured for exfiltration.', type = 'success' })
    end
end
