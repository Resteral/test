fx_version 'cerulean'
game 'gta5'

description 'Crafting Bench, Progression, Crew System'
author '3D-Agent'
version '1.0.0'

dependencies {
    'custom-inventory',
}

shared_scripts {
    'shared/config.lua',
    'shared/recipes.lua',
}

client_scripts {
    'client/crafting.lua',
    'client/progression.lua',
    'client/crew.lua',
    'client/wearables.lua',
}

server_scripts {
    'server/crafting.lua',
    'server/progression.lua',
    'server/crew.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/crafting.css',
    'html/css/progression.css',
    'html/css/crew.css',
    'html/js/crafting.js',
    'html/js/progression.js',
    'html/js/crew.js',
    'html/js/main.js',
}

lua54 'yes'
