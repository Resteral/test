fx_version 'cerulean'
game 'gta5'

description 'Professional Cannabis Cultivation & Processing'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/planter.lua',
    'client/minigames.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'qbx_core'
}
