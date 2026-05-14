fx_version 'cerulean'
game 'gta5'

description 'ZH Banking Elite: Physical Cards, Multi-Accounts, and Interest Accrual'
author 'ZH'
version '1.0.0'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory',
    'oxmysql'
}
