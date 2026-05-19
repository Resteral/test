fx_version 'cerulean'
game 'gta5'

author 'Workshop'
description 'Group & NPC Reputation System'

ui_page 'html/index.html'

shared_scripts {
    '@qbx_core/shared/locale.lua',
    'shared/config.lua'
}

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/npc.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/images/*.png'
}

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_target',
    'ox_inventory'
}