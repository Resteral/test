fx_version 'cerulean'
game 'gta5'

description 'Physical Interactions: Pick Up, Throw, and Strength Training'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/carrying.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
