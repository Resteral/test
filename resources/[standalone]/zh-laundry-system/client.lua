local washingMachines = {
    `prop_washing_m_01`, `prop_dryer_01`, `v_res_fridgemodsml`
}

exports.ox_target:addModel(washingMachines, {
    {
        label = "Start Money Wash",
        icon = "fas fa-soap",
        onSelect = function(data)
            StartWashing(data.entity)
        end,
        canInteract = function()
            return exports.ox_inventory:Search('count', 'black_money') > 0 or exports.ox_inventory:Search('count', 'dirty_money') > 0
        end
    }
})

function StartWashing(entity)
    local input = lib.inputDialog('Laundry Protocol', {
        {type = 'select', label = 'Currency Tier', options = {
            {value = 'blood', label = 'Blood Money (15m Cycle)'},
            {value = 'dirty', label = 'Dirty Money (2m Cycle)'}
        }, required = true},
        {type = 'number', label = 'Amount to Wash', icon = 'dollar-sign', required = true}
    })

    if not input then return end

    if lib.progressBar({
        duration = 5000,
        label = "Loading machine...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'mp_common', clip = 'givetake2_a' }
    }) then
        TriggerServerEvent('zh-laundry:server:startProcess', input[2], input[1])
    end
end
