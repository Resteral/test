fx_version 'cerulean'
game 'gta5'

description 'Ransom Tactical: Syndicate Territorial Warfare'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
