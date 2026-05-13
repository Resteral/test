fx_version 'cerulean'
game 'gta5'

description 'Elite Drug Processing: High-Stakes Lab Mechanics'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
