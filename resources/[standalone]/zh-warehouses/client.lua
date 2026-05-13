RegisterNetEvent('zh-warehouses:client:openMenu', function()
    local warehouseMenu = {
        id = 'warehouse_mgmt',
        title = 'Industrial Hub Control',
        options = {
            {
                title = 'Inventory Management',
                description = 'Access bulk storage and logistics.',
                icon = 'fas fa-boxes-stacked',
                onSelect = function()
                    exports.ox_inventory:openInventory('stash', 'warehouse_01')
                end
            },
            {
                title = 'Workforce Management',
                description = 'Hire and manage production workers.',
                icon = 'fas fa-users-gear',
                onSelect = function()
                    OpenWorkforceMenu()
                end
            },
            {
                title = 'Security Protocols',
                description = 'Deploy and upgrade tactical defenses.',
                icon = 'fas fa-shield-halved',
                onSelect = function()
                    OpenSecurityMenu()
                end
            },
            {
                title = 'Configure Door Security',
                description = 'Set sequential hacking puzzles for entry.',
                icon = 'fas fa-lock',
                onSelect = function()
                    ConfigureSecurityPuzzles()
                end
            }
        }
    }

    lib.registerContext(warehouseMenu)
    lib.showContext('warehouse_mgmt')
end)

function ConfigureSecurityPuzzles()
    local input = lib.inputDialog('Layered Security Selection', {
        {type = 'select', label = 'Primary Defense Layer', options = {
            {value = 'voltlab', label = 'Ultra-Voltlab (Circuitry)'},
            {value = 'mhacking', label = 'M-Hacking (Digital)'},
            {value = 'thermite', label = 'Thermite (Physical)'}
        }, required = true},
        {type = 'select', label = 'Secondary Defense Layer', options = {
            {value = 'none', label = 'None (Single Layer)'},
            {value = 'voltlab', label = 'Ultra-Voltlab'},
            {value = 'mhacking', label = 'M-Hacking'},
            {value = 'thermite', label = 'Thermite'}
        }, required = true}
    })

    if not input then return end

    TriggerServerEvent('zh-warehouses:server:saveSecurityPuzzles', input[1], input[2])
    lib.notify({title = 'Security Synchronized', description = 'Door defense layers have been updated.', type = 'success'})
end

RegisterNetEvent('zh-warehouses:client:attemptBreach', function(puzzles)
    local success = true
    TriggerServerEvent('zh-warehouses:server:triggerAlarm', 'warehouse_01', 'breach_start')

    for i, puzzle in ipairs(puzzles) do
        if puzzle ~= 'none' then
            local result = false
            if puzzle == 'voltlab' then
                result = exports['ultra-voltlab']:BeginAndWait()
            elseif puzzle == 'mhacking' then
                result = true -- Placeholder
            end
            
            if not result then
                success = false
                TriggerServerEvent('zh-warehouses:server:triggerAlarm', 'warehouse_01', 'fail')
                break
            end
        end
    end

    if success then
        TriggerServerEvent('zh-warehouses:server:triggerAlarm', 'warehouse_01', 'success')
        TriggerServerEvent('zh-warehouses:server:breachSuccess')
    end
end)

function OpenWorkforceMenu()
    lib.registerContext({
        id = 'workforce_menu',
        title = 'Workforce Logistics',
        options = {
            {
                title = 'Hire Drug Maintainer',
                description = 'Cost: $10,000 | Maintenance: $1,000/hr',
                icon = 'fas fa-flask',
                onSelect = function()
                    TriggerServerEvent('zh-warehouses:server:hireWorker', 'maintainer')
                end
            }
        }
    })
    lib.showContext('workforce_menu')
end

function OpenSecurityMenu()
    lib.registerContext({
        id = 'security_menu',
        title = 'Defense Protocols',
        options = {
            {
                title = 'Deploy Standard Guards',
                description = 'Cost: $15,000 | 2x Armed Security',
                icon = 'fas fa-user-shield',
                onSelect = function()
                    TriggerServerEvent('zh-warehouses:server:hireWorker', 'security')
                end
            },
            {
                title = 'Tactical Response Unit',
                description = 'Cost: $45,000 | 4x Heavily Armed Elite',
                icon = 'fas fa-person-rifle',
                onSelect = function()
                    TriggerServerEvent('zh-warehouses:server:hireWorker', 'elite_security')
                end
            }
        }
    })
    lib.showContext('security_menu')
end
