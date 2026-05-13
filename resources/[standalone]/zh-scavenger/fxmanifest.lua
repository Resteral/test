fx_version 'cerulean'
game 'gta5'

description 'ZH Scavenger: Metal Detecting and Recycling Suite'
author 'ZH'
version '1.0.0'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory',
    'ox_target'
}
