local currentPed = nil

RegisterCommand('buildnpc', function()
    local input = lib.inputDialog('Oasis NPC Builder', {
        {type = 'input', label = 'Ped Model', placeholder = 'a_m_m_skater_01', required = true},
        {type = 'input', label = 'Scenario (Optional)', placeholder = 'WORLD_HUMAN_GUARD_STAND'},
        {type = 'input', label = 'Interaction Label', placeholder = 'Talk to Merchant'},
    })

    if not input then return end
    
    local model = GetHashKey(input[1])
    local scenario = input[2]
    local label = input[3] or "Interact"

    lib.requestModel(model)
    local coords = GetEntityCoords(cache.ped)
    local heading = GetEntityHeading(cache.ped)

    local ped = CreatePed(0, model, coords.x, coords.y, coords.z - 1.0, heading, false, false)
    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    
    if scenario and scenario ~= "" then
        TaskStartScenarioInPlace(ped, scenario, 0, true)
    end

    exports.ox_target:addLocalEntity(ped, {
        {
            label = "SAVE NPC PERSISTENTLY",
            icon = "fas fa-save",
            onSelect = function()
                TriggerServerEvent('zh-ped-builder:server:saveNPC', input[1], coords, heading, scenario, label)
                lib.notify({title = 'NPC Saved', description = 'This NPC will now persist through restarts.', type = 'success'})
            end
        },
        {
            label = "Delete Draft",
            icon = "fas fa-trash",
            onSelect = function()
                DeleteEntity(ped)
            end
        }
    })
end)

-- Load Persistent NPCs
CreateThread(function()
    local npcs = lib.callback.await('zh-ped-builder:server:getNPCs', false)
    if not npcs then return end

    for _, data in ipairs(npcs) do
        local coords = json.decode(data.coords)
        local model = GetHashKey(data.model)
        
        lib.requestModel(model)
        local ped = CreatePed(0, model, coords.x, coords.y, coords.z - 1.0, coords.h, false, false)
        
        SetEntityAsMissionEntity(ped, true, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        
        if data.scenario and data.scenario ~= "" then
            TaskStartScenarioInPlace(ped, data.scenario, 0, true)
        end

        exports.ox_target:addLocalEntity(ped, {
            {
                label = data.label,
                icon = "fas fa-comments",
                onSelect = function()
                    -- Default interaction
                    lib.notify({title = 'Information', description = 'This is a persistent Oasis citizen.', type = 'inform'})
                end
            }
        })
    end
end)
