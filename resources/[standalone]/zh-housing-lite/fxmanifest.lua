fx_version 'cerulean'
game 'gta5'

description 'Lite Housing: One house per location, any location.'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/cameras.lua',
    'client/defense.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory'
}
