local rockModels = {
    `prop_rock_1_a`, `prop_rock_1_b`, `prop_rock_1_c`, `prop_rock_1_d`,
    `prop_rock_4_a`, `prop_rock_4_b`, `prop_rock_4_c`, `prop_rock_4_d`,
    `prop_test_rocks01`, `prop_test_rocks02`, `prop_test_rocks03`, `prop_test_rocks04`
}

exports.ox_target:addModel(rockModels, {
    {
        label = "Mine Resources",
        icon = "fas fa-hammer",
        item = "pickaxe",
        onSelect = function(data)
            StartMining(data.entity)
        end
    }
})

function StartMining(entity)
    if lib.progressBar({
        duration = 15000,
        label = "Extracting raw ore...",
        useWhileDead = false,
        canCancel = true,
        anim = {
            dict = 'amb@world_human_hammering@male@base',
            clip = 'base'
        },
        prop = {
            model = `prop_tool_pickaxe`,
            bone = 57005,
            pos = vec3(0.1, 0.0, 0.0),
            rot = vec3(-90.0, 0.0, 0.0)
        }
    }) then
        TriggerServerEvent('zh-mining:server:mineOre')
    end
end
