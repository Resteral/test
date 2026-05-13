fx_version 'cerulean'
game 'gta5'

description 'Premium Custom Smartphone with Group Integration'
author 'Antigravity'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js',
    'nui/voice_engine.js'
}

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/hacker.lua',
    'client/voice_changer.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
