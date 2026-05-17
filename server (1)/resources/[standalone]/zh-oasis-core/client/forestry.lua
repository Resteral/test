local qbx = exports.qbx_core

local TreeModels = {
    `test_tree_cedar_01`, `test_tree_cedar_02`, `test_tree_cedar_03`,
    `test_tree_forest_01`, `prop_tree_pine_01`, `prop_tree_birch_01`,
    `prop_tree_pine_02`, `prop_tree_stump_01`
}

CreateThread(function()
    exports.ox_target:addModel(TreeModels, {
        {
            name = 'chop_tree',
            icon = 'fas fa-axe',
            label = 'Harvest Hardwood',
            items = 'tactical_hatchet',
            onSelect = function(data)
                StartChopping(data.entity)
            end
        }
    })
end)

function StartChopping(entity)
    local bonus = exports['zh-oasis-core']:GetLaborBonus()
    
    if lib.progressBar({
        duration = math.floor(10000 * bonus),
        label = 'Harvesting timber...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'amb@world_human_hammering@male@base', clip = 'base' },
        prop = { model = `prop_w_me_hatchet`, bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
    }) then
        TriggerServerEvent('zh-oasis:server:finishChopping', coords)
        
        -- Physical feedback (Sound)
        PlaySoundFromCoord(-1, "Wood_Chop", coords.x, coords.y, coords.z, "DLC_HEISTS_BIOLAB_FINALE_SOUNDS", 0, 0, 0)
    end
end
