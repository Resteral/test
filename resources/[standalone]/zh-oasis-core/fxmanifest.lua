fx_version 'cerulean'
game 'gta5'

description 'Oasis Tactical Core - Unified Operative System'
author 'Antigravity'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js',
    'nui/assets/*.png',
    'nui/assets/*.jpg'
}

client_scripts {
    '@ox_lib/init.lua',
    'client/init.lua',
    'client/hud.lua',
    'client/inventory.lua',
    'client/phone.lua',
    'client/nexus.lua',
    'client/drones.lua',
    'client/police.lua',
    'client/interactions.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/groups.lua',
    'server/business.lua',
    'server/police.lua',
    'server/drones.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'ox_target',
    'qbx_core'
}

exports {
    'OpenInventory',
    'TogglePhone',
    'useWallet'
}
