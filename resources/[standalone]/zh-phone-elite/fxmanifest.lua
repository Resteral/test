fx_version 'cerulean'
game 'gta5'

description 'Premium Custom Smartphone'
author 'Antigravity'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js',
    'nui/voice_engine.js'
}

client_scripts {
    'client/main.lua',
    'client/hacker.lua',
    'client/voice_changer.lua',
    'client/groups.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/groups.lua',
    'server/business.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
