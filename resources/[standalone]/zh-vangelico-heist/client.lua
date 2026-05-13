local heistActive = false
local alarmTriggered = false

-- Security Panel Interaction
exports.ox_target:addSphereZone({
    coords = Config.SecurityPanel,
    radius = 1.0,
    options = {
        {
            label = "Hack Security Hub",
            icon = "fas fa-laptop-code",
            item = "hacking_laptop",
            onSelect = function()
                StartHeist()
            end
        }
    }
})

function StartHeist()
    if heistActive then return end
    
    -- Check Police
    lib.callback('zh-vangelico:server:canRob', false, function(canRob)
        if canRob then
            -- Trigger Voltlab Hack
            exports['ultra-voltlab']:Begin(function(result)
                if result == 1 then
                    TriggerServerEvent('zh-vangelico:server:securityBypassed')
                    UnlockCases()
                else
                    lib.notify({title = 'Hack Failed', description = 'Security system locked down.', type = 'error'})
                end
            end)
        end
    end)
end

function UnlockCases()
    heistActive = true
    lib.notify({title = 'Security Bypassed', description = 'Display cases unlocked. Move fast.', type = 'success'})
    
    for i, case in ipairs(Config.Cases) do
        exports.ox_target:addSphereZone({
            coords = case.coords,
            radius = 0.8,
            options = {
                {
                    label = "Smash Case",
                    icon = "fas fa-hammer",
                    onSelect = function()
                        SmashCase(i, case)
                    end
                }
            }
        })
    end
end

function SmashCase(id, data)
    if not alarmTriggered then
        alarmTriggered = true
        TriggerServerEvent('zh-vangelico:server:triggerAlarm')
    end

    if lib.progressBar({
        duration = 5000,
        label = "Smashing glass...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'missheist_jewel', clip = 'smash_case' }
    }) then
        TriggerServerEvent('zh-vangelico:server:lootCase', id)
        -- Remove target after loot
        exports.ox_target:removeZone('vangelico_case_' .. id)
    end
end

RegisterNetEvent('zh-vangelico:client:resetHeist', function()
    heistActive = false
    alarmTriggered = false
end)
