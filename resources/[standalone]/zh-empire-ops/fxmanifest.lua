fx_version 'cerulean'
game 'gta5'

description 'Empire Operations: Laundromats, Mining, and Hideouts'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/placement.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/economy.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'qbx_core'
}
