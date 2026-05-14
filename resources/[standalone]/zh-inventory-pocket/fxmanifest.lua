fx_version 'cerulean'
game 'gta5'

description 'Oasis Pocket Inventory: Categorized Tactical Loadout'
author 'Antigravity'
version '1.0.0'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js',
    'nui/images/*.png'
}

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/physical.lua',
    'client/bike.lua',
    'client/carry.lua',
    'client/crafting.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/physical.lua'
}

dependencies {
    'ox_inventory',
    'ox_lib',
    'qbx_core'
}
