fx_version 'cerulean'
game 'gta5'

description 'Elite Turf Control: Group-Based Business Acquisitions'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/takeover.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
