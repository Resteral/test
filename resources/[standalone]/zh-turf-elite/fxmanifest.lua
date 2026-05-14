fx_version 'cerulean'
game 'gta5'

description 'Advanced Turf & Drug Group System'
author 'Antigravity'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/selling.lua',
    'client/wholesale.lua',
    'client/supplydrops.lua',
    'client/raids.lua',
    'client/heists.lua',
    'client/hideouts.lua',
    'client/gps.lua',
    'client/events.lua',
    'client/rules.lua',
    'client/test_menu.lua',
    'client/chains.lua',
    'client/sprays.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/groups.lua',
    'server/turfs.lua',
    'server/blackmarket.lua',
    'server/wholesale.lua',
    'server/supplydrops.lua',
    'server/raids.lua',
    'server/heists.lua',
    'server/gps.lua',
    'server/events.lua',
    'server/test.lua',
    'server/businesses.lua',
    'server/quests.lua',
    'server/sprays.lua'
}

exports {
    'GetPlayerGroup',
    'GetTurfs',
    'GetBusinesses',
    'GetGroupLeaderboard',
    'GetGroupBusinesses',
    'AddGroupPoints'
}

dependencies {
    'ox_lib',
    'oxmysql',
    'qbx_core'
}
