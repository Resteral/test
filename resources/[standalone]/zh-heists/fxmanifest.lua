fx_version 'cerulean'
game 'gta5'

description 'ZH-Heists - Custom Multi-Phase Heist System'
author 'ZH'
version '1.0.0'

client_scripts {
    '@ox_lib/init.lua',
    'client/guards.lua',
    'client/heists/pacific.lua',
    'client/heists/shoe_store.lua',
    'client/crates.lua',
    'client/shoes.lua',
    'client/airport_heist.lua',
    'client/vin_scratch.lua',
    'client/heist_builder.lua',
    'client/main.lua',
}

ui_page 'html/drill.html'

files {
    'html/drill.html',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    '@ox_lib/init.lua',
    'server/main.lua',
    'server/airport_heist.lua',
    'server/vin_scratch.lua',
    'server/heist_builder.lua',
}

lua54 'yes'

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'qbx_core',
}
