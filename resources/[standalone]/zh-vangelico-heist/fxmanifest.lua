fx_version 'cerulean'
game 'gta5'

description 'Oasis Vangelico Jewelry Heist: Tactical Extraction'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'client.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory',
    'ultra-voltlab'
}
