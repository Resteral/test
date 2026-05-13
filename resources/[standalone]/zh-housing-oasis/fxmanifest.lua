fx_version 'cerulean'
game 'gta5'

description 'Oasis Housing: Elite Property & Production Management'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

client_scripts {
    '@ox_lib/init.lua',
    'client/furniture.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'oxmysql'
}
