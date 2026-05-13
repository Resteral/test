fx_version 'cerulean'
game 'gta5'

description 'Advanced Shoulder and Follower Pets'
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
    'qbx_core'
}
