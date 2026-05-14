fx_version 'cerulean'
game 'gta5'

description 'ZH-HUD-Elite: The Ultimate Tactical HUD System'
version '1.0.0'
author 'ZH'

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/css/style.css',
    'web/js/script.js',
}

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

lua54 'yes'

dependencies {
    'ox_lib'
}
