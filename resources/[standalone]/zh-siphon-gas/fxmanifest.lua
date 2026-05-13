fx_version 'cerulean'
game 'gta5'

description 'Oasis Siphon: Tactical Fuel Extraction'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
