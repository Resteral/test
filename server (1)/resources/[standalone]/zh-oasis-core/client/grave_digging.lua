local qbx = exports.qbx_core

local GraveModels = {
    `prop_grave_01`, `prop_grave_02`, `prop_grave_03`, `prop_grave_04`, `prop_grave_05`, `prop_grave_06`, `prop_grave_07`,
    `prop_grave_marker_01`, `prop_grave_marker_02`, `prop_grave_marker_03`
}

CreateThread(function()
    exports.ox_target:addModel(GraveModels, {
        {
            name = 'dig_grave',
            icon = 'fas fa-shovel',
            label = 'Exhume Grave Site',
            items = 'shovel',
            onSelect = function(data)
                StartDigging(data.entity)
            end
        }
    })
end)

function StartDigging(entity)
    local bonus = exports['zh-oasis-core']:GetLaborBonus()
    local coords = GetEntityCoords(entity)
    
    -- Check if recently dug (cooldown check)
    if lib.progressBar({
        duration = math.floor(15000 * bonus),
        label = 'Exhuming grave...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true, mouse = false },
        anim = { dict = 'amb@world_human_gardener_plant@male@base', clip = 'base' },
        prop = { model = `prop_tool_shovel`, bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
    }) then
        TriggerServerEvent('zh-oasis:server:finishGraveDig')
        
        -- Police Alert (30% chance)
        local hasStealth = exports['zh-oasis-core']:HasSkill('wraith_stealth')
        local hasGhostGloves = exports.ox_inventory:Search('count', 'ghost_gloves') > 0
        
        if hasStealth or hasGhostGloves then
            lib.notify({ title = 'STEALTH ACTIVE', description = 'Neural presence or ghost gloves masked: Police dispatch bypassed.', type = 'success' })
        else
            if math.random(100) > 70 then
                TriggerServerEvent('zh-police:server:reportCrime', coords, 'Grave Desecration')
            end
        end
    end
end
