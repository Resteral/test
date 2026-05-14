fx_version 'cerulean'
game 'gta5'

description 'ZH Nexus Hub: Architect Tooling'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    'server.lua',
    'contracts.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
