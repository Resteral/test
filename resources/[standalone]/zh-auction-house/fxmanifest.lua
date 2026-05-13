fx_version 'cerulean'
game 'gta5'

description 'Oasis Tactical Auctions: Peer-to-Peer Trading'
author 'Antigravity'

ui_page 'nui/index.html'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    'server.lua'
}

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
