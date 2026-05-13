local questStep = 0
local vladPed = nil

local vladCoords = vector4(117.8, -1950.4, 19.8, 200.0)

CreateThread(function()
    -- Spawn Vlad
    local model = `a_m_m_mexcntry_01`
    lib.requestModel(model)
    vladPed = CreatePed(0, model, vladCoords.x, vladCoords.y, vladCoords.z, vladCoords.w, false, false)
    SetEntityInvincible(vladPed, true)
    FreezeEntityPosition(vladPed, true)
    SetBlockingOfNonTemporaryEvents(vladPed, true)

    exports.ox_target:addLocalEntity(vladPed, {
        {
            name = 'talk_vlad',
            icon = 'fas fa-comment',
            label = 'Talk to Vlad',
            onSelect = function()
                TalkToVlad()
            end
        }
    })
end)

function TalkToVlad()
    if questStep == 0 then
        local alert = lib.alertDialog({
            header = 'Uncle Vlad',
            content = 'Hey kid. You look like you want to make some real money. Grove Street used to be different... but now it is all about the green. You want in?',
            centered = true,
            cancel = true
        })

        if alert == 'confirm' then
            questStep = 1
            TriggerServerEvent('zh-turfs:server:startQuest')
            lib.notify({ title = 'Quest Started', description = 'Vlad gave you some supplies. Go plant your first crop!', type = 'inform' })
        end
    elseif questStep == 1 then
        lib.notify({ title = 'Uncle Vlad', description = 'What are you waiting for? Go plant that seed!', type = 'warning' })
    end
end

-- Track planting (Integration with zh-druglab)
RegisterNetEvent('zh-druglab:client:plantPlaced', function()
    if questStep == 1 then
        questStep = 2
        lib.notify({ title = 'Objective Updated', description = 'Wait for the plant to grow, then harvest it.', type = 'success' })
    end
end)
