fx_version 'cerulean'
game 'gta5'

description 'Elite Syndicate Battle Pass: Progression System'
author 'Antigravity'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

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
    'qbx_core',
    'ox_inventory'
}
