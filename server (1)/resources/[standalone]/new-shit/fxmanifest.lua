fx_version 'cerulean'
games { 'gta5' }

lua54 'yes'
description 'Ransom City: Persistent House Props (Crafting Bench, Miners, etc.)'

shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

files {
    'stream/**',
}

data_files {
    'DLC_ITYP_REQUEST "stream/crafting_bench.ytyp"',
}
