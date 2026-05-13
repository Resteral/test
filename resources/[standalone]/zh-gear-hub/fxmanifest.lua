fx_version 'cerulean'
game 'gta5'

description 'Elite Gear Hub: Wallet, Backpack, and Clothing Management'
author 'Antigravity'

ui_page 'nui/index.html'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'qbx_core'
}
