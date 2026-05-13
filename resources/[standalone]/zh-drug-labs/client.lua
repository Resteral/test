local currentBench = nil

exports.ox_inventory:displayMetadata({
    purity = 'Purity Level'
})

RegisterNetEvent('zh-drug-labs:client:placeBench', function()
    local interior = GetInteriorFromEntity(cache.ped)
    if interior == 0 then
        lib.notify({title = 'Deployment Error', description = 'Laboratory equipment requires a secure indoor environment (Warehouse/House).', type = 'error'})
        return
    end

    if lib.progressBar({
        duration = 5000,
        label = "Setting up lab bench...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@cooking@', clip = 'look_around_v3_monitor' }
    }) then
        local coords = GetEntityCoords(cache.ped) + GetEntityForwardVector(cache.ped) * 1.5
        currentBench = CreateObject(`bkr_prop_meth_table01a`, coords.x, coords.y, coords.z - 1.0, true, false, false)
        PlaceObjectOnGroundProperly(currentBench)
        
        exports.ox_target:addObject({currentBench}, {
            {
                label = "Synthesize Narcotics",
                icon = "fas fa-flask-vial",
                onSelect = function()
                    OpenSynthesisMenu()
                end
            },
            {
                label = "Pack Up Bench",
                icon = "fas fa-box-archive",
                onSelect = function()
                    PackUpBench()
                end
            }
        })
    end
end)

function OpenSynthesisMenu()
    lib.registerContext({
        id = 'drug_synthesis',
        title = 'RANSOM_SYNTHESIS_LAB',
        options = {
            {
                title = 'Refine Ransom Meth',
                description = 'Requires: 10x Liquid Precursor | Reward: High Purity Meth',
                icon = 'fas fa-pills',
                onSelect = function()
                    StartSynthesis('meth')
                end
            },
            {
                title = 'Compress Ransom Coke',
                description = 'Requires: 50x Raw Leaf | Reward: Compressed Bricks',
                icon = 'fas fa-cubes',
                onSelect = function()
                    StartSynthesis('coke')
                end
            }
        }
    })
    lib.showContext('drug_synthesis')
end

function StartSynthesis(type)
    if lib.progressBar({
        duration = 30000,
        label = "Synthesizing batch...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@cooking@', clip = 'look_around_v3_monitor' }
    }) then
        TriggerServerEvent('zh-drug-labs:server:finishSynthesis', type)
    end
end
