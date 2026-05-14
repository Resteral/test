fx_version 'cerulean'
game 'gta5'

description 'HackerOS: Criminal Intelligence & Signal Interception'
author 'Antigravity'

ui_page 'nui/index.html'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/espionage.lua',
    'client/usb_hacks.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/espionage.lua',
    'server/usb_hacks.lua'
}

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

dependencies {
    'ox_lib',
    'ox_inventory'
}
