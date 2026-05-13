fx_version 'cerulean'
game 'gta5'

description 'ZH-Beauty-Elite: High-Fidelity Custom Nail Art and Luxury Boutique System'
author 'ZH'
version '1.0.0'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js',
    'nui/bg.png'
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
