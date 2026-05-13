fx_version 'cerulean'
game 'gta5'

description 'ZH-EMS-Elite: Advanced Medical System with Limb Damage and Bleeding'
author 'ZH'
version '1.0.0'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/damage.lua',
    'client/treatment.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory'
}
