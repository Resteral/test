fx_version 'cerulean'
game 'gta5'

description 'Elite Rolling System: Variable Potency & Armor Fortification'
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
    'ox_inventory'
}
