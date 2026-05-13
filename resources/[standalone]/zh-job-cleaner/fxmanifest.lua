fx_version 'cerulean'
game 'gta5'

description 'Elite Legal Jobs: Window Washing and Heavy Lifting'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/window_wash.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}
