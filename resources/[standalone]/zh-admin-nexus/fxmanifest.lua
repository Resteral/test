fx_version 'cerulean'
game 'gta5'

description 'Elite Nexus Admin: Total City Management'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/blood_money.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory',
    'zh-oasis-hub'
}
