fx_version 'cerulean'
game 'gta5'

description 'Oasis Unified Quest & Story System'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
