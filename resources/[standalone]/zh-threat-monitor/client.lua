RegisterNetEvent('zh-threats:client:openSettings', function()
    local settingsMenu = {
        id = 'security_settings',
        title = 'Property Security Node',
        options = {
            {
                title = 'Mobile Threat Alerts',
                description = 'Toggle high-priority phone notifications.',
                icon = 'fas fa-mobile-screen',
                onSelect = function()
                    ToggleSetting('mobile_alerts')
                end
            },
            {
                title = 'Syndicate Operational Sync',
                description = 'Broadcast threats to all active group members.',
                icon = 'fas fa-users-gear',
                onSelect = function()
                    ToggleSetting('syndicate_sync')
                end
            },
            {
                title = 'Discord Intelligence Logs',
                description = 'Log all security events to your Discord webhook.',
                icon = 'fab fa-discord',
                onSelect = function()
                    ToggleSetting('discord_logs')
                end
            }
        }
    }

    lib.registerContext(settingsMenu)
    lib.showContext('security_settings')
end)

function ToggleSetting(setting)
    TriggerServerEvent('zh-threats:server:toggleSetting', setting)
    lib.notify({title = 'Settings Updated', description = 'Security protocol modified successfully.', type = 'success'})
end
