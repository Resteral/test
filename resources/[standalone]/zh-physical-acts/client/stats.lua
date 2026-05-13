local currentSpeedBonus = 1.0

CreateThread(function()
    while true do
        local sleep = 5000
        local shoes = exports.ox_inventory:Search('slots', 'clothing_shoes')
        
        if shoes and #shoes > 0 then
            local item = shoes[1].name
            if item == 'cyber_v3_sneakers' then
                currentSpeedBonus = 1.30
            elseif item == 'nexus_runners' then
                currentSpeedBonus = 1.15
            else
                currentSpeedBonus = 1.0
            end
        else
            currentSpeedBonus = 1.0
        end
        
        SetRunSprintMultiplierForPlayer(PlayerId(), currentSpeedBonus)
        Wait(sleep)
    end
end)

-- Gym Interaction (Stamina Boost)
local gymEquipment = {
    `prop_muscle_bench_01`, `prop_weight_bench_01`, `prop_treadmill_01`
}

exports.ox_target:addModel(gymEquipment, {
    {
        label = "Start Workout",
        icon = "fas fa-dumbbell",
        onSelect = function()
            StartWorkout()
        end
    }
})

function StartWorkout()
    if lib.progressBar({
        duration = 30000,
        label = "Training hard...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'amb@world_human_muscle_free_weights@male@barbell@base', clip = 'base' }
    }) then
        TriggerServerEvent('zh-physical:server:addStamina')
        lib.notify({title = 'Workout Complete', description = 'You feel your stamina increasing.', type = 'success'})
    end
end
