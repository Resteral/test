fx_version 'cerulean'
game 'gta5'

description 'ZH-Racing-Elite: Automated Global Racing and Teleportation System'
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
