fx_version 'cerulean'
game 'gta5'

description 'Elite Fishing: Interactive Perspective & Tiered Rods'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/fishing_cam.lua',
    'client/minigame.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'qbx_core'
}
