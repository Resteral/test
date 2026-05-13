fx_version 'cerulean'
game 'gta5'

description 'ZH-Graffiti - Street Art & Territory Tagging System'
author 'ZH'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
}

lua54 'yes'

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'oxmysql',
}
