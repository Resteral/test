fx_version 'cerulean'
game 'gta5'

description 'Nexus Dynamic World Events (Quests, Ghost, Hotzones)'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/ghost.lua',
    'client/quests.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
