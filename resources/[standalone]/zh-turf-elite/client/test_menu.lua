RegisterCommand('heistadmin', function()
    lib.registerContext({
        id = 'heist_admin_menu',
        title = 'Heist Admin & Debug',
        options = {
            {
                title = 'Receive All Tools',
                description = 'Give yourself Hacking Laptops, Drills, Thermite, etc.',
                icon = 'fas fa-tools',
                onSelect = function()
                    ExecuteCommand('testheists')
                end
            },
            {
                title = 'Teleport: PDM Showroom',
                description = 'Start the showroom robbery.',
                icon = 'fas fa-car',
                onSelect = function()
                    ExecuteCommand('gotopdm')
                end
            },
            {
                title = 'Teleport: Casino Vault',
                description = 'Teleport to the high-stakes vault.',
                icon = 'fas fa-gem',
                onSelect = function()
                    ExecuteCommand('gotocasino')
                end
            },
            {
                title = 'Teleport: Train Tracks',
                description = 'Teleport to the cargo supply raid.',
                icon = 'fas fa-train',
                onSelect = function()
                    ExecuteCommand('gototrain')
                end
            },
            {
                title = 'Reset All Heists',
                description = 'Clean all active states and cooldowns.',
                icon = 'fas fa-redo',
                onSelect = function()
                    TriggerServerEvent('zh-turfs:server:resetHeists')
                end
            }
        }
    })
    lib.showContext('heist_admin_menu')
end)
