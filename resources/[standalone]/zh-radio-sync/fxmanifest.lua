fx_version 'cerulean'
game 'gta5'

description 'ZH-Radio-Sync: Smart Bridge between Radio Frequencies and Phone Group Apps'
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
    'pma-voice',
    'ox_lib'
}
