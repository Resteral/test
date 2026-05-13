fx_version 'cerulean'
game 'gta5'

description 'Elite Mobile Heists: Bank Trucks and Cargo Hijacking'
author 'Antigravity'

client_scripts {
    '@ox_lib/init.lua',
    'client/main.lua',
    'client/bank_truck.lua',
    'client/cargo.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'qbx_core'
}
