fx_version 'cerulean'
game 'gta5'

description 'ZH Cooking Elite: Industrial Food Processing'
author 'Antigravity'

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
    'qbx_core',
    'ox_inventory'
}
