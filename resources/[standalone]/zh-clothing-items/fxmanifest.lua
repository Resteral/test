fx_version 'cerulean'
game 'gta5'

description 'Physical Clothing Items (Stealable Clothing)'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory'
}
