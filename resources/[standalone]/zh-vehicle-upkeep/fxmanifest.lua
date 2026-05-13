fx_version 'cerulean'
game 'gta5'

description 'ZH-Vehicle-Upkeep: Real-time degradation for Oil, Brakes, and Coolant'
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
    'qbx_core'
}
