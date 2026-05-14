fx_version 'cerulean'
game 'gta5'

description 'Oasis NPC Builder: In-Game Ped Placement & Persistence'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    '@ox_lib/init.lua',
    'server.lua'
}

dependencies {
    'ox_lib',
    'oxmysql'
}
