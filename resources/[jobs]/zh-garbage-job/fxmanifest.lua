fx_version 'cerulean'
game 'gta5'

description 'ZH Garbage Scavenger: Scavenge for city resources'
author 'Antigravity'
version '1.0.0'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'qbx_core'
}
