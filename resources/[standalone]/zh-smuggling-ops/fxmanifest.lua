fx_version 'cerulean'
game 'gta5'

description 'Ransom Tactical: Aerial Smuggling & Bounty Hunting'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory'
}
