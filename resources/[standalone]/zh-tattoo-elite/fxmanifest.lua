fx_version 'cerulean'
game 'gta5'

description 'ZH-Tattoo-Elite: Real-time Custom Drawing and Ink Injection System'
author 'ZH'
version '1.0.0'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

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
