-- Livestock Interaction
exports.ox_target:addModel({`a_c_cow`, `a_c_hen`}, {
    {
        label = "Harvest Resources",
        icon = "fas fa-bucket",
        onSelect = function(data)
            HarvestLivestock(data.entity)
        end
    }
})

function HarvestLivestock(entity)
    local model = GetEntityModel(entity)
    local label = (model == `a_c_cow`) and 'Milking cow...' or 'Gathering eggs...'
    
    if lib.progressBar({
        duration = 10000,
        label = label,
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
    }) then
        local item = (model == `a_c_cow`) and 'farm_milk' or 'farm_egg'
        TriggerServerEvent('zh-mystic:server:harvest', item)
    end
end

-- Witchcraft Rituals (Female Exclusive)
exports.ox_target:addModel(`prop_test_cauldron_01`, {
    {
        label = "Perform Shadow Rite",
        icon = "fas fa-moon",
        onSelect = function()
            PerformRitual()
        end,
        canInteract = function()
            local model = GetEntityModel(cache.ped)
            return model == `mp_f_freemode_01` -- Female Ped Only
        end
    }
})

function PerformRitual()
    if lib.progressBar({
        duration = 20000,
        label = "Invoking the Shadow-Rite...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'amb@world_human_yoga@female@base', clip = 'base_a' }
    }) then
        TriggerServerEvent('zh-mystic:server:completeRitual')
        lib.notify({title = 'Rite Manifested', description = 'The Moon provides. Shadow-Step enabled.', type = 'success'})
    end
end

-- Alchemy Synthesis
exports.ox_target:addModel(`prop_devin_box_01`, {
    {
        label = "Synthesize Elixir",
        icon = "fas fa-vial-circle-check",
        onSelect = function()
            OpenAlchemyMenu()
        end
    }
})

function OpenAlchemyMenu()
    lib.registerContext({
        id = 'alchemy_menu',
        title = 'RANSOM_ALCHEMICAL_LAB',
        options = {
            {
                title = 'Elixir of Stamina',
                description = 'Requires: 2x Milk, 5x Mystic Herbs',
                onSelect = function() StartAlchemy('stamina') end
            },
            {
                title = 'Elixir of Fortune',
                description = 'Requires: 1x Egg, 10x Gold Dust',
                onSelect = function() StartAlchemy('fortune') end
            }
        }
    })
    lib.showContext('alchemy_menu')
end

function StartAlchemy(type)
    if lib.progressBar({
        duration = 15000,
        label = "Brewing elixir...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@cooking@', clip = 'look_around_v3_monitor' }
    }) then
        TriggerServerEvent('zh-mystic:server:finishAlchemy', type)
    end
end
