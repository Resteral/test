RegisterCommand('rules', function()
    lib.registerContext({
        id = 'server_rules',
        title = 'Server Rules & Conduct',
        options = {
            {
                title = 'Redzone Engagement',
                description = 'Leaving a Redzone while being shot at DOES NOT end the scene. You must continue the engagement until finished.',
                icon = 'fas fa-exclamation-triangle',
                iconColor = '#ff4d4d'
            },
            {
                title = 'General RP Rules',
                description = '1. No VDM (Vehicle Deathmatch)\n2. No RDM (Random Deathmatch) outside Redzones\n3. FearRP must be followed at all times.',
                icon = 'fas fa-book'
            },
            {
                title = 'Criminal Conduct',
                description = 'Groups must follow the Syndicate ranking. No meta-gaming group locations.',
                icon = 'fas fa-mask'
            },
            {
                title = 'Value of Life',
                description = 'If you are downed in a Redzone, your loot is forfeit if salvaged by others.',
                icon = 'fas fa-heart'
            }
        }
    })
    lib.showContext('server_rules')
end)
