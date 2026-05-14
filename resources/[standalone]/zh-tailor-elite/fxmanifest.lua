fx_version 'cerulean'
game 'gta5'

description 'ZH Tailor Elite: Luxury Attire Architect & Stolen Goods Exchange'
version '1.0.0'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'ox_target',
    'qbx_core'
}
