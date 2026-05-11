fx_version 'cerulean'
game 'gta5'

description 'ZH Drug Lab - PERP-Style Drug Growing & Robbery System'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
    'config.lua',
}

client_scripts {
    '@qbx_core/modules/playerdata.lua',
    'client/main.lua',
    'client/planter.lua',
    'client/growing.lua',
    'client/growgame.lua',
    'client/processing.lua',
    'client/minigames.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/growing.lua',
    'server/processing.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}
