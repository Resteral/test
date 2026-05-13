fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fivemind-ingame'
description 'FiveMind In-Game Management Panel'
version '1.0.2'
author 'FiveMind'

server_scripts {
    'config.lua',
    'server/auth.lua',
    'server/main.lua'
}

client_scripts {
    'config.lua',
    'client/dataview.lua',
    'client/main.lua',
    'client/gamestate.lua',
    'client/propspawner.lua',
    'client/offsetfinder.lua',
    'client/gizmo.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/app.js',
    'html/js/api.js',
    'html/js/tabs/dashboard.js',
    'html/js/tabs/console.js',
    'html/js/tabs/chat.js',
    'html/js/tabs/players.js',
    'html/js/tabs/resources.js',
    'html/js/tabs/props.js',
    'html/js/tabs/offset.js',
    'html/gizmo/index.html',
    'html/gizmo/assets/index.b9a3b3cb.js',
    'html/gizmo/assets/index.09731cda.css'
}
