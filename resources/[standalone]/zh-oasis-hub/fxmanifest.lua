fx_version 'cerulean'
game 'gta5'

description 'ZH Oasis Hub: City Dashboard, XP System & VIP'
author 'ZH'
version '1.0.0'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/xp.lua',
    'server/vip.lua',
    'server/rewards.lua',
    'server/group_bank.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory'
}
